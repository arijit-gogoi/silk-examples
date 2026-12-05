# How fast is Silk?

Silk 0.1.0-dev.119 on Windows 11, one laptop, x86-64. Each benchmark is the same algorithm in
Silk, C (clang 23 and gcc 16 from WinLibs), Rust 1.100 and, for the allocation benchmarks,
Zig 0.17. `nu speed/bench.nu --runs 7 --save` builds all of them, checks that every build prints
the same checksum, times them with hyperfine and rewrites the table below.

All builds target plain x86-64 (SSE2 only). Silk uses `optimization = "speed"` and
`safety = "checked"`: every integer operation traps on overflow and every index is bounds
checked. `unchecked` is rejected on Windows (`UnsupportedCombination: safety`), so there is no
Silk build without checks. Rust release builds check bounds but not overflow; C and Zig
ReleaseFast check neither.

<!-- table -->
Median of 7 runs with hyperfine after one warm-up run, 2026-12-05.

| benchmark   | lang  | ms   | ±ms | vs clang | compile | size       | output                    |
| ----------- | ----- | ---- | ---- | -------- | ------- | ---------- | ------------------------- |
| bytes       | silk  | 549  | 12   | 1.93     | 3.66 s  | 49.50 KiB  | 13107560                  |
| bytes       | clang | 284  | 8    | 1.0      | 0.54 s  | 58.78 KiB  | 13107560                  |
| bytes       | gcc   | 227  | 13   | 0.8      | 0.47 s  | 60.37 KiB  | 13107560                  |
| bytes       | zig   | 310  | 15   | 1.09     | 8.86 s  | 558 KiB    | 13107560                  |
| bytes       | rust  | 280  | 9    | 0.99     | 0.81 s  | 132.50 KiB | 13107560                  |
| bytes-simd  | silk  | 103  | 5    | 0.36     | 3.76 s  | 49.50 KiB  | 13107560                  |
| fib         | silk  | 426  | 23   | 1.52     | 3.39 s  | 47 KiB     | 39088169                  |
| fib         | clang | 281  | 8    | 1.0      | 0.43 s  | 58.80 KiB  | 39088169                  |
| fib         | gcc   | 154  | 5    | 0.55     | 0.43 s  | 60.97 KiB  | 39088169                  |
| fib         | rust  | 282  | 6    | 1.0      | 0.39 s  | 127.50 KiB | 39088169                  |
| fib-wrap    | silk  | 265  | 15   | 0.94     | 3.44 s  | 47 KiB     | 39088169                  |
| hashmap     | silk  | 275  | 19   | 1.38     | 4.18 s  | 66.50 KiB  | 500000485046 1000000      |
| hashmap     | clang | 198  | 23   | 1.0      | 0.59 s  | 59.28 KiB  | 500000485046 1000000      |
| hashmap     | gcc   | 208  | 8    | 1.05     | 0.44 s  | 60.67 KiB  | 500000485046 1000000      |
| hashmap     | rust  | 191  | 12   | 0.96     | 0.91 s  | 130 KiB    | 500000485046 1000000      |
| hello       | silk  | 9    | 1    | 0.86     | 3.12 s  | 42 KiB     | hello                     |
| hello       | clang | 10   | 0    | 1.0      | 0.37 s  | 58.20 KiB  | hello                     |
| hello       | gcc   | 11   | 0    | 1.01     | 0.30 s  | 59.29 KiB  | hello                     |
| hello       | rust  | 11   | 0    | 1.02     | 0.34 s  | 127 KiB    | hello                     |
| nbody       | silk  | 819  | 22   | 1.04     | 4.83 s  | 123 KiB    | -0.169075164 -0.169083134 |
| nbody       | clang | 788  | 15   | 1.0      | 0.55 s  | 60.28 KiB  | -0.169075164 -0.169083134 |
| nbody       | gcc   | 783  | 19   | 0.99     | 0.46 s  | 61.47 KiB  | -0.169075164 -0.169083134 |
| nbody       | rust  | 482  | 6    | 0.61     | 0.59 s  | 155 KiB    | -0.169075164 -0.169083134 |
| sieve       | silk  | 674  | 46   | 1.01     | 3.77 s  | 49.50 KiB  | 3001134                   |
| sieve       | clang | 668  | 34   | 1.0      | 0.43 s  | 58.78 KiB  | 3001134                   |
| sieve       | gcc   | 673  | 44   | 1.01     | 0.34 s  | 59.87 KiB  | 3001134                   |
| sieve       | rust  | 681  | 43   | 1.02     | 0.40 s  | 127.50 KiB | 3001134                   |
| sort        | silk  | 1263 | 52   | 1.24     | 3.81 s  | 60 KiB     | 3667182294609539594       |
| sort        | clang | 1017 | 21   | 1.0      | 0.43 s  | 59.59 KiB  | 3667182294609539594       |
| sort        | gcc   | 998  | 19   | 0.98     | 0.33 s  | 60.76 KiB  | 3667182294609539594       |
| sort        | rust  | 180  | 5    | 0.18     | 0.77 s  | 134.50 KiB | 3667182294609539594       |
| trees       | silk  | 1096 | 55   | 1.46     | 3.62 s  | 53 KiB     | 6444382                   |
| trees       | clang | 751  | 11   | 1.0      | 0.47 s  | 59.33 KiB  | 6444382                   |
| trees       | gcc   | 733  | 53   | 0.98     | 0.56 s  | 64.79 KiB  | 6444382                   |
| trees       | zig   | 241  | 6    | 0.32     | 7.87 s  | 558 KiB    | 6444382                   |
| trees       | rust  | 841  | 63   | 1.12     | 0.38 s  | 129.50 KiB | 6444382                   |
| trees-arena | silk  | 434  | 26   | 0.58     | 3.99 s  | 56.50 KiB  | 6444382                   |
| trees-arena | zig   | 232  | 7    | 0.31     | 8.50 s  | 558.50 KiB | 6444382                   |
| trees-arena | rust  | 77   | 3    | 0.1      | 0.45 s  | 128.50 KiB | 6444382                   |
<!-- /table -->

`vs clang` is the time divided by the clang time of the same benchmark. A Silk-only variant
(`fib-wrap`, `trees-arena`, `bytes-simd`) is divided by the clang time of its family (`fib`,
`trees`, `bytes`). Compile time is wall time for one cold build of one file; size is the
executable.

## Summary

Plain loops over numbers and arrays run at C speed. Silk is 1.2 to 2 times slower than C where
its checks or its standard library add work: overflow checks in tight integer code, the
allocator path for many small boxes, the hash map and the sort. Explicit SIMD and arenas, both
in the standard library, make Silk faster than plain C.

| Area | Silk vs clang | Why |
|---|---|---|
| Float math, structs (`nbody`) | same | Same LLVM code. Rust is faster here (0.6) because of its codegen for the inner loop, not checks. |
| Array loops (`sieve`) | same | Memory-bound; the bounds checks are hoisted or free. |
| Function calls with integer adds (`fib`) | 1.5x slower | Overflow check on each `+` and `-`. `fib-wrap` uses `wrappingAdd` and matches clang. gcc wins because it unrolls the recursion. |
| Byte scan (`bytes`) | 2x slower | clang, gcc, Rust and Zig vectorize the scalar loop; Silk does not. With `silk.simd` (`bytes-simd`) Silk is 2.8x faster than C, because the explicit code counts from a lane mask and the auto-vectorized C widens to 64-bit counters. |
| Hash map, `u64` keys (`hashmap`) | 1.4x slower | Same hash and probing policy in every language. The cost is in Silk's generic `HashMap` code (state bytes, stored hashes, `Option` results). |
| Sort 3M `u32` (`sort`) | 1.25x slower | `List.sort` is a stable merge sort over an index permutation, then a permute. C `qsort` pays an indirect compare call per comparison; Rust's pattern-defeating sort is 5.7x faster than both. |
| Many small heap objects (`trees`) | 1.45x slower | Silk's `SystemAllocator` calls `HeapAlloc`/`HeapFree` on the process heap, as UCRT `malloc` does, so the extra time is Box and Drop bookkeeping. Zig's `smp_allocator` keeps free lists per thread and is 3x faster than `malloc`. |
| Same, in an arena (`trees-arena`) | 0.55x | One reused `Arena` (16 MiB chunk, reset with `RetainCapacity`) is 2.5x faster than Silk on the heap and faster than C `malloc`. Zig's `ArenaAllocator` is 1.9x faster again, since dropping a Silk tree still visits each Box. Rust's version keeps nodes in one reused `Vec` with index links, so it allocates nothing after the first tree. |
| Start-up (`hello`) | same | Silk's runtime starts as fast as C (about 10 ms for the whole process). Executables are small: 42 to 123 KiB, against about 59 KiB for C, 130 KiB for Rust and 558 KiB for Zig. |
| Compile time | 3.1 to 4.8 s per file | clang, gcc and rustc take 0.3 to 0.9 s, Zig 8 to 9 s. Even `hello` takes 3.1 s in Silk, so most of it is fixed cost per build (probably the standard library), not the program. |

## SIMD (existing `simdbench`)

`nu build.nu simdbench simdbench-avx2 --run` times scalar and `silk.simd` kernels in process
with `silk.bench.statistics` (median of 21 samples, microseconds per call):

| Build | dot scalar | dot SIMD | count scalar | count SIMD | count speed-up |
|---|---|---|---|---|---|
| `simdbench` (x86-64, SSE2) | 1749 | 520 | 5763 | 720 | 8x |
| `simdbench-avx2` (x86-64-v3) | 1695 | 582 | 5098 | 221 | 23x |

dot is 1M `f32`, count is 4 MiB of bytes. The scalar byte count runs at about 0.8 GB/s; the
AVX2 build of the SIMD count runs at about 19 GB/s.

## Caveats

- One machine, a laptop: thermal throttling and background load move single runs by 5 to 10%,
  and some runs much more. Ratios under 1.1 are noise.
- Silk is a development build (0.1.0-dev.119). Its numbers can change with any release.
- Silk always runs with overflow and bounds checks here. The C, Zig and Rust builds have fewer
  checks, so part of every Silk gap is the price of those checks.
- The C compilers are WinLibs (MinGW, UCRT); Silk uses its own LLVM and links against the
  Windows system libraries.
