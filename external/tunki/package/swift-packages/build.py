#!/usr/bin/env python3
"""Build one Swift package's modules without SwiftPM.

The recipe's spec (written by scripts/gen-swift-package-recipes.py from the
package's manifest) lists each module the image needs: its kind, its sources
and settings, the modules it depends on, and whether it is built for the
target, for the build machine, or for both. Modules of other packages are
found through the outputs of their recipes, each of which records its modules
in share/swift-packages/<package>.json.

Target modules are installed as:
  Swift   /System/Library/Frameworks/<Module>.framework
  C       /usr/lib/swift-packages/lib<Module>.dylib and
          /usr/include/swift-packages/<Module>/ with a module map
  system  /usr/include/swift-packages/<Module>/ (the module map and its headers)
Build-machine modules (for macros and generator tools) are static libraries in
share/swift-packages/host.
"""

import argparse
import concurrent.futures
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import threading

C_EXTENSIONS = (".c", ".m", ".cc", ".cpp", ".cxx", ".mm", ".s", ".S")
CXX_EXTENSIONS = (".cc", ".cpp", ".cxx", ".mm")

parser = argparse.ArgumentParser()
parser.add_argument("--spec", required=True)
parser.add_argument("--src", required=True)
parser.add_argument("--out", required=True)
parser.add_argument("--work", required=True)
parser.add_argument("--dep", action="append", default=[], help="output of a recipe this one depends on")
parser.add_argument("--swiftc", required=True)
parser.add_argument("--clang", required=True)
parser.add_argument("--target", required=True, help="the target triple, e.g. x86_64-apple-macosx14.0")
parser.add_argument("--sdk", required=True)
parser.add_argument("--swift-flag", action="append", default=[], help="added to every target Swift command")
parser.add_argument("--c-flag", action="append", default=[], help="added to every target C command")
parser.add_argument("--host-swift-flag", action="append", default=[], help="added to every build-machine Swift command")
parser.add_argument("--host-c-flag", action="append", default=[])
parser.add_argument("--host-clang", default=None)
parser.add_argument("--ar", default="ar", help="archiver for the build machine's C libraries")
parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
args = parser.parse_args()

spec = json.load(open(args.spec))
package = spec["package"]
src = os.path.abspath(args.src)
out = os.path.abspath(args.out)
work = os.path.abspath(args.work)
arch = args.target.split("-")[0]
module_triple = "%s-apple-macos" % arch
host_clang = args.host_clang or args.clang

FRAMEWORKS = "System/Library/Frameworks"
CLIBS = "usr/lib/swift-packages"
CINCLUDE = "usr/include/swift-packages"
HOST = "share/swift-packages/host"

os.makedirs(work, exist_ok=True)
log_lock = threading.Lock()


def log(*parts):
    with log_lock:
        print(*parts, flush=True)


def run(cmd, cwd=None):
    result = subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if result.returncode != 0:
        with log_lock:
            print(" ".join(cmd))
            print(result.stdout)
        raise SystemExit("%s: command failed" % package)
    elif result.stdout.strip():
        with log_lock:
            print(result.stdout.rstrip())


# Modules of the recipes this one depends on, by name, with the output each is in.
# Each output records the outputs it was built against, so the modules those
# provide are found as well.
known = {}
dependency_outputs = []


def load_output(dep):
    dep = os.path.abspath(dep)
    if dep in dependency_outputs:
        return
    dependency_outputs.append(dep)
    meta_dir = os.path.join(dep, "share/swift-packages")
    for name in sorted(os.listdir(meta_dir)) if os.path.isdir(meta_dir) else []:
        if not name.endswith(".json"):
            continue
        meta = json.load(open(os.path.join(meta_dir, name)))
        for module in meta["modules"]:
            known[module["name"]] = dict(module, output=dep)
        for inner in meta.get("dependencies", []):
            load_output(inner)


for dep in args.dep:
    load_output(dep)

modules = {m["name"]: m for m in spec["modules"]}
for name, module in modules.items():
    known[name] = dict(module, output=out)


def closure(name, platform):
    """The module and every module it depends on, dependencies first."""
    order, seen = [], set()

    def visit(n):
        if n in seen:
            return
        seen.add(n)
        if n not in known:
            raise SystemExit("%s: module %s is not built by this recipe or its dependencies" % (package, n))
        for d in known[n].get("deps", []):
            if platform in known[d].get("platforms", ["target"]):
                visit(d)
        order.append(n)

    visit(name)
    return order


def target_paths(name):
    m = known[name]
    root = m["output"]
    if m["kind"] == "swift":
        return {"framework": os.path.join(root, FRAMEWORKS)}
    inc = os.path.join(root, CINCLUDE, name)
    return {"include": inc, "modulemap": os.path.join(inc, "module.modulemap"),
            "lib": os.path.join(root, CLIBS) if m.get("hasLibrary") else None}


def host_paths(name):
    m = known[name]
    root = os.path.join(m["output"], HOST)
    return {"modules": os.path.join(root, "modules"), "lib": os.path.join(root, "lib"),
            "include": os.path.join(root, "include", name)}


def module_dir(module):
    return os.path.join(src, module.get("path") or os.path.join("Sources", module["name"]))


def module_sources(module, extensions):
    base = module_dir(module)
    excluded = [os.path.normpath(os.path.join(base, e)) for e in module.get("exclude", [])]
    resources = [os.path.normpath(os.path.join(base, r["path"])) for r in module.get("resources", [])]
    skip = excluded + resources
    roots = [os.path.join(base, s) for s in module["sources"]] if module.get("sources") else [base]
    found = []
    for root in roots:
        if os.path.isfile(root):
            candidates = [root]
        else:
            candidates = []
            for d, dirs, files in os.walk(root):
                dirs[:] = sorted(x for x in dirs if not x.endswith((".docc", ".xcassets")))
                candidates += [os.path.join(d, f) for f in sorted(files)]
        for path in candidates:
            norm = os.path.normpath(path)
            if any(norm == s or norm.startswith(s + os.sep) for s in skip):
                continue
            if path.endswith(extensions):
                found.append(path)
    return found


def public_headers(module):
    return os.path.join(module_dir(module), module.get("publicHeadersPath") or "include")


def generated_module_map(name, include):
    """A module map like the one SwiftPM writes for a C target without its own."""
    if os.path.isfile(os.path.join(include, name + ".h")):
        return 'module %s {\n    umbrella header "%s.h"\n    export *\n}\n' % (name, name)
    if os.path.isfile(os.path.join(include, name, name + ".h")):
        return 'module %s {\n    umbrella header "%s/%s.h"\n    export *\n}\n' % (name, name, name)
    return 'module %s {\n    umbrella "."\n    export *\n}\n' % name


def install_c_headers(module, dest):
    name = module["name"]
    if os.path.isdir(dest):
        shutil.rmtree(dest)
    if module["kind"] == "system":
        shutil.copytree(module_dir(module), dest, ignore=shutil.ignore_patterns("*.swift"))
    else:
        include = public_headers(module)
        if os.path.isdir(include):
            shutil.copytree(include, dest)
        else:
            os.makedirs(dest)
    mm = os.path.join(dest, "module.modulemap")
    if not os.path.isfile(mm):
        open(mm, "w").write(generated_module_map(name, dest))


def read_pc_file(name, what):
    """A library's own flags from its .pc file, without those of the packages
    it requires, for when pkg-config cannot find all of them."""
    for directory in os.environ.get("PKG_CONFIG_PATH", "").split(os.pathsep):
        path = os.path.join(directory, name + ".pc")
        if directory and os.path.isfile(path):
            break
    else:
        return []
    variables, fields = {"pcfiledir": os.path.dirname(path)}, {}
    expand = lambda text: re.sub(r"\$\{(\w+)\}", lambda m: variables.get(m.group(1), ""), text)
    for line in open(path):
        line = line.strip()
        if re.match(r"^\w+=", line):
            key, value = line.split("=", 1)
            variables[key] = expand(value)
        elif re.match(r"^[\w.]+:", line):
            key, value = line.split(":", 1)
            fields[key] = expand(value.strip())
    return shlex.split(fields.get("Cflags" if what == "--cflags" else "Libs", ""))


def pkg_config(module, what):
    names = module.get("pkgConfig")
    if not names:
        return []
    if shutil.which("pkg-config"):
        result = subprocess.run(["pkg-config", what] + names.split(), stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if result.returncode == 0:
            return result.stdout.split()
        log("pkg-config %s %s: %s" % (what, names, result.stderr.strip()))
    return [flag for name in names.split() for flag in read_pc_file(name, what)]


def c_import_flags(deps, paths, xcc):
    """Compiler flags that make the C and system modules among deps importable."""
    flags = []
    for d in deps:
        if known[d]["kind"] not in ("c", "system"):
            continue
        p = paths(d)
        mm = os.path.join(p["include"], "module.modulemap")
        flags += [xcc, "-fmodule-map-file=" + mm, xcc, "-I" + p["include"]]
        for f in pkg_config(known[d], "--cflags"):
            flags += [xcc, f]
    return [f for f in flags if f]


def swift_settings(module, platform):
    flags = ["-D", "SWIFT_PACKAGE", "-Xcc", "-DSWIFT_PACKAGE"]
    for define in module.get("cDefines", []):
        flags += ["-Xcc", "-D" + define]
    for define in module.get("swiftDefines", []):
        flags += ["-D", define]
    for feature in module.get("experimentalFeatures", []):
        flags += ["-enable-experimental-feature", feature]
    for feature in module.get("upcomingFeatures", []):
        flags += ["-enable-upcoming-feature", feature]
    if module.get("strictMemorySafety"):
        flags.append("-strict-memory-safety")
    if module.get("defaultIsolation"):
        flags += ["-default-isolation", module["defaultIsolation"]]
    flags += module.get("swiftUnsafeFlags", [])
    flags += ["-swift-version", module.get("swiftVersion", "5")]
    return flags


def macro_flags(module):
    flags = []
    for macro in module.get("macros", []):
        exe = os.path.join(work, "macros", macro)
        flags += ["-load-plugin-executable", "%s#%s" % (exe, macro)]
    return flags


def generated_sources(module):
    outdir = os.path.join(work, "generated", module["name"])
    return sorted(os.path.join(outdir, f) for f in os.listdir(outdir)) if os.path.isdir(outdir) else []


def resource_accessor(module, bundle_path, platform):
    path = os.path.join(work, "accessors", platform, module["name"] + "-resource_bundle_accessor.swift")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if platform == "host":
        # Generator tools find their resources beside themselves.
        body = "import Foundation\nextension Foundation.Bundle {\n    static var module: Bundle { Bundle.main }\n}\n"
    else:
        body = ("import Foundation\nextension Foundation.Bundle {\n"
                "    static let module: Bundle = {\n"
                "        guard let bundle = Bundle(path: \"%s\") else {\n"
                "            fatalError(\"could not load resource bundle from %s\")\n"
                "        }\n"
                "        return bundle\n"
                "    }()\n}\n") % (bundle_path, bundle_path)
    open(path, "w").write(body)
    return path


def copy_resources(module, dest):
    base = module_dir(module)
    os.makedirs(dest, exist_ok=True)
    for r in module.get("resources", []):
        path = os.path.join(base, r["path"])
        if os.path.isdir(path):
            target = os.path.join(dest, os.path.basename(path)) if r.get("rule") == "copy" else dest
            shutil.copytree(path, target, dirs_exist_ok=True)
        elif os.path.isfile(path):
            shutil.copy2(path, dest)


def build_swift_target(module):
    name = module["name"]
    deps = closure(name, "target")[:-1]
    fw = os.path.join(out, FRAMEWORKS, name + ".framework")
    versions = os.path.join(fw, "Versions/A")
    modules_dir = os.path.join(versions, "Modules", name + ".swiftmodule")
    os.makedirs(modules_dir, exist_ok=True)
    install_name = "/%s/%s.framework/Versions/A/%s" % (FRAMEWORKS, name, name)
    sources = module_sources(module, (".swift",)) + generated_sources(module)
    if module.get("resources"):
        bundle_rel = "Versions/A/Resources/%s_%s.bundle" % (package, name)
        copy_resources(module, os.path.join(fw, bundle_rel))
        sources.append(resource_accessor(module, "/%s/%s.framework/%s" % (FRAMEWORKS, name, bundle_rel), "target"))
    search = sorted({target_paths(d)["framework"] for d in deps if known[d]["kind"] == "swift"} | {os.path.join(out, FRAMEWORKS)})
    link = []
    for d in deps:
        if known[d]["kind"] == "swift":
            link += ["-framework", d]
        elif known[d].get("hasLibrary"):
            link += ["-L", target_paths(d)["lib"], "-l" + d]
        if known[d]["kind"] in ("c", "system"):
            link += pkg_config(known[d], "--libs")
    for library in module.get("linkedLibraries", []):
        link += ["-l" + library]
    for framework in module.get("linkedFrameworks", []):
        link += ["-framework", framework]
    cmd = [args.swiftc, "-target", args.target, "-sdk", args.sdk] + args.swift_flag + [
        "-parse-as-library", "-O", "-whole-module-optimization", "-num-threads", "2",
        "-module-name", name, "-package-name", package.replace("-", "_"),
        "-module-cache-path", os.path.join(work, "module-cache"),
    ] + [x for f in search for x in ("-F", f)] + c_import_flags(deps, target_paths, "-Xcc") \
      + swift_settings(module, "target") + macro_flags(module) + [
        "-emit-module", "-emit-module-path", os.path.join(modules_dir, module_triple + ".swiftmodule"),
        "-emit-library", "-o", os.path.join(versions, name),
        "-Xlinker", "-install_name", "-Xlinker", install_name,
    ] + link + sources
    run(cmd)
    for link_name, target in (("Versions/Current", "A"), (name, "Versions/Current/" + name), ("Modules", "Versions/Current/Modules")):
        path = os.path.join(fw, link_name)
        if not os.path.lexists(path):
            os.symlink(target, path)
    if module.get("resources") and not os.path.lexists(os.path.join(fw, "Resources")):
        os.symlink("Versions/Current/Resources", os.path.join(fw, "Resources"))


def compile_c(module, deps, paths, clang, base_flags, objdir, extra_target):
    base = module_dir(module)
    sources = module_sources(module, C_EXTENSIONS)
    os.makedirs(objdir, exist_ok=True)
    flags = base_flags + ["-O2", "-fPIC", "-DSWIFT_PACKAGE", "-I", public_headers(module), "-I", base]
    for d in module.get("cDefines", []):
        flags.append("-D" + d)
    for h in module.get("headerSearchPaths", []):
        flags += ["-I", os.path.join(base, h)]
    flags += c_import_flags(deps, paths, None)
    flags += [f for f in module.get("cUnsafeFlags", [])]
    objects = []
    for i, source in enumerate(sources):
        obj = os.path.join(objdir, "%d-%s.o" % (i, os.path.basename(source)))
        lang = ["-std=c++17"] if source.endswith(CXX_EXTENSIONS) else []
        run([clang] + extra_target + flags + lang + ["-c", source, "-o", obj])
        objects.append(obj)
    return objects, any(s.endswith(CXX_EXTENSIONS) for s in sources)


def build_c_target(module):
    name = module["name"]
    deps = closure(name, "target")[:-1]
    install_c_headers(module, os.path.join(out, CINCLUDE, name))
    if module["kind"] == "system" or not module.get("hasLibrary"):
        return
    objdir = os.path.join(work, "obj", "target", name)
    objects, cxx = compile_c(module, deps, target_paths, args.clang,
                             ["-target", args.target, "-isysroot", args.sdk] + args.c_flag, objdir, [])
    libdir = os.path.join(out, CLIBS)
    os.makedirs(libdir, exist_ok=True)
    link = []
    for d in deps:
        if known[d].get("hasLibrary"):
            link += ["-L", target_paths(d)["lib"], "-l" + d]
    for library in module.get("linkedLibraries", []):
        link += ["-l" + library]
    # A C module may call functions a Swift module of its package implements
    # (with @c), which SwiftPM links into one product: those are found when
    # the framework that provides them is loaded.
    run([args.swiftc, "-target", args.target, "-sdk", args.sdk] + args.swift_flag + [
        "-Xlinker", "-undefined", "-Xlinker", "dynamic_lookup",
        "-emit-library", "-o", os.path.join(libdir, "lib%s.dylib" % name),
        "-Xlinker", "-install_name", "-Xlinker", "/%s/lib%s.dylib" % (CLIBS, name),
    ] + link + (["-lc++"] if cxx else []) + objects)


def build_host(module):
    """A static library and module for the build machine, for macros and generator tools."""
    name = module["name"]
    deps = closure(name, "host")[:-1]
    root = os.path.join(out, HOST)
    for d in ("modules", "lib", "include"):
        os.makedirs(os.path.join(root, d), exist_ok=True)
    if module["kind"] in ("c", "system"):
        install_c_headers(module, os.path.join(root, "include", name))
        if module["kind"] == "c" and module.get("hasLibrary"):
            objects, _ = compile_c(module, deps, host_paths, host_clang, args.host_c_flag,
                                   os.path.join(work, "obj", "host", name), [])
            run([args.ar, "rcs", os.path.join(root, "lib", "lib%s.a" % name)] + objects)
        return
    sources = module_sources(module, (".swift",))
    if module.get("resources"):
        sources.append(resource_accessor(module, None, "host"))
    search = sorted({host_paths(d)["modules"] for d in deps if known[d]["kind"] == "swift"})
    run([args.swiftc] + args.host_swift_flag + [
        "-parse-as-library", "-O", "-whole-module-optimization", "-num-threads", "2",
        "-module-name", name, "-package-name", package.replace("-", "_"),
        "-module-cache-path", os.path.join(work, "host-module-cache"),
    ] + [x for f in search for x in ("-I", f)] + c_import_flags(deps, host_paths, "-Xcc") + swift_settings(module, "host") + [
        "-emit-module", "-emit-module-path", os.path.join(root, "modules", name + ".swiftmodule"),
        "-emit-library", "-static", "-o", os.path.join(root, "lib", "lib%s.a" % name),
    ] + sources)


def host_link_flags(deps):
    flags = []
    for d in reversed(deps):
        p = host_paths(d)
        if known[d]["kind"] == "swift":
            flags += ["-I", p["modules"], "-L", p["lib"], "-l" + d]
        elif known[d]["kind"] == "c" and known[d].get("hasLibrary"):
            flags += ["-L", p["lib"], "-l" + d]
    flags += c_import_flags(deps, host_paths, "-Xcc")
    return flags


def build_tool(tool):
    """An executable for the build machine: a macro plugin or a source generator."""
    name = tool["name"]
    deps = [d for dep in tool.get("deps", []) for d in closure(dep, "host")]
    deps = list(dict.fromkeys(deps))
    destdir = os.path.join(work, "macros" if tool["kind"] == "macro" else "tools")
    os.makedirs(destdir, exist_ok=True)
    sources = module_sources(tool, (".swift",))
    if tool.get("resources"):
        copy_resources(tool, destdir)
        sources.append(resource_accessor(tool, None, "host"))
    for d in deps:
        if known[d].get("resources"):
            copy_resources(known[d], destdir)
    run([args.swiftc] + args.host_swift_flag + [
        "-O", "-module-name", name, "-module-cache-path", os.path.join(work, "host-module-cache"),
    ] + (["-parse-as-library"] if tool["kind"] == "macro" or tool.get("parseAsLibrary") else []) + swift_settings(tool, "host")
      + host_link_flags(deps) + ["-o", os.path.join(destdir, name)] + sources)


def generate(step):
    outdir = os.path.join(work, "generated", step["module"])
    os.makedirs(outdir, exist_ok=True)
    tooldir = os.path.join(work, "tools")
    argv = [os.path.join(tooldir, step["tool"])] + [
        os.path.join(outdir, a[len("$OUT/"):]) if a.startswith("$OUT/") else a for a in step["arguments"]]
    run(argv, cwd=tooldir)


# Build-machine tools first (they generate sources and expand macros), then the modules.
pool = concurrent.futures.ThreadPoolExecutor(max_workers=max(1, args.jobs))
futures = {}
lock = threading.Lock()


def schedule(key, deps, fn):
    with lock:
        if key in futures:
            return futures[key]
    dep_futures = [d for d in deps if d is not None]

    def task():
        for f in dep_futures:
            f.result()
        log("%s: %s" % (package, key))
        fn()

    with lock:
        if key not in futures:
            futures[key] = pool.submit(task)
        return futures[key]


def host_unit(name):
    if name not in modules:
        return None
    m = modules[name]
    deps = [host_unit(d) for d in m.get("deps", []) if "host" in known[d].get("platforms", [])]
    return schedule("host:" + name, deps, lambda: build_host(m))


tool_units = {}
for tool in spec.get("tools", []):
    deps = [host_unit(d) for dep in tool.get("deps", []) for d in closure(dep, "host")]
    tool_units[tool["name"]] = schedule("tool:" + tool["name"], deps, lambda t=tool: build_tool(t))

gen_units = {}
for step in spec.get("generate", []):
    u = schedule("generate:%s:%s" % (step["module"], " ".join(step["arguments"])), [tool_units[step["tool"]]], lambda s=step: generate(s))
    gen_units.setdefault(step["module"], []).append(u)


def target_unit(name):
    if name not in modules:
        return None
    m = modules[name]
    if "target" not in m.get("platforms", ["target"]):
        return None
    deps = [target_unit(d) for d in m.get("deps", [])]
    deps += [tool_units[t] for t in m.get("macros", [])] + gen_units.get(name, [])
    fn = build_swift_target if m["kind"] == "swift" else build_c_target
    return schedule("target:" + name, deps, lambda: fn(m))


for name, m in modules.items():
    if "host" in m.get("platforms", []):
        host_unit(name)
    target_unit(name)

failed = False
for key, f in list(futures.items()):
    try:
        f.result()
    except SystemExit as e:
        failed = True
        print(e, file=sys.stderr)
pool.shutdown()
if failed:
    sys.exit(1)

# What other recipes need to find this one's modules.
meta = {"package": package, "modules": [], "dependencies": dependency_outputs}
for m in spec["modules"]:
    entry = {k: m[k] for k in ("name", "kind", "deps", "platforms", "hasLibrary", "pkgConfig", "resources") if k in m}
    meta["modules"].append(entry)
os.makedirs(os.path.join(out, "share/swift-packages"), exist_ok=True)
json.dump(meta, open(os.path.join(out, "share/swift-packages", package + ".json"), "w"), indent=1, sort_keys=True)
