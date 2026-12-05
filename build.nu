# Build and run the examples with `silk compile --request`.
# `silk run`/`silk build` fail on Windows (silk-lang/silk#3437), so this script writes a
# request file for each example into build/ and compiles that.
#
#   nu build.nu                  build every example (no run)
#   nu build.nu fizz door --run  build and run some examples
#   nu build.nu --list           show the examples and their settings

const ROOT = path self .

# Settings that differ from the default profile (cpu x86-64 + sse2, no optimization, debug,
# single threading). Keep threading single: `multi` gives `UnsupportedCombination: threading`
# on Windows, and native threads work without it. The key is the output name; `dir` defaults to the key.
const EXAMPLES = {
  arrays: {}
  clock: {}
  closures: {}
  door: {}
  errors: {}
  fibers: {}
  fizz: {}
  gpu: {link: ["gpu/lib/OpenCL.lib"]}
  httpd: {}
  httpget: {}
  jsonplay: {}
  lists: {}
  memo: {}
  pool: {}
  raii: {}
  raylib: {link: ["raylib/lib/raylib.lib"], dlls: ["~/scoop/apps/raylib-mingw/current/lib/raylib.dll"]}
  rpn: {}
  services: {}
  simdbench: {optimization: speed, debug: false}
  simdbench-avx2: {dir: simdbench, cpu: x86-64-v3, features: [sse2 avx avx2 fma], optimization: speed, debug: false}
  starfall: {link: ["starfall/lib/raylib.lib"], dlls: ["~/scoop/apps/raylib-mingw/current/lib/raylib.dll"]}
  stealing: {}
  threads: {}
  traits: {}
  wsecho: {}
}

const TEMPLATE = r#'version = 1
name = "{{DIR}}"
artifact = "executable"
root = "{{SRC}}/main.silk"
root-module = "main.silk"
output = "{{OUT}}"
stdlib = "{{STDLIB}}"
profile = {target = "x86_64-pc-windows-msvc", cpu = "{{CPU}}", cpu-features = [{{FEATURES}}], libc = "system", entry = "default", runtime = "default", link = "dynamic", code-model = "small", relocation = "pic", optimization = "{{OPT}}", debug = {{DEBUG}}, safety = "checked", threading = "{{THREADING}}", sanitizers = [], unwind = "none", backend = "llvm", codegen-units = 1}
packages = [{name = "{{DIR}}", version = "0.1.0", directory = "{{PKG}}", source = "{{SRC}}", dependencies = [], exports = [], parameters = [], modules = [], external = false}]
composition = {runtime = {package = "silk", module = "silk/platform/windows/start.silk"}, support = [], retention = [], storage = {create = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_create"}, acquire = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_acquire"}, release = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_release"}, destroy = {package = "silk", module = "silk/concurrency/execution_storage.silk", declaration = "silk_execution_storage_destroy"}}, trace-directive = {enter = {package = "silk", module = "silk/trace/hook.silk", declaration = "enter"}, exit = {package = "silk", module = "silk/trace/hook.silk", declaration = "exit"}, failed = {package = "silk", module = "silk/trace/hook.silk", declaration = "failed"}, cancelled = {package = "silk", module = "silk/trace/hook.silk", declaration = "cancelled"}}}
native = {sources = [], link = [{{LINK}}]}
emit = "final"
'#

# silk wants absolute paths as `/C:/a/b`; any other form fails with "invalid path".
def silk-path [p: string]: nothing -> string {
  $"/($p | path expand | str replace --all '\' '/')"
}

def scoop-app [app: string]: nothing -> string {
  $env.USERPROFILE | path join scoop apps $app current | path expand
}

def settings [name: string]: nothing -> record {
  {dir: $name, cpu: x86-64, features: [sse2], optimization: none, debug: true, threading: single, link: [], dlls: []}
  | merge ($EXAMPLES | get $name)
}

def build-one [name: string, stdlib: string]: nothing -> bool {
  let s = settings $name
  let out = $ROOT | path join build $"($name).exe"
  for l in $s.link { ensure-import-lib ($ROOT | path join $l) }
  for d in $s.dlls { cp ($d | path expand) ($ROOT | path join build) }
  let request = $TEMPLATE
    | str replace --all '{{DIR}}' $s.dir
    | str replace --all '{{SRC}}' (silk-path ($ROOT | path join $s.dir src))
    | str replace --all '{{PKG}}' (silk-path ($ROOT | path join $s.dir))
    | str replace --all '{{OUT}}' (silk-path $out)
    | str replace --all '{{STDLIB}}' $stdlib
    | str replace --all '{{CPU}}' $s.cpu
    | str replace --all '{{FEATURES}}' ($s.features | each {|f| $'"($f)"' } | str join ', ')
    | str replace --all '{{OPT}}' $s.optimization
    | str replace --all '{{DEBUG}}' ($s.debug | into string)
    | str replace --all '{{THREADING}}' $s.threading
    | str replace --all '{{LINK}}' ($s.link | each {|l| $'{kind = "archive", value = "(silk-path ($ROOT | path join $l))", weak = false, needed = false}' } | str join ', ')
  let file = $ROOT | path join build $"($name).toml"
  $request | save --force $file
  print $"===== ($name)"
  let result = do { ^silk compile --request $file } | complete
  print -n $result.stdout $result.stderr
  $result.exit_code == 0 and ($out | path exists)
}

# Each .lib in `link` is an import library made from the .def file beside it with llvm-dlltool:
# gpu/lib/OpenCL.lib for C:\Windows\System32\OpenCL.dll, raylib/lib/raylib.lib for raylib.dll.
def ensure-import-lib [lib: string]: nothing -> nothing {
  let def = $lib | str replace --regex '\.lib$' '.def'
  if not ($lib | path exists) and ($def | path exists) {
    ^llvm-dlltool -m i386:x86-64 -d $def -l $lib
  }
}

def main [
  ...names: string   # examples to build; all of them when empty
  --run (-r)         # run each example after it builds
  --list (-l)        # print the examples and their settings
] {
  if $list {
    return ($EXAMPLES | columns | each {|n| settings $n | insert name $n | move name --first })
  }
  let unknown = $names | where {|n| $n not-in ($EXAMPLES | columns) }
  if ($unknown | is-not-empty) { error make {msg: $"unknown example: ($unknown | str join ', ')"} }
  let names = if ($names | is-empty) { $EXAMPLES | columns } else { $names }

  mkdir ($ROOT | path join build)
  let stdlib = silk-path (scoop-app silk | path join lib silk stdlib)
  # Optimized builds call a clang that rejects `-cc1` unless SILK_CLANG names scoop's LLVM clang.
  $env.SILK_CLANG = $env.SILK_CLANG? | default (scoop-app llvm | path join bin clang.exe)

  let failed = $names | where {|n|
    let ok = build-one $n $stdlib
    if $ok and $run {
      cd ($ROOT | path join build)
      ^$"./($n).exe"
      print $"exit ($env.LAST_EXIT_CODE)"
    }
    not $ok
  }
  if ($failed | is-not-empty) { error make {msg: $"build failed: ($failed | str join ', ')"} }
}
