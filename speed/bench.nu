# How fast is Silk? Builds each benchmark in speed/<name>/ as Silk, C (clang and gcc), Zig and Rust,
# checks that every build prints the same output, then times them with hyperfine.
#
#   nu speed/bench.nu                     every benchmark
#   nu speed/bench.nu fib sieve           some of them
#   nu speed/bench.nu --runs 10           more runs per program (default 5)
#   nu speed/bench.nu --save              also write speed/RESULTS.md
#
# Every build targets plain x86-64 (SSE2 only) with full optimization, so no compiler gets newer
# instructions than the others. Silk builds keep `safety = "checked"` (overflow and bounds checks):
# `unchecked` gives `UnsupportedCombination: safety` on Windows.

const ROOT = path self .
const WINLIBS = 'mingw-winlibs-llvm-ucrt'

const TEMPLATE = r#'version = 1
name = "{{NAME}}"
artifact = "executable"
root = "{{SRC}}/main.silk"
root-module = "main.silk"
output = "{{OUT}}"
stdlib = "{{STDLIB}}"
profile = {target = "x86_64-pc-windows-msvc", cpu = "x86-64", cpu-features = ["sse2"], libc = "system", entry = "default", runtime = "default", link = "dynamic", code-model = "small", relocation = "pic", optimization = "speed", debug = false, safety = "checked", threading = "single", sanitizers = [], unwind = "none", backend = "llvm", codegen-units = 1}
packages = [{name = "{{NAME}}", version = "0.1.0", directory = "{{SRC}}", source = "{{SRC}}", dependencies = [], exports = [], parameters = [], modules = [], external = false}]
composition = {runtime = {package = "silk", module = "silk/platform/windows/start.silk"}, support = [], retention = [], storage = {create = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_create"}, acquire = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_acquire"}, release = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_release"}, destroy = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_destroy"}}, trace-directive = {enter = {package = "silk", module = "silk/trace/hook.silk", declaration = "enter"}, exit = {package = "silk", module = "silk/trace/hook.silk", declaration = "exit"}, failed = {package = "silk", module = "silk/trace/hook.silk", declaration = "failed"}, cancelled = {package = "silk", module = "silk/trace/hook.silk", declaration = "cancelled"}}}
native = {sources = [], link = []}
emit = "final"
'#

# silk wants absolute paths as `/C:/a/b`; any other form fails with "invalid path".
def silk-path [p: string]: nothing -> string {
  $"/($p | path expand | str replace --all '\' '/')"
}

def scoop-app [app: string]: nothing -> string {
  $env.USERPROFILE | path join scoop apps $app current | path expand
}

def out-dir []: nothing -> string { $ROOT | path join .. build speed | path expand }

def benchmarks []: nothing -> list<string> {
  ls $ROOT | where type == dir | get name | path basename
  | where {|n| ($ROOT | path join $n main.silk | path exists) }
  | sort
}

# The compilers. Scoop's LLVM clang targets MSVC and has no MSVC libraries here, so C uses the
# clang and gcc from WinLibs (MinGW, UCRT). All three C/Rust builds use the system LLVM or GCC,
# not the LLVM inside Silk.
def compilers []: nothing -> list<record> {
  let winlibs = scoop-app $WINLIBS | path join bin
  [
    {lang: silk, file: main.silk, build: {|src, exe| silk-build $src $exe }}
    {lang: clang, file: main.c, build: {|src, exe| ^($winlibs | path join clang.exe) -O2 -march=x86-64 -o $exe $src }}
    {lang: gcc, file: main.c, build: {|src, exe| ^($winlibs | path join gcc.exe) -O2 -march=x86-64 -o $exe $src }}
    {lang: zig, file: main.zig, build: {|src, exe| ^zig build-exe -O ReleaseFast -fstrip -mcpu x86_64 $src $'-femit-bin=($exe)' }}
    {lang: rust, file: main.rs, build: {|src, exe| ^rustc -C opt-level=3 -C target-cpu=x86-64 -C codegen-units=1 -o $exe $src }}
  ]
}

def silk-build [src: string, exe: string]: nothing -> nothing {
  let dir = $src | path dirname
  let name = $dir | path basename
  let request = $TEMPLATE
    | str replace --all '{{NAME}}' $name
    | str replace --all '{{SRC}}' (silk-path $dir)
    | str replace --all '{{OUT}}' (silk-path $exe)
    | str replace --all '{{STDLIB}}' (silk-path (scoop-app silk | path join lib silk stdlib))
  let file = out-dir | path join $"($name)-silk.toml"
  $request | save --force $file
  let result = do { ^silk compile --request $file } | complete
  if $result.exit_code != 0 {
    print -e $result.stdout $result.stderr
    error make --unspanned {msg: $"silk build of ($name) failed"}
  }
}

# Builds one benchmark in every language. Returns one row per build with compile time and size.
def build [name: string]: nothing -> list<record> {
  compilers | where {|c| $ROOT | path join $name $c.file | path exists } | each {|c|
    let src = $ROOT | path join $name $c.file
    let exe = out-dir | path join $"($name)-($c.lang).exe"
    let took = timeit { do $c.build $src $exe }
    {name: $name, lang: $c.lang, exe: $exe, compile: ($took / 1ms | math round | into int | $in * 1ms), size: (ls $exe | get 0.size)}
  }
}

# Runs every build once. All of them must print the same output: the output is the checksum that
# proves each language did the same work and the optimizer did not delete it.
def check [builds: list<record>]: nothing -> string {
  # Silk's stdlib prints only to stderr (StderrWriter.print), so compare both streams together.
  let outputs = $builds | each {|b| let r = do { ^$b.exe } | complete; {lang: $b.lang, out: ($r.stdout + $r.stderr | str replace --all (char cr) '' | str trim)} }
  let first = $outputs | first
  let wrong = $outputs | where out != $first.out
  if ($wrong | is-not-empty) {
    error make {msg: $"($builds.0.name): outputs differ:\n($outputs | each {|o| $'  ($o.lang): ($o.out)' } | str join (char nl))"}
  }
  $first.out | lines | str join ' '
}

def time-all [builds: list<record>, runs: int]: nothing -> list<record> {
  let json = out-dir | path join $"($builds.0.name).json"
  ^hyperfine --style none --warmup 1 --runs $runs --export-json $json ...($builds | get exe | each {|e| $'"($e)"' })
  open $json | get results | zip $builds | each {|p|
    # hyperfine 2 JSON: results[].summary.time_wall_clock.{median, stddev} in seconds.
    let wall = $p.0.summary.time_wall_clock
    $p.1 | insert median ($wall.median * 1000 | math round --precision 1) | insert stddev ($wall.stddev * 1000 | math round --precision 1)
  }
}

# Writes the table into speed/RESULTS.md between the `<!-- table -->` and `<!-- /table -->`
# lines, so the hand-written analysis around it stays. A file without the markers is replaced.
def save-table [table: list<record>, runs: int]: nothing -> nothing {
  let file = $ROOT | path join RESULTS.md
  let md = $table
    | update ms {|r| $r.ms | math round | into int }
    | update "±ms" {|r| $r."±ms" | math round | into int }
    | update compile {|r| $r.compile | format duration sec | str replace ' sec' ' s' }
    | update size {|r| $r.size | format filesize KiB | str replace '.0 ' ' ' }
  let block = $"<!-- table -->\nMedian of ($runs) runs with hyperfine after one warm-up run, (date now | format date '%Y-%m-%d').\n\n($md | to md --pretty)\n<!-- /table -->"
  let old = if ($file | path exists) { open --raw $file } else { "" }
  let text = if ($old | str contains '<!-- table -->') {
    $old | str replace --regex '(?s)<!-- table -->.*<!-- /table -->' $block
  } else {
    $"# Results\n\n($block)\n"
  }
  $text | save --force $file
}

def main [
  ...names: string   # benchmarks to run; all of them when empty
  --runs: int = 5    # hyperfine runs per program
  --save             # write the table to speed/RESULTS.md
] {
  let all = benchmarks
  let unknown = $names | where {|n| $n not-in $all }
  if ($unknown | is-not-empty) { error make {msg: $"unknown benchmark: ($unknown | str join ', ')"} }
  let names = if ($names | is-empty) { $all } else { $names }
  mkdir (out-dir)
  # Optimized Silk builds call a clang that rejects `-cc1` unless SILK_CLANG names scoop's clang.
  $env.SILK_CLANG = $env.SILK_CLANG? | default (scoop-app llvm | path join bin clang.exe)

  let rows = $names | each {|n|
    print $"===== ($n)"
    let builds = build $n
    let output = check $builds
    time-all $builds $runs | each {|r|
      {benchmark: $n, lang: $r.lang, "ms": $r.median, "±ms": $r.stddev, compile: $r.compile, size: $r.size, output: $output}
    }
  } | flatten
  # Ratio against clang: same LLVM optimizer family, so it shows what the language costs.
  let table = $rows | each {|r|
    # A variant such as trees-arena has no C build: compare it with its family's clang (trees).
    let family = $r.benchmark | split row '-' | first
    let base = $rows | where benchmark == $r.benchmark and lang == clang | get -o 0.ms
      | default ($rows | where benchmark == $family and lang == clang | get -o 0.ms)
    $r | insert "vs clang" (if $base == null or $base == 0 { null } else { $r.ms / $base | math round --precision 2 })
  } | move "vs clang" --after "±ms"
  if $save { save-table $table $runs }
  $table
}
