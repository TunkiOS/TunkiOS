# mk-swift-cmake-package.nix - builds one Swift package for PureDarwin with
# the package's own CMake build, the way Buildroot's swift-cmake-package does.
#
# Each package builds against the PureDarwin SDK and Swift runtime, and
# against its Swift dependencies' dev outputs. Those are laid out as the
# compiler's resource directory, so a dependency's modules and libraries are
# found without further flags:
#
#   dev: usr/lib/swift/macosx/lib<Name>.dylib (links to out)
#        usr/lib/swift/macosx/<arch>/<Name>.swiftmodule
#        usr/lib/swift/<CModule>/module.modulemap and headers
#        usr/lib/cmake/<Package>/<Package>Config.cmake (for find_package)
#   out: usr/lib/swift/lib<Name>.dylib, as installed in the image, and
#        usr/bin for executables
#
# Libraries take /usr/lib/swift/lib<Name>.dylib as their install name.
{ stdenv
, lib
, fetchFromGitHub
, cmake
, ninja
, pkg-config
, ldid
, swiftToolchain
, swiftHostXML
, swiftHostClang
, swiftHostLibc
, nativeLd
, swiftRuntime
, swiftSupplemental
, swiftFoundation
, swiftFoundationOverlay
  # the system's System module (/usr/lib/swift/libswiftSystem.dylib) and
  # CryptoKit.framework, which the packages build over where macOS has them:
  # Crypto re-exports CryptoKit, and swift-subprocess imports System
, swiftSystem
, cryptokit
  # AppKit, CoreGraphics, QuartzCore and the frameworks they import, as
  # Swift modules over the system's frameworks, for the packages that
  # import them (systemFrameworks)
, swiftFrameworks
, swiftSysroot
, targetTriple ? "x86_64-apple-darwin20.4"
  # PureDarwin C libraries, all of them on PKG_CONFIG_PATH, so one's .pc
  # file finds those it requires
, cLibraries
  # install_name_tool, which CMake's Darwin platform requires to configure
, nativeMesonToolsDir
  # from the package's recipe
, pname
, version
, src
, patches ? [ ]
  # recipes of the Swift packages it imports
, swiftDependencies ? [ ]
  # directories under a C library's include directory that the package's
  # modules include from without pkg-config, such as cairo
, cIncludeDirs ? [ ]
, cmakeFlags ? [ ]
, swiftFlags ? [ ]
  # commands run before CMake configures, with the build machine's Swift
  # compiler in $hostSwiftc and its flags in $hostSwiftFlags; they can add
  # to $extra_cmake_flags
, preConfigure ? ""
  # Apple's packages install no Swift modules: take them, the libraries and
  # the C modules in cModuleDirs ("Name:path") from the build directory.
, installFromBuildDir ? false
, cModuleDirs ? [ ]
  # a <Package>Config.cmake with these imported targets ("Target=Library")
, cmakePackage ? null
, cmakeTargets ? [ ]
  # whether the package imports AppKit, CoreGraphics or QuartzCore, which it
  # then builds over in place of its own stand-ins, as on macOS
, systemFrameworks ? false
}:

let
  arch = if lib.hasPrefix "arm64" targetTriple then "arm64" else "x86_64";
  target = "${arch}-apple-macosx26.5";
  swiftSrc = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift";
    rev = "swift-6.4.4-RELEASE";
    hash = "sha256-lfgmY0h9E0gZnEprciLF2O+Nr6HUPFrWUpLiBbQtrMw=";
  };
  # Dependencies of dependencies are imported too, through their modules.
  allSwiftDependencies = lib.unique (lib.concatMap
    (d: [ d ] ++ d.passthru.allSwiftDependencies) swiftDependencies);
  cOutputs = lib.unique (lib.concatMap
    (p: [ p ] ++ lib.optional (p ? dev) p.dev) cLibraries);
in
stdenv.mkDerivation {
  pname = "puredarwin-${pname}";
  inherit version src patches;
  outputs = [ "out" "dev" ];

  nativeBuildInputs = [ cmake ninja pkg-config swiftToolchain swiftHostClang ldid ];
  dontConfigure = true;
  dontFixup = true;

  buildPhase = ''
    runHook preBuild
    # The Linux toolchain uses libxml2.so.2, older than the pinned Nixpkgs default.
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ swiftHostXML ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export HOME=$TMPDIR
    work=$TMPDIR/swift-build
    jobs=''${NIX_BUILD_CORES:-2}
    if [ "$jobs" -lt 1 ]; then jobs=2; fi
    mkdir -p $work/stage $work/deps $work/cache $work/module-cache
    export XDG_CACHE_HOME=$work/cache
    export CLANG_MODULE_CACHE_PATH=$work/module-cache

    # Tools a package runs while it builds are built for the build machine:
    # they link against its libc through the wrapped native clang, and see
    # its headers through a host-only sysroot.
    cat > $work/host-clang <<'EOF'
    #!${stdenv.shell}
    for argument in "$@"; do
      case "$argument" in
        *-apple-*) exec ${swiftToolchain}/bin/clang "$@" ;;
      esac
    done
    exec ${swiftHostClang}/bin/clang "$@" -fuse-ld=bfd
    EOF
    chmod +x $work/host-clang
    export SWIFT_DRIVER_CLANG_EXEC=$work/host-clang
    mkdir -p $work/host-sysroot/usr
    ln -s ${swiftHostLibc.dev}/include $work/host-sysroot/usr/include
    hostSwiftc=${swiftToolchain}/bin/swiftc
    hostSwiftFlags="-Xcc;--sysroot=$work/host-sysroot"

    # CMake's Darwin static-library rule invokes libtool with a file list.
    cat > $work/libtool <<'ARCHIVE'
    #!${stdenv.shell}
    set -euo pipefail
    output=
    objects=()
    while (( $# )); do
      case "$1" in
        -static|-no_warning_for_no_symbols|-D) shift ;;
        -o) output=$2; shift 2 ;;
        -filelist)
          while IFS= read -r object; do objects+=("$object"); done < "$2"
          shift 2 ;;
        -*) echo "unsupported archive option: $1" >&2; exit 1 ;;
        *) objects+=("$1"); shift ;;
      esac
    done
    test -n "$output"
    rm -f "$output"
    exec ${swiftToolchain}/bin/llvm-ar --format=darwin rcs "$output" "''${objects[@]}"
    ARCHIVE
    chmod +x $work/libtool
    export PATH="$work:$PATH"

    # The SDK, and the runtime and Foundation as the resource directory.
    ln -s ${swiftSysroot} $work/MacOSX14.5.sdk
    for package in ${swiftRuntime.dev} ${swiftRuntime} ${swiftSupplemental.dev} ${swiftSupplemental} ${swiftFoundation.dev} ${swiftFoundation} ${swiftFoundationOverlay.dev} ${swiftFoundationOverlay} ${swiftSystem.dev} ${swiftSystem}${lib.optionalString systemFrameworks " ${swiftFrameworks.dev} ${swiftFrameworks}"}; do
      cp -rT --no-preserve=mode $package/usr/lib/swift $work/stage
    done
    # The runtime's placeholder modules for frameworks have nothing of them,
    # so a package asking canImport of one would take a path it cannot build.
    # Their libraries stay, for the apps that link them.
    for module in ${lib.concatStringsSep " " (swiftRuntime.frameworkPlaceholders or [ ])}; do
      ${lib.optionalString systemFrameworks ''if [ -e ${swiftFrameworks.dev}/usr/lib/swift/$module.swiftmodule ]; then continue; fi''}
      rm -rf $work/stage/$module.swiftmodule
    done
    resource=$work/resource
    mkdir -p $resource
    ln -s $work/stage $resource/macosx
    ln -s $work/stage/shims $resource/shims
    ln -s ${swiftToolchain}/lib/swift/clang $resource/clang
    ln -s ${swiftSrc}/apinotes $resource/apinotes
    printf '%s\n' 'extern module SwiftShims "shims/module.modulemap"' 'extern module _SwiftConcurrencyShims "shims/module.modulemap"' 'extern module SwiftOverlayShims "shims/module.modulemap"' > $resource/module.modulemap

    # The Swift dependencies, in one tree laid out as theirs are.
    for package in ${lib.concatMapStringsSep " " (d: "${d.dev}") allSwiftDependencies}; do
      cp -rT --no-preserve=mode $package/usr/lib/swift $work/deps
    done
    mkdir -p $work/deps/macosx/${arch}

    # The C libraries' .pc files, in one directory. Some give the guest's
    # paths (ffmpeg's includedir=/usr/include), which are made the package's.
    mkdir -p $work/pkgconfig
    for package in ${lib.concatStringsSep " " cOutputs}; do
      for directory in $package/usr/lib/pkgconfig $package/lib/pkgconfig $package/usr/share/pkgconfig $package/share/pkgconfig; do
        for pc in $directory/*.pc; do
          if [ ! -f $pc ] || [ -e $work/pkgconfig/''${pc##*/} ]; then continue; fi
          sed -E "s#^(prefix|exec_prefix|libdir|sharedlibdir|includedir)=/usr#\1=$package/usr#" $pc > $work/pkgconfig/''${pc##*/}
        done
      done
    done
    export PKG_CONFIG_PATH=$work/pkgconfig
    c_includes=
    for name in ${lib.concatStringsSep " " cIncludeDirs}; do
      found=
      for package in ${lib.concatStringsSep " " cOutputs}; do
        for directory in $package/usr/include/$name $package/include/$name; do
          if [ -d $directory ] && [ -z "$found" ]; then found=$directory; fi
        done
      done
      if [ -z "$found" ]; then echo "no C library has include/$name" >&2; exit 1; fi
      c_includes="$c_includes -Xcc -I$found"
    done

    # the C libraries' directories, where the linker finds the libraries their modules auto-link
    c_libdirs=
    for package in ${lib.concatStringsSep " " cOutputs}; do
      for directory in $package/usr/lib $package/lib; do
        if ls $directory/*.dylib >/dev/null 2>&1; then c_libdirs="$c_libdirs -L$directory"; fi
      done
    done

    swift_flags="-resource-dir $resource -ld-path=${nativeLd}/bin/ld"
    swift_flags="$swift_flags -I $work/stage -I $work/stage/_FoundationCShims -L $work/stage"
    swift_flags="$swift_flags -F ${swiftFoundationOverlay}/System/Library/Frameworks -F ${cryptokit}/System/Library/Frameworks"
    swift_flags="$swift_flags -I $work/deps/macosx/${arch} -I $work/deps -L $work/deps/macosx"
    ${lib.optionalString systemFrameworks ''
      # the frameworks' clang modules, and the OpenGL headers OpenGL's module includes
      swift_flags="$swift_flags -F ${swiftFrameworks.dev}/System/Library/Frameworks -Xcc -I${swiftFrameworks.dev}/usr/include"
    ''}
    swift_flags="$swift_flags -Xcc -U__OPTIMIZE__ -Xlinker -rpath -Xlinker /usr/lib/swift"
    swift_flags="$swift_flags$c_includes$c_libdirs ${lib.escapeShellArgs swiftFlags}"

    extra_cmake_flags=
    ${preConfigure}

    cmake -S . -B $work/build -G Ninja \
      -DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_SYSTEM_PROCESSOR=${arch} \
      -DCMAKE_OSX_SYSROOT=$work/MacOSX14.5.sdk -DCMAKE_OSX_DEPLOYMENT_TARGET=26.5 \
      -DCMAKE_C_COMPILER=${swiftToolchain}/bin/clang -DCMAKE_CXX_COMPILER=${swiftToolchain}/bin/clang++ \
      -DCMAKE_ASM_COMPILER=${swiftToolchain}/bin/clang -DCMAKE_Swift_COMPILER=${swiftToolchain}/bin/swiftc \
      -DCMAKE_C_COMPILER_TARGET=${target} -DCMAKE_CXX_COMPILER_TARGET=${target} \
      -DCMAKE_ASM_COMPILER_TARGET=${target} -DCMAKE_Swift_COMPILER_TARGET=${target} \
      -DCMAKE_LIBTOOL=$work/libtool -DCMAKE_AR=${swiftToolchain}/bin/llvm-ar \
      -DCMAKE_RANLIB=${swiftToolchain}/bin/llvm-ranlib \
      -DCMAKE_INSTALL_NAME_TOOL=${nativeMesonToolsDir}/bin/install_name_tool \
      -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY \
      -DCMAKE_Swift_FLAGS="$swift_flags" -DCMAKE_Swift_FLAGS_RELEASE= \
      -DCMAKE_C_FLAGS=-Wno-everything -DCMAKE_CXX_FLAGS=-Wno-everything \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr \
      -DCMAKE_INSTALL_NAME_DIR=/usr/lib/swift -DCMAKE_BUILD_WITH_INSTALL_NAME_DIR=ON \
      -DCMAKE_SKIP_BUILD_RPATH=ON \
      -DCMAKE_PREFIX_PATH="${lib.concatMapStringsSep ";" (d: "${d.dev}/usr") allSwiftDependencies}" \
      -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=BOTH \
      -DSWIFT_SYSTEM_NAME=macosx -DSWIFT_SYSTEM_ARCH=${arch} \
      -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF \
      ${lib.escapeShellArgs cmakeFlags} $extra_cmake_flags
    cmake --build $work/build --parallel $jobs
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    swift=$dev/usr/lib/swift/macosx
  '' + (if installFromBuildDir then ''
    mkdir -p $swift/${arch}
    find $work/build -path '*/CMakeFiles' -prune -o -type f \( -name '*.dylib' -o -name '*.a' \) -exec cp {} $swift/ \;
    find $work/build -path '*/CMakeFiles' -prune -o -name '*.swiftmodule' -prune -exec cp -r {} $swift/${arch}/ \;
    for module in ${lib.concatStringsSep " " cModuleDirs}; do
      name=''${module%%:*}
      mkdir -p $dev/usr/lib/swift/$name
      cp -rT ''${module#*:} $dev/usr/lib/swift/$name
      rm -f $dev/usr/lib/swift/$name/CMakeLists.txt
    done
  '' else ''
    DESTDIR=$TMPDIR/destdir cmake --install $work/build
    mkdir -p $dev
    cp -rT $TMPDIR/destdir/usr $dev/usr
  '') + lib.optionalString (cmakePackage != null) ''
    mkdir -p $dev/usr/lib/cmake/${cmakePackage}
    for entry in ${lib.concatStringsSep " " cmakeTargets}; do
      name=''${entry%%=*}
      cat >> $dev/usr/lib/cmake/${cmakePackage}/${cmakePackage}Config.cmake <<EOF
    if(NOT TARGET $name)
      add_library($name SHARED IMPORTED)
      set_target_properties($name PROPERTIES
        IMPORTED_LOCATION "$swift/lib''${entry#*=}.dylib")
    endif()
    EOF
    done
  '' + ''
    # The image's copy of each library, which the dev output links to.
    mkdir -p $out/usr/lib/swift
    for library in $swift/*.dylib; do
      [ -e "$library" ] || continue
      mv $library $out/usr/lib/swift/
      ldid -S $out/usr/lib/swift/''${library##*/}
      ln -s $out/usr/lib/swift/''${library##*/} $library
    done
    if [ -d $dev/usr/bin ]; then
      mv $dev/usr/bin $out/usr/bin
      for program in $out/usr/bin/*; do ldid -S $program; done
    fi
    runHook postInstall
  '';

  passthru = { inherit allSwiftDependencies; };

  meta = {
    description = "${pname} for PureDarwin, built with its CMake build";
    platforms = lib.platforms.linux;
  };
}
