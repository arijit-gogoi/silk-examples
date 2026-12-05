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

| benchmark   | lang  | ms   | ±ms | vs clang | compile | size       | output                    |
| ----------- | ----- | ---- | ---- | -------- | ------- | ---------- | ------------------------- |
| bytes       | silk  | 535  | 10   | 1.96     | 3.65 s  | 49.50 KiB  | 13107560                  |
| bytes       | clang | 272  | 9    | 1.0      | 0.63 s  | 62.28 KiB  | 13107560                  |
| bytes       | gcc   | 225  | 6    | 0.83     | 0.37 s  | 60.37 KiB  | 13107560                  |
| bytes       | zig   | 308  | 8    | 1.13     | 7.72 s  | 558 KiB    | 13107560                  |
| bytes       | rust  | 272  | 9    | 1.0      | 0.55 s  | 132.50 KiB | 13107560                  |
| bytes-simd  | silk  | 102  | 4    | 0.38     | 3.39 s  | 49.50 KiB  | 13107560                  |
| bytes-wrap  | silk  | 274  | 8    | 1.01     | 3.33 s  | 49.50 KiB  | 13107560                  |
| fib         | silk  | 404  | 12   | 1.5      | 3.28 s  | 47 KiB     | 39088169                  |
| fib         | clang | 270  | 14   | 1.0      | 0.42 s  | 58.80 KiB  | 39088169                  |
| fib         | gcc   | 139  | 6    | 0.51     | 0.39 s  | 60.97 KiB  | 39088169                  |
| fib         | rust  | 275  | 11   | 1.02     | 0.33 s  | 127.50 KiB | 39088169                  |
| fib-wrap    | silk  | 259  | 8    | 0.96     | 3.49 s  | 47 KiB     | 39088169                  |
| hashmap     | silk  | 299  | 23   | 1.43     | 4.19 s  | 66.50 KiB  | 500000485046 1000000      |
| hashmap     | clang | 209  | 16   | 1.0      | 0.49 s  | 59.28 KiB  | 500000485046 1000000      |
| hashmap     | gcc   | 207  | 14   | 0.99     | 0.39 s  | 60.56 KiB  | 500000485046 1000000      |
| hashmap     | rust  | 186  | 12   | 0.89     | 0.61 s  | 130 KiB    | 500000485046 1000000      |
| hello       | silk  | 9    | 1    | 0.82     | 3.05 s  | 42 KiB     | hello                     |
| hello       | clang | 11   | 2    | 1.0      | 0.36 s  | 58.20 KiB  | hello                     |
| hello       | gcc   | 10   | 0    | 0.88     | 0.28 s  | 59.29 KiB  | hello                     |
| hello       | rust  | 11   | 0    | 0.98     | 0.32 s  | 127 KiB    | hello                     |
| nbody       | silk  | 786  | 18   | 1.97     | 4.71 s  | 123 KiB    | -0.169075164 -0.169083134 |
| nbody       | clang | 399  | 7    | 1.0      | 0.58 s  | 62.80 KiB  | -0.169075164 -0.169083134 |
| nbody       | gcc   | 774  | 18   | 1.94     | 0.43 s  | 62.47 KiB  | -0.169075164 -0.169083134 |
| nbody       | rust  | 481  | 11   | 1.21     | 0.47 s  | 155 KiB    | -0.169075164 -0.169083134 |
| sieve       | silk  | 700  | 45   | 1.02     | 3.71 s  | 49.50 KiB  | 3001134                   |
| sieve       | clang | 689  | 49   | 1.0      | 0.43 s  | 58.78 KiB  | 3001134                   |
| sieve       | gcc   | 698  | 39   | 1.01     | 0.36 s  | 59.87 KiB  | 3001134                   |
| sieve       | rust  | 718  | 32   | 1.04     | 0.36 s  | 127.50 KiB | 3001134                   |
| sort        | silk  | 1241 | 25   | 1.22     | 3.77 s  | 60 KiB     | 3667182294609539594       |
| sort        | clang | 1014 | 11   | 1.0      | 0.43 s  | 59.59 KiB  | 3667182294609539594       |
| sort        | gcc   | 991  | 8    | 0.98     | 0.35 s  | 60.76 KiB  | 3667182294609539594       |
| sort        | rust  | 192  | 10   | 0.19     | 0.74 s  | 134.50 KiB | 3667182294609539594       |
| trees       | silk  | 1090 | 61   | 1.42     | 3.49 s  | 53 KiB     | 6444382                   |
| trees       | clang | 768  | 15   | 1.0      | 0.48 s  | 60.33 KiB  | 6444382                   |
| trees       | gcc   | 719  | 26   | 0.94     | 0.75 s  | 67.01 KiB  | 6444382                   |
| trees       | zig   | 230  | 4    | 0.3      | 7.86 s  | 558 KiB    | 6444382                   |
| trees       | rust  | 795  | 20   | 1.03     | 0.41 s  | 129.50 KiB | 6444382                   |
| trees-arena | silk  | 430  | 27   | 0.56     | 3.80 s  | 56.50 KiB  | 6444382                   |
| trees-arena | zig   | 234  | 6    | 0.3      | 7.96 s  | 558.50 KiB | 6444382                   |
| trees-arena | rust  | 71   | 2    | 0.09     | 0.39 s  | 128.50 KiB | 6444382                   |
<!-- /table -->

`vs clang` is the time divided by the clang time of the same benchmark. A Silk-only variant
(`fib-wrap`, `bytes-wrap`, `bytes-simd`, `trees-arena`) is divided by the clang time of its
family (`fib`, `bytes`, `trees`). Compile time is wall time for one build of one file; size is
the executable.

## Summary

Silk code runs at C speed when it does no checked integer arithmetic in the hot loop
(`sieve`, `fib-wrap`, `bytes-wrap`). Overflow checks cost about 1.5x in call-heavy integer code
and 2x in a byte loop, because they stop LLVM from vectorizing it. Silk's standard containers
(`HashMap`, `List.sort`, `Box` on the heap) are 1.2 to 1.5x slower than the C versions. Explicit
SIMD and arenas, both in the standard library, make Silk faster than plain C.

| Area | Silk vs clang | Why |
|---|---|---|
| Array loops (`sieve`) | same | Memory-bound; the bounds checks cost nothing measurable. |
| Function calls with integer adds (`fib`) | 1.5x slower | The overflow check on each `+` and `-`: `fib-wrap` uses `wrappingAdd`/`wrappingSubtract` and matches clang. gcc is 2x faster than clang here, likely from how it inlines the recursion into itself. |
| Byte scan (`bytes`) | 2x slower | The overflow checks: `bytes-wrap`, the same loop with `wrappingAdd`, matches clang, so LLVM vectorizes it once the checks are gone. With `silk.simd` (`bytes-simd`) Silk is 2.6x faster than clang, likely because the explicit code counts matches from a lane mask while the auto-vectorized loop widens to 64-bit counters. |
| Float math, structs (`nbody`) | 2x slower | clang `-O3` fully unrolls the 5-body pair loop (`-Rpass=loop-unroll` shows it; `-O2` does not and runs at Silk's speed, 790 ms). Silk's `speed` level and gcc `-O3` do not unroll it. Rust is in between. |
| Hash map, `u64` keys (`hashmap`) | 1.4x slower | Same hash (splitmix64) and probing policy in every language, so the cost is in Silk's generic `HashMap` code: state bytes, a stored hash per entry, `Option` results. |
| Sort 3M `u32` (`sort`) | 1.2x slower | `List.sort` is a stable merge sort over an index permutation, then a permute. C `qsort` pays an indirect compare call per comparison. Rust's stable `slice::sort` (driftsort) is 5x faster than C and 6.5x faster than Silk. |
| Many small heap objects (`trees`) | 1.4x slower | Silk's `SystemAllocator` calls `HeapAlloc`/`HeapFree` on the process heap, as UCRT `malloc` does. So the extra time is likely Box and Drop bookkeeping, not the heap. Zig's `smp_allocator` keeps free lists per thread and is 3x faster than `malloc`. |
| Same, in an arena (`trees-arena`) | 0.56x | One reused `Arena` (16 MiB chunk, reset with `RetainCapacity`) is 2.5x faster than Silk on the heap and faster than C `malloc`. Zig's `ArenaAllocator` is 1.8x faster again; dropping a Silk tree still visits each Box. Rust's version keeps nodes in one reused `Vec` with index links, so it allocates nothing after the first tree. |
| Start-up (`hello`) | same | About 10 ms for the whole process in every language. Silk executables are small: 42 to 123 KiB, against about 60 KiB for C, 130 KiB for Rust and 558 KiB for Zig. |
| Compile time | 3.1 to 4.7 s per file | clang, gcc and rustc take 0.3 to 0.8 s, Zig about 8 s. Even `hello` takes 3 s in Silk, so most of it is a fixed cost per build, not the program. |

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
  and some runs much more. Ratios between 0.9 and 1.1 are noise.
- Silk is a development build (0.1.0-dev.119). Its numbers can change with any release.
- Silk always runs with overflow and bounds checks here. The C, Zig and Rust builds have fewer
  checks, so part of every Silk gap is the price of those checks.
- Claims marked "likely" are inferences from the numbers, not checked in the generated code.
- The C compilers are WinLibs (MinGW, UCRT); Silk uses its own LLVM and links against the
  Windows system libraries.
