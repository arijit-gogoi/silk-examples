# How fast is Silk?

Silk 0.1.0-dev.119 on Windows 11, one laptop, x86-64. Each benchmark is the same algorithm in
Silk, C (clang 23 and gcc 16 from WinLibs), Rust 1.100 and, for `trees` and `bytes`, Zig 0.17.
`nu speed/bench.nu --runs 7 --save` builds all of them, checks that every build prints the same
checksum, times them with hyperfine and rewrites the table below.

All builds target plain x86-64 (SSE2 only) at the highest usual optimization: Silk
`optimization = "speed"`, C `-O3`, Rust `opt-level=3`, Zig `ReleaseFast`. Silk keeps
`safety = "checked"`: every integer operation traps on overflow and every index is bounds
checked. `unchecked` is rejected on Windows (`UnsupportedCombination: safety`), so there is no
Silk build without checks. Rust release builds check bounds but not overflow; C and Zig
ReleaseFast check neither.

<!-- table -->
Median of 7 runs with hyperfine after one warm-up run, 2026-12-05.

| benchmark       | lang  | ms  | ±ms | vs clang | compile | size       | output                    |
| --------------- | ----- | --- | ---- | -------- | ------- | ---------- | ------------------------- |
| bytes           | silk  | 251 | 3    | 1.92     | 1.89 s  | 49.50 KiB  | 13107560                  |
| bytes           | clang | 131 | 6    | 1.0      | 0.34 s  | 62.28 KiB  | 13107560                  |
| bytes           | gcc   | 108 | 2    | 0.82     | 0.20 s  | 60.37 KiB  | 13107560                  |
| bytes           | zig   | 144 | 3    | 1.1      | 3.88 s  | 558 KiB    | 13107560                  |
| bytes           | rust  | 130 | 2    | 0.99     | 0.30 s  | 132.50 KiB | 13107560                  |
| bytes-simd      | silk  | 54  | 1    | 0.41     | 1.87 s  | 49.50 KiB  | 13107560                  |
| bytes-wrap      | silk  | 130 | 1    | 0.99     | 1.91 s  | 49.50 KiB  | 13107560                  |
| fib             | silk  | 185 | 1    | 1.5      | 1.80 s  | 47 KiB     | 39088169                  |
| fib             | clang | 123 | 2    | 1.0      | 0.23 s  | 58.80 KiB  | 39088169                  |
| fib             | gcc   | 65  | 1    | 0.53     | 0.22 s  | 60.97 KiB  | 39088169                  |
| fib             | rust  | 127 | 1    | 1.03     | 0.20 s  | 127.50 KiB | 39088169                  |
| fib-wrap        | silk  | 124 | 2    | 1.0      | 1.78 s  | 47 KiB     | 39088169                  |
| hashmap         | silk  | 183 | 20   | 1.37     | 2.04 s  | 66.50 KiB  | 500000485046 1000000      |
| hashmap         | clang | 134 | 2    | 1.0      | 0.28 s  | 59.28 KiB  | 500000485046 1000000      |
| hashmap         | gcc   | 134 | 11   | 1.0      | 0.21 s  | 60.56 KiB  | 500000485046 1000000      |
| hashmap         | rust  | 115 | 12   | 0.86     | 0.32 s  | 130 KiB    | 500000485046 1000000      |
| hashmap-reserve | silk  | 175 | 13   | 1.31     | 2.07 s  | 68.50 KiB  | 500000485046 1000000      |
| hello           | silk  | 6   | 1    | 0.85     | 1.61 s  | 42 KiB     | hello                     |
| hello           | clang | 7   | 1    | 1.0      | 0.20 s  | 58.20 KiB  | hello                     |
| hello           | gcc   | 7   | 1    | 0.95     | 0.16 s  | 59.29 KiB  | hello                     |
| hello           | rust  | 8   | 1    | 1.07     | 0.19 s  | 127 KiB    | hello                     |
| nbody           | silk  | 360 | 1    | 1.96     | 2.50 s  | 123 KiB    | -0.169075164 -0.169083134 |
| nbody           | clang | 184 | 1    | 1.0      | 0.29 s  | 62.80 KiB  | -0.169075164 -0.169083134 |
| nbody           | gcc   | 351 | 1    | 1.91     | 0.24 s  | 62.47 KiB  | -0.169075164 -0.169083134 |
| nbody           | rust  | 217 | 1    | 1.18     | 0.29 s  | 155 KiB    | -0.169075164 -0.169083134 |
| sieve           | silk  | 594 | 33   | 1.01     | 1.85 s  | 49.50 KiB  | 3001134                   |
| sieve           | clang | 590 | 16   | 1.0      | 0.23 s  | 58.78 KiB  | 3001134                   |
| sieve           | gcc   | 579 | 33   | 0.98     | 0.19 s  | 59.87 KiB  | 3001134                   |
| sieve           | rust  | 616 | 20   | 1.04     | 0.20 s  | 127.50 KiB | 3001134                   |
| sort            | silk  | 737 | 32   | 1.59     | 2.02 s  | 60 KiB     | 3667182294609539594       |
| sort            | clang | 464 | 2    | 1.0      | 0.23 s  | 59.59 KiB  | 3667182294609539594       |
| sort            | gcc   | 452 | 4    | 0.98     | 0.18 s  | 60.76 KiB  | 3667182294609539594       |
| sort            | rust  | 89  | 2    | 0.19     | 0.38 s  | 134.50 KiB | 3667182294609539594       |
| sort-radix      | silk  | 50  | 4    | 0.11     | 1.94 s  | 53 KiB     | 3667182294609539594       |
| trees           | silk  | 578 | 21   | 1.53     | 1.86 s  | 53 KiB     | 6444382                   |
| trees           | clang | 379 | 4    | 1.0      | 0.24 s  | 60.33 KiB  | 6444382                   |
| trees           | gcc   | 363 | 2    | 0.96     | 0.35 s  | 67.01 KiB  | 6444382                   |
| trees           | zig   | 107 | 1    | 0.28     | 3.88 s  | 558 KiB    | 6444382                   |
| trees           | rust  | 384 | 8    | 1.01     | 0.23 s  | 129.50 KiB | 6444382                   |
| trees-arena     | silk  | 193 | 3    | 0.51     | 1.97 s  | 56.50 KiB  | 6444382                   |
| trees-arena     | zig   | 108 | 2    | 0.29     | 3.89 s  | 558.50 KiB | 6444382                   |
| trees-arena     | rust  | 37  | 1    | 0.1      | 0.23 s  | 128.50 KiB | 6444382                   |
| trees-flat      | silk  | 43  | 1    | 0.11     | 1.86 s  | 52 KiB     | 6444382                   |
<!-- /table -->

`vs clang` is the time divided by the clang time of the same benchmark. A Silk-only variant
(`fib-wrap`, `bytes-wrap`, `bytes-simd`, `hashmap-reserve`, `sort-radix`, `trees-arena`,
`trees-flat`) is divided by the clang time of its family (`fib`, `bytes`, `hashmap`, `sort`,
`trees`). Compile time is wall time for one build of one file; size is the executable.

## Summary

Silk code runs at C speed when it does no checked integer arithmetic in the hot loop
(`sieve`, `fib-wrap`, `bytes-wrap`). Overflow checks cost about 1.5x in call-heavy integer code
and 2x in a byte loop, because they stop LLVM from vectorizing it. Silk's standard containers
(`HashMap`, `List.sort`, `Box` on the heap) are 1.4 to 1.6x slower than the C versions. Code
that avoids them runs at Rust speed: flat arrays with index links (`trees-flat`) and an in-place
sort over a slice (`sort-radix`). Explicit SIMD and arenas, both in the standard library, make
Silk faster than plain C.

| Area | Silk vs clang | Why |
|---|---|---|
| Array loops (`sieve`) | same | Memory-bound; the bounds checks cost nothing measurable. |
| Function calls with integer adds (`fib`) | 1.5x slower | The overflow check on each `+` and `-`: `fib-wrap` uses `wrappingAdd`/`wrappingSubtract` and matches clang. gcc is 2x faster than clang here, likely from how it inlines the recursion into itself. |
| Byte scan (`bytes`) | 1.9x slower | The overflow checks: `bytes-wrap`, the same loop with `wrappingAdd`, matches clang, so LLVM vectorizes it once the checks are gone. With `silk.simd` (`bytes-simd`) Silk is 2.4x faster than clang, likely because the explicit code counts matches from a lane mask while the auto-vectorized loop widens to 64-bit counters. |
| Float math, structs (`nbody`) | 2x slower | clang `-O3` fully unrolls the 5-body pair loop (`-Rpass=loop-unroll` shows it). clang `-O2` does not unroll it and runs at Silk's speed (367 ms against 365 ms); Silk's `speed` level runs clang `-O2` (silk-lang/silk#2533). gcc `-O3` does not unroll it either. Rust is in between. |
| Hash map, `u64` keys (`hashmap`) | 1.4x slower | Same hash (splitmix64) and probing policy in every language, so the cost is in Silk's generic `HashMap` code. Likely causes, from reading `hash_map.silk`: a stored hash in each 24-byte entry, bucket states in a separate buffer, `Option` results. |
| Same, room reserved (`hashmap-reserve`) | 1.3x slower | `makeWithCapacity` so the map never grows: no gain beyond noise (175 against 183 ms, ±13 to 20 ms). The cost is in each insert and lookup, not in growth. |
| Sort 3M `u32` (`sort`) | 1.6x slower | `List.sort` is a stable bottom-up merge sort over an index permutation, then a permute. C `qsort` pays an indirect compare call per comparison. Rust's stable `slice::sort` (driftsort) is 5x faster than C and 8x faster than Silk. |
| Same, radix sort (`sort-radix`) | 0.11x | A hand-written LSD radix sort (four 8-bit passes over `asMutSlice()`, wrapping counters) is 15x faster than `List.sort`. It is a different algorithm from Rust's comparison sort, so it shows that Silk can sort fast in place, not that it beats Rust. |
| Many small heap objects (`trees`) | 1.5x slower | Silk's `SystemAllocator` calls `HeapAlloc`/`HeapFree` on the process heap, as UCRT `malloc` does. So the extra time is likely the node size and the `Box` bookkeeping, not the heap: a `Box` is 40 bytes and `Option<Box<T>>` 48 (silk-lang/silk#3038), so a node is 96 bytes against 16 in C. Zig's `smp_allocator` keeps free lists per thread and is 3.5x faster than `malloc`. |
| Same, in an arena (`trees-arena`) | 0.51x | One reused `Arena` (16 MiB chunk, reset with `RetainCapacity`) is 3x faster than Silk on the heap and faster than C `malloc`. Zig's `ArenaAllocator` is 1.8x faster again; dropping a Silk tree still visits each Box. |
| Same, flat (`trees-flat`) | 0.11x | Nodes in one reused `List<Node>` with `u32` child indexes, as in Rust's `trees-arena`: 43 ms against Rust's 37 ms. After the first tree it allocates nothing, and a node is 8 bytes. |
| Start-up (`hello`) | same | About 7 ms for the whole process in every language. Silk executables are small: 43 to 126 KiB, against about 60 KiB for C, 130 KiB for Rust and 558 KiB for Zig. |
| Compile time | 1.6 to 2.5 s per file | clang, gcc and rustc take 0.2 to 0.4 s, Zig about 3.9 s. Even `hello` takes 1.6 s in Silk, so most of it is a fixed cost per build, not the program. `silk compile --progress` on `hello`: 389 stdlib modules loaded, 234 functions generated, then the clang step takes most of the time. A second build of the same request takes as long as the first. |

## SIMD (existing `simdbench`)

`nu build.nu simdbench simdbench-avx2 --run` times scalar and `silk.simd` kernels in process
with `silk.bench.statistics` (median of 21 samples, microseconds per call):

| Build | dot scalar | dot SIMD | count scalar | count SIMD | count speed-up |
|---|---|---|---|---|---|
| `simdbench` (x86-64, SSE2) | 1749 | 520 | 5763 | 720 | 8x |
| `simdbench-avx2` (x86-64-v3) | 1695 | 582 | 5098 | 221 | 23x |

dot is 1M `f32`, count is 4 MiB of bytes. The scalar byte count runs at about 0.8 GB/s, slowed
by its overflow-checked counter (see `bytes-wrap`); the AVX2 build of the SIMD count runs at
about 19 GB/s.

## Caveats

- One machine, a laptop: thermal throttling and background load move single runs by 5 to 10%,
  and some runs much more. Ratios between 0.9 and 1.1 are noise. The whole machine also changes
  speed between sessions (an earlier run of this table was 2x slower in every language), so
  compare ratios, not milliseconds across runs.
- Silk is a development build (0.1.0-dev.119). Its numbers can change with any release.
- Silk always runs with overflow and bounds checks here. The C, Zig and Rust builds have fewer
  checks, so part of every Silk gap is the price of those checks.
- Claims marked "likely" are inferences from the numbers, not checked in the generated code.
- The C compilers are WinLibs (MinGW, UCRT); Silk uses its own LLVM and links against the
  Windows system libraries.
