# silk-examples

Small programs that try out the Silk language (https://github.com/silk-lang/silk) on Windows 11.
Silk 0.1.0-dev.119 is installed through Scoop at `~/scoop/apps/silk/current`.

## Build and run

`silk run`, `silk build` and `silk plan` fail on Windows with "paths must be absolute…"
(silk-lang/silk#3437). Build with `build.nu`, which writes a request file per example and runs
`silk compile --request` on it:

```nu
nu build.nu                     # build every example into build/
nu build.nu fizz door --run     # build, then run from build/
nu build.nu --list              # examples and their profile settings
```

- Generated request files and executables go to `build/` (gitignored).
- To add an example, make `<name>/src/main.silk` and add a `<name>: {}` entry to `EXAMPLES` in
  `build.nu`. Profile overrides go in that entry: `dir`, `cpu`, `features`, `optimization`,
  `debug`, `link` (import libraries, made from a sibling `.def`), `dlls` (copied into `build/`).
- Request paths must use the form `/C:/a/b`; any other form fails with "invalid path".
- Optimized builds need `SILK_CLANG` set to Scoop's LLVM clang, otherwise clang fails with
  `unknown argument: '-cc1'` (silk-lang/silk#3444). `build.nu` sets it.
- Keep `threading = "single"`. `multi` fails with `UnsupportedCombination: threading` on
  Windows, and native threads work without it.
- Compiler warnings fail the build (unused imports and variables included).
- `hello/` is a `silk new` package (`silk.toml`, `src/tasks.silk`). It is not in `build.nu`.

## Examples

| Example | What it tries |
|---|---|
| fizz | FizzBuzz, loops, fib(90) |
| arrays | fixed arrays, sum, sort |
| lists | `List`, append and remove |
| errors | typed errors, `fail` and catch |
| traits | traits, `Add` operator |
| closures | closures, higher-order functions |
| raii | `Drop`, scope-ordered cleanup |
| rpn | RPN calculator with typed errors |
| memo | `HashMap` memoization (Collatz) |
| services | effects as services, swap providers |
| fibers | fibers, channels, local scheduler |
| threads | native threads, `Arc`, parallel prime count |
| pool | thread pool, parallel fib |
| stealing | work-stealing queue, owner and thieves |
| httpd | HTTP/1.1 server on raw TCP sockets, 127.0.0.1:8080 |
| httpget | `NativeHttp` client, HTTP and HTTPS |
| wsecho | WebSocket echo server, 127.0.0.1:9001; `node wsecho/wsclient.mjs <name> <msg>...` is a client |
| gpu | OpenCL through C foreign calls: squares 1M ints, ASCII Mandelbrot |
| jsonplay | JSON parse, typed decode, reflection writer, strict errors |
| door | statechart: guards, eventless and delayed transitions, xstate export |
| simdbench | scalar vs SIMD kernels, timed, `silk.bench.statistics`; `simdbench-avx2` is the AVX2 build |
| clock | time zones, DST gaps, dates, durations, periods, monotonic clock |
| raylib | C structs by value through raylib (scoop `raylib-mingw`): checks results, draws 90 frames, saves `build/raylib.png` |
| starfall | raylib game: catch stars, dodge rocks; arrows or A/D, P pause, SPACE start; plays itself until SPACE |

## Speed benchmarks

`speed/` compares Silk with C, Zig and Rust. Each `speed/<name>/` holds the same algorithm as
`main.silk`, `main.c`, `main.zig` and/or `main.rs`. A Silk-only variant `<name>-<variant>/` is
compared with the clang build of `<name>/`.

```nu
nu speed/bench.nu                 # build all, check outputs match, time with hyperfine
nu speed/bench.nu fib trees       # some of them
nu speed/bench.nu --runs 10 --save   # more runs, write speed/RESULTS.md
```

- Every program prints a checksum, and `bench.nu` fails if the languages disagree. Silk prints
  to stderr (the stdlib has no stdout `print`), so both streams are compared, without `\r`.
- Builds: Silk `optimization = "speed"`, `safety = "checked"`. C uses WinLibs clang/gcc
  `-O3 -march=x86-64`. Zig uses `ReleaseFast -mcpu x86_64`. Rust uses `opt-level=3`. Scoop's
  LLVM clang cannot link C (no MSVC libs), so C uses `mingw-winlibs-llvm-ucrt`.
- `safety = "unchecked"` fails with `UnsupportedCombination: safety` on Windows.
- `-O3`, not `-O2`: clang -O2 runs `nbody` 2x slower (no full unroll of the pair loop).
- Needs `hyperfine` (scoop). Results and analysis are in `speed/RESULTS.md`.

`httpd` and `wsecho` wait for a fixed number of clients, so `--run` blocks until they connect.
`httpget` expects `httpd` on port 8080 for its first two requests.

## Silk notes

- The stdlib is at `~/scoop/apps/silk/current/lib/silk/stdlib/silk`. Module `//!` headers hold
  examples.
- No `<<`/`>>`; use `u32.shiftRight(x, n)`.
- Match on a reference parameter with `match &state.*`. Take a value apart with `match move x`.
- Enum matches must cover every variant.
- A `match` cannot sit inside a print argument list; move it to a helper function.
- Struct fields and return values that hold borrowed strings need `'static`.
- `String.slice(text, start, length)`: the third argument is a length.
- A foreign call's return value cannot be ignored (SEM0087).
- `JsonReflect.write` writes only `pub` fields.
- C structs: `extern "C" struct` plus `impl Copy` (import `silk.core.ownership { Copy }`). They pass and return by value with the correct Win64 ABI (4, 8, 12, 16 and 48 bytes tested).
- `bool` is not allowed in a C signature (SEM0187); declare C `bool` as `u8`.
- C strings: `Pointer.fromSlice(b"text\x00")`. Silk uses `&&`, not `and`.
- No implicit `&mut T` to `&T`: pass `&game.*`. Pass a `&mut` parameter on with `&mut game` (reborrow).
- One statement per line: `;` is a syntax error. `i32` has no `min`.

## Windows limitations

- `silk.http.serve` and `silk.net.tcp_server` are Linux-only (documented). `httpd` uses raw sockets.
  `silk.http.server_native` (`serveNext` on a `silk.net.socket_native` listener) does support Windows.
- The `Benchmarks.main()` harness exits with "this system has no stream transport yet", and
  `silk task bench` is Linux/macOS only. `simdbench` times with `MonotonicClock`.
- `f32x8.mulAdd` fails to link in SSE2 debug builds (`undefined symbol: fmaf`, silk-lang/silk#3445).
- `gpu/lib/OpenCL.lib` is an import library for `C:\Windows\System32\OpenCL.dll`. `build.nu`
  makes it from `OpenCL.def` with `llvm-dlltool`.
