#!/usr/bin/env python3
"""Write a Nix recipe for each Swift package an app's Package.resolved pins.

  scripts/gen-swift-package-recipes.py \
      --manifest app.json         # `swift package dump-package` of the app
      --resolved Package.resolved # the app's lock file
      --sources DIR               # DIR/<identity>: each package at its pinned revision
      --hashes FILE               # lines of: identity owner/repo revision sha256-...
      --out external/tunki/package/swift-packages

Each package's manifest is read with `swift package dump-package`. Traits are
enabled as SwiftPM enables them, from the app's requests down. Every library
product a package declares is built for Darwin, less the modules listed in
EXCLUDED below; macro targets, and the executables a build plugin runs, are
built for the build machine with the modules they need.
"""

import argparse
import json
import os
import re
import subprocess

# Packages the image does not build from these recipes.
SKIPPED_PACKAGES = {
    "sdl",         # SDL3 is not part of the image
    "frameworks",  # TunkiOS/frameworks has recipes of its own
    "swift-sqlcipher",  # SQLite's own copy for other systems: Darwin's SQLite uses libsqlite3
}

# Modules that do not build for Darwin, with why. A module that depends on one
# is left out too.
EXCLUDED = {
    # Wayland support: its sources compile only for Linux.
    "cacao": {"CacaoWayland"},
}

# pkg-config names of system library targets, and the package of the
# PureDarwin set that provides each.
PKG_CONFIG_PACKAGES = {
    "cairo": "cairoNox",
    "fontconfig": "fontconfig",
    "freetype2": "freetype2",
    "harfbuzz": "harfbuzzNox",
    "dbus-1": "dbusNox",
    "libpng": "libpng",
    "zlib": "zlib",
    "sqlite3": "sqlite",
    "libavcodec": "ffmpeg",
    "libavfilter": "ffmpeg",
    "libavformat": "ffmpeg",
    "libswresample": "ffmpeg",
    "libswscale": "ffmpeg",
}

# Build plugins, as the commands they run. $OUT/ is the module's generated
# sources directory.
PLUGINS = {
    ("bluetooth", "GenerateBluetoothDefinitions"): {
        "tool": "GenerateBluetooth",
        "commands": [["companyIdentifier", "$OUT/CompanyIdentifiers.swift"],
                     ["companyIdentifierMetadata", "$OUT/CompanyIdentifierNames.swift"],
                     ["unitIdentifier", "$OUT/UnitIdentifiers.swift"]]
                    + [["uuid", t, "$OUT/%sUUID.swift" % t] for t in ("Service", "Characteristic", "Descriptor", "Member", "Declaration")]
                    + [["uuidMetadata", "$OUT/BluetoothUUIDMetadataNames.swift"]],
    },
}

# Packages only macros use: their modules are built for the build machine alone.
HOST_ONLY_PACKAGES = {"swift-syntax"}

# Library modules only the build machine's tools use, with why: they are not
# built for Darwin unless a module built for Darwin depends on them.
HOST_ONLY_MODULES = {
    # The JSON tables GenerateBluetooth reads; Bluetooth's modules have the
    # generated definitions, and use it only with the Metadata trait.
    "bluetooth": {"BluetoothMetadata"},
}

DARWIN = "macos"

ap = argparse.ArgumentParser()
ap.add_argument("--manifest", required=True)
ap.add_argument("--resolved", required=True)
ap.add_argument("--sources", required=True)
ap.add_argument("--hashes", required=True)
ap.add_argument("--out", required=True)
ap.add_argument("--dump-cache", default=None, help="directory of <identity>.json manifests already dumped")
ap.add_argument("--spec-dir", default=None, help="also write each spec as <identity>.json, with its dependencies, for build.py outside Nix")
opts = ap.parse_args()

root = json.load(open(opts.manifest))
pins = {p["identity"]: p for p in json.load(open(opts.resolved))["pins"]}
hashes = {}
for line in open(opts.hashes):
    identity, repo, rev, digest = line.split()
    hashes[identity] = (repo, rev, digest)


def dump(identity):
    if opts.dump_cache:
        path = os.path.join(opts.dump_cache, identity + ".json")
        if os.path.exists(path):
            return json.load(open(path))
    out = subprocess.run(["swift", "package", "dump-package"], cwd=os.path.join(opts.sources, identity),
                         stdout=subprocess.PIPE, check=True, text=True).stdout
    return json.loads(out)


packages = {i: dump(i) for i in pins if i not in SKIPPED_PACKAGES}


def dep_identity(dep):
    entry = (dep.get("sourceControl") or dep.get("fileSystem") or dep.get("registry"))[0]
    return entry["identity"]


# Traits, enabled from the app's requests down, as SwiftPM does.
enabled = {i: set() for i in packages}


def expand(identity, names):
    traits = {t["name"]: t for t in packages[identity].get("traits", [])}
    result, todo = set(), list(names)
    while todo:
        name = todo.pop()
        if name in result:
            continue
        result.add(name)
        if name in traits:
            todo += traits[name].get("enabledTraits", [])
    return result


def requested(dep, parent_traits):
    traits = dep.get("traits")
    if traits is None:
        return {"default"}
    names = set()
    for t in traits:
        cond = (t.get("condition") or {}).get("traits")
        if not cond or set(cond) & parent_traits:
            names.add(t["name"])
    return names


def propagate(manifest, parent_traits):
    changed = False
    for dep in manifest.get("dependencies", []):
        identity = dep_identity(dep)
        if identity not in packages:
            continue
        new = expand(identity, requested(dep, parent_traits)) - enabled[identity]
        if new:
            enabled[identity] |= new
            changed = True
    return changed


propagate(root, set())
while any(propagate(packages[i], enabled[i]) for i in list(packages)):
    pass

# Products and targets, by name across packages.
product_targets = {}
for identity, m in packages.items():
    for p in m["products"]:
        if "library" in p["type"]:
            product_targets[(identity, p["name"])] = p["targets"]


def deps_of(identity, target, mark_skipped=False):
    """The modules a target depends on for Darwin, as (identity, target name);
    with mark_skipped, None stands for a module of a skipped package."""
    m = packages[identity]
    local = {t["name"] for t in m["targets"]}
    result = []
    for dep in target.get("dependencies", []):
        kind, value = next(iter(dep.items()))
        condition = value[-1] or {}
        platforms = condition.get("platformNames") or []
        if platforms and DARWIN not in platforms:
            continue
        if condition.get("traits") and not set(condition["traits"]) & enabled[identity]:
            continue
        name = value[0]
        if kind == "target" or (kind == "byName" and name in local):
            result.append((identity, name))
            continue
        # A product names its package as the manifest spells it, which need not be the identity's case.
        pkg = value[1].lower() if kind == "product" else None
        candidates = [(i, n) for (i, n) in product_targets if n == name and (pkg is None or i == pkg)]
        if not candidates and kind == "product":
            if mark_skipped and pkg in SKIPPED_PACKAGES:
                result.append(None)  # a module that needs a skipped package is not built
            continue  # a package the lock file does not pin, such as a test-only dependency
        for i, n in candidates[:1]:
            result += [(i, t) for t in product_targets[(i, n)]]
    return result


targets = {(i, t["name"]): t for i, m in packages.items() for t in m["targets"]}


def module_kind(identity, target):
    if target["type"] == "system":
        return "system"
    if target["type"] in ("macro",):
        return "macro"
    if target["type"] in ("executable", "test", "plugin"):
        return target["type"]
    base = os.path.join(opts.sources, identity, target.get("path") or os.path.join("Sources", target["name"]))
    for d, _, files in os.walk(base):
        if any(f.endswith(".swift") for f in files):
            return "swift"
    return "c"


def has_c_sources(identity, target):
    base = os.path.join(opts.sources, identity, target.get("path") or os.path.join("Sources", target["name"]))
    for d, _, files in os.walk(base):
        if any(f.endswith((".c", ".m", ".cc", ".cpp", ".cxx", ".mm", ".s", ".S")) for f in files):
            return True
    return False


# Which modules are built for which machine.
platforms = {}


def imports_test_framework(identity, target):
    base = os.path.join(opts.sources, identity, target.get("path") or os.path.join("Sources", target["name"]))
    for d, _, files in os.walk(base):
        for f in files:
            if f.endswith(".swift"):
                text = open(os.path.join(d, f), errors="replace").read()
                if re.search(r"^\s*(@\S+\s+)*(public |private |internal |package )?import (XCTest|Testing)\b", text, re.M):
                    return True
    return False


def need(key, platform):
    identity, name = key
    if name in EXCLUDED.get(identity, {}):
        return False
    if platform == "target" and identity in HOST_ONLY_PACKAGES:
        return False
    t = targets[key]
    kind = module_kind(identity, t)
    if kind in ("test", "plugin") or (kind in ("swift", "c") and imports_test_framework(identity, t)):
        return False
    have = platforms.setdefault(key, set())
    if platform in have:
        return True
    have.add(platform)
    for dep in deps_of(identity, t, mark_skipped=True):
        if dep is None:
            have.discard(platform)
            return False
        dk = module_kind(dep[0], targets[dep])
        if dk == "macro":
            need(dep, "host")
        elif not need(dep, platform):
            have.discard(platform)
            return False
    for usage in t.get("pluginUsages") or []:
        plugin_name = usage["plugin"][0]
        plugin = targets.get((identity, plugin_name))
        if plugin:
            for tool in deps_of(identity, plugin):
                need(tool, "host")
    return True


for identity, m in packages.items():
    for p in m["products"]:
        if "library" in p["type"]:
            for t in p["targets"]:
                if t not in HOST_ONLY_MODULES.get(identity, ()):
                    need((identity, t), "target")


def setting_values(target, tool, kind, identity):
    values = []
    for s in target.get("settings", []):
        if s["tool"] != tool or kind not in s["kind"]:
            continue
        condition = s.get("condition") or {}
        plats = condition.get("platformNames") or []
        if plats and DARWIN not in plats:
            continue
        if condition.get("traits") and not set(condition["traits"]) & enabled[identity]:
            continue
        if condition.get("config") == "debug":
            continue
        values.append(s["kind"][kind])
    return values


def swift_version(identity, target):
    for v in setting_values(target, "swift", "swiftLanguageMode", identity):
        return str(v["_0"]).split(".")[0]
    tools = packages[identity]["toolsVersion"]["_version"]
    return "6" if int(tools.split(".")[0]) >= 6 else "5"


def module_spec(identity, name):
    t = targets[(identity, name)]
    kind = module_kind(identity, t)
    spec = {"name": name, "kind": "swift" if kind in ("macro", "executable") else kind,
            "platforms": sorted(platforms[(identity, name)])}
    if t.get("path"):
        spec["path"] = t["path"]
    if t.get("sources"):
        spec["sources"] = t["sources"]
    if t.get("exclude"):
        spec["exclude"] = t["exclude"]
    if t.get("publicHeadersPath"):
        spec["publicHeadersPath"] = t["publicHeadersPath"]
    if t.get("resources"):
        spec["resources"] = [{"path": r["path"], "rule": next(iter(r["rule"]))} for r in t["resources"]]
    if t.get("pkgConfig"):
        spec["pkgConfig"] = t["pkgConfig"]
    deps, macros = [], []
    for d in deps_of(identity, t):
        if module_kind(d[0], targets[d]) == "macro":
            macros.append(d[1])
        elif d in platforms:
            deps.append(d[1])
    if deps:
        spec["deps"] = list(dict.fromkeys(deps))
    if macros:
        spec["macros"] = macros
    if kind == "c":
        spec["hasLibrary"] = has_c_sources(identity, t)
        spec["cDefines"] = [v["_0"] for v in setting_values(t, "c", "define", identity)] + sorted(enabled[identity] - {"default"})
        hs = [v["_0"] for v in setting_values(t, "c", "headerSearchPath", identity)]
        if hs:
            spec["headerSearchPaths"] = hs
        flags = [f for v in setting_values(t, "c", "unsafeFlags", identity) for f in v["_0"]]
        if flags:
            spec["cUnsafeFlags"] = flags
    elif kind != "system":
        # A Swift target's C settings reach the headers it imports.
        cdefs = [v["_0"] for v in setting_values(t, "c", "define", identity)]
        if cdefs:
            spec["cDefines"] = cdefs
        spec["swiftVersion"] = swift_version(identity, t)
        defines = [v["_0"] for v in setting_values(t, "swift", "define", identity)] + sorted(enabled[identity] - {"default"})
        if defines:
            spec["swiftDefines"] = defines
        for key, setting in (("experimentalFeatures", "enableExperimentalFeature"), ("upcomingFeatures", "enableUpcomingFeature")):
            values = [v["_0"] for v in setting_values(t, "swift", setting, identity)]
            if values:
                spec[key] = values
        if setting_values(t, "swift", "strictMemorySafety", identity):
            spec["strictMemorySafety"] = True
        for v in setting_values(t, "swift", "defaultIsolation", identity):
            spec["defaultIsolation"] = v["_0"]
        flags = [f for v in setting_values(t, "swift", "unsafeFlags", identity) for f in v["_0"]]
        if flags:
            spec["swiftUnsafeFlags"] = flags
    libs = [v["_0"] for v in setting_values(t, "linker", "linkedLibrary", identity)]
    if libs:
        spec["linkedLibraries"] = libs
    fws = [v["_0"] for v in setting_values(t, "linker", "linkedFramework", identity)]
    if fws:
        spec["linkedFrameworks"] = fws
    return spec, kind


def nix_value(v, indent=0):
    pad = "  " * indent
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, str):
        return json.dumps(v).replace("${", "\\${")
    if isinstance(v, list):
        if not v:
            return "[ ]"
        if all(isinstance(x, str) for x in v) and sum(len(x) + 3 for x in v) < 80:
            return "[ " + " ".join(nix_value(x) for x in v) + " ]"
        return "[\n" + "".join(pad + "  " + nix_value(x, indent + 1) + "\n" for x in v) + pad + "]"
    if isinstance(v, dict):
        if not v:
            return "{ }"
        lines = []
        for k, x in v.items():
            key = k if re.match(r"^[A-Za-z_][A-Za-z0-9_'-]*$", k) else json.dumps(k)
            lines.append(pad + "  " + key + " = " + nix_value(x, indent + 1) + ";\n")
        return "{\n" + "".join(lines) + pad + "}"
    raise TypeError(v)


os.makedirs(opts.out, exist_ok=True)
written = []
for identity in sorted(packages):
    m = packages[identity]
    keys = [k for k in platforms if k[0] == identity and platforms[k]]
    order = [t["name"] for t in m["targets"] if (identity, t["name"]) in platforms and platforms[(identity, t["name"])]]
    modules, tools = [], []
    for name in order:
        spec, kind = module_spec(identity, name)
        if kind in ("macro", "executable"):
            tool = dict(spec, kind="macro" if kind == "macro" else "tool")
            tool.pop("platforms", None)
            tools.append(tool)
        else:
            modules.append(spec)
    generate = []
    for name in order:
        for usage in targets[(identity, name)].get("pluginUsages") or []:
            plugin = PLUGINS.get((identity, usage["plugin"][0]))
            if plugin is None:
                raise SystemExit("%s: no commands are known for plugin %s" % (identity, usage["plugin"][0]))
            for command in plugin["commands"]:
                generate.append({"module": name, "tool": plugin["tool"], "arguments": command})
    if not modules and not tools:
        continue
    external = set()
    for (i, n), plats in platforms.items():
        if i != identity or not plats:
            continue
        for d in deps_of(i, targets[(i, n)]):
            if d[0] != identity and d in platforms:
                external.add(d[0])
    clibs = sorted({PKG_CONFIG_PACKAGES[p] for mod in modules for p in (mod.get("pkgConfig") or "").split() if p in PKG_CONFIG_PACKAGES})
    repo, rev, digest = hashes[identity]
    owner, name = repo.split("/")
    state = pins[identity]["state"]
    version = state.get("version") or ("unstable-" + rev[:10])
    spec = {"package": identity, "modules": modules}
    if tools:
        spec["tools"] = tools
    if generate:
        spec["generate"] = generate
    inputs = ["mkSwiftPackage", "fetchFromGitHub"] + sorted(external) + (["c"] if clibs else [])
    body = (
        "# %s from %s at %s, as PureDarwin frameworks and libraries.\n"
        "# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.\n"
        "{ %s }:\n\n"
        "mkSwiftPackage {\n"
        "  pname = %s;\n"
        "  version = %s;\n"
        "  src = fetchFromGitHub {\n"
        "    owner = %s;\n"
        "    repo = %s;\n"
        "    rev = %s;\n"
        "    hash = %s;\n"
        "  };\n"
        "  swiftDependencies = [ %s ];\n"
        "  cLibraries = [ %s ];\n"
        "  spec = %s;\n"
        "}\n"
    ) % (identity, repo, version, ", ".join(inputs), json.dumps(identity), json.dumps(version),
         json.dumps(owner), json.dumps(name), json.dumps(rev), json.dumps(digest),
         " ".join(sorted(external)), " ".join("c." + x for x in clibs), nix_value(spec, 1))
    open(os.path.join(opts.out, identity + ".nix"), "w").write(body)
    if opts.spec_dir:
        os.makedirs(opts.spec_dir, exist_ok=True)
        json.dump(dict(spec, dependencies=sorted(external), cLibraries=clibs), open(os.path.join(opts.spec_dir, identity + ".json"), "w"), indent=1)
    written.append(identity)

listing = "".join("    %s = self.callPackage ./%s.nix { };\n" % (json.dumps(i) if "-" in i and False else i, i) for i in written)
open(os.path.join(opts.out, "packages.nix"), "w").write(
    "# The Swift packages built from recipes in this directory, by identity.\n"
    "# Written by scripts/gen-swift-package-recipes.py: regenerate it rather than editing it.\n"
    "self: {\n" + listing + "}\n")
print("\n".join("%s: %s" % (i, ",".join(sorted(enabled[i]))) for i in written))
