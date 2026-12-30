// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:args/command_runner.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';

enum Target { windows, linux, android, macos }

extension TargetExt on Target {
  String get os {
    if (this == Target.macos) {
      return 'darwin';
    }
    return name;
  }

  bool get same {
    if (this == Target.android) {
      return true;
    }
    if (Platform.isWindows && this == Target.windows) {
      return true;
    }
    if (Platform.isLinux && this == Target.linux) {
      return true;
    }
    if (Platform.isMacOS && this == Target.macos) {
      return true;
    }
    return false;
  }

  String get dynamicLibExtensionName {
    final String extensionName;
    switch (this) {
      case Target.android || Target.linux:
        extensionName = '.so';
        break;
      case Target.windows:
        extensionName = '.dll';
        break;
      case Target.macos:
        extensionName = '.dylib';
        break;
    }
    return extensionName;
  }

  String get executableExtensionName {
    final String extensionName;
    switch (this) {
      case Target.windows:
        extensionName = '.exe';
        break;
      default:
        extensionName = '';
        break;
    }
    return extensionName;
  }
}

enum Mode { core, lib }

enum Arch { amd64, arm64, arm }

class BuildItem {
  Target target;
  Arch? arch;
  String? archName;

  BuildItem({required this.target, this.arch, this.archName});

  @override
  String toString() {
    return 'BuildLibItem{target: $target, arch: $arch, archName: $archName}';
  }
}

class Build {
  static bool isDev = false;

  static String get identityName => isDev ? '${appName}Dev' : appName;

  static List<BuildItem> get buildItems => [
    BuildItem(target: Target.macos, arch: Arch.arm64),
    BuildItem(target: Target.macos, arch: Arch.amd64),
    BuildItem(target: Target.linux, arch: Arch.arm64),
    BuildItem(target: Target.linux, arch: Arch.amd64),
    BuildItem(target: Target.windows, arch: Arch.amd64),
    BuildItem(target: Target.windows, arch: Arch.arm64),
    BuildItem(target: Target.android, arch: Arch.arm, archName: 'armeabi-v7a'),
    BuildItem(target: Target.android, arch: Arch.arm64, archName: 'arm64-v8a'),
    BuildItem(target: Target.android, arch: Arch.amd64, archName: 'x86_64'),
  ];

  static String get appName => 'AngelaMihomo';

  static String get coreName => '${identityName}Core';

  static String get helperName => '${identityName}HelperService';

  static String get libName => 'libmeta';

  static String get outDir => join(current, 'libclash');

  static String get _coreDir => join(current, 'core');

  static String get _servicesDir => join(current, 'services', 'helper');

  static String get distPath => join(current, 'dist');

  static String _getCc(BuildItem buildItem) {
    final environment = Platform.environment;
    if (buildItem.target == Target.android) {
      final ndk = environment['ANDROID_NDK'];
      assert(ndk != null);
      final prebuiltDir = Directory(
        join(ndk!, 'toolchains', 'llvm', 'prebuilt'),
      );
      final prebuiltDirList = prebuiltDir.listSync();
      final map = {
        'armeabi-v7a': 'armv7a-linux-androideabi21-clang',
        'arm64-v8a': 'aarch64-linux-android21-clang',
        'x86': 'i686-linux-android21-clang',
        'x86_64': 'x86_64-linux-android21-clang',
      };
      return join(prebuiltDirList.first.path, 'bin', map[buildItem.archName]);
    }
    return 'gcc';
  }

  // Rust rule-match is the default first-hit engine on every
  // platform, lite included. Android/Linux/macOS link the Rust
  // static library via cgo; Windows stays CGO-free and loads
  // the MSVC cdylib by absolute path with a build-time SHA-256
  // self-check (core/rust_rule_shadow_windows.go).
  // ANGELA_RUST_SHADOW_BUILD=0 opts a build out explicitly.
  static bool rustRuleMatchEnabled(BuildItem buildItem, {bool lite = false}) {
    return Platform.environment['ANGELA_RUST_SHADOW_BUILD'] != '0';
  }

  static String? _rustTargetTriple(BuildItem buildItem) {
    switch ((buildItem.target, buildItem.arch)) {
      case (Target.android, Arch.arm64):
        return 'aarch64-linux-android';
      case (Target.android, Arch.arm):
        return 'armv7-linux-androideabi';
      case (Target.android, Arch.amd64):
        return 'x86_64-linux-android';
      case (Target.linux, Arch.amd64):
        return 'x86_64-unknown-linux-gnu';
      case (Target.linux, Arch.arm64):
        return 'aarch64-unknown-linux-gnu';
      case (Target.macos, Arch.arm64):
        return 'aarch64-apple-darwin';
      case (Target.macos, Arch.amd64):
        return 'x86_64-apple-darwin';
      case (Target.windows, Arch.amd64):
        return 'x86_64-pc-windows-msvc';
      case (Target.windows, Arch.arm64):
        return 'aarch64-pc-windows-msvc';
      default:
        return null;
    }
  }

  static String getTags(
    BuildItem buildItem, {
    bool lite = false,
    bool coreExec = false,
  }) {
    final rustShadow = rustRuleMatchEnabled(buildItem, lite: lite)
        ? ',rustshadow'
        : '';
    // coreexec marks desktop executable builds so the real main
    // (core/main.go) wins over the empty c-shared main.
    final execTag = coreExec ? ',coreexec' : '';
    if (lite) {
      return 'no_easytier,no_tailscale,no_zerotier,no_fake_tcp,'
          'with_low_memory$rustShadow$execTag';
    }
    final baseTags = 'with_gvisor$rustShadow$execTag';
    if (buildItem.target == Target.android &&
        buildItem.archName == 'armeabi-v7a') {
      return '$baseTags,with_low_memory';
    }
    return baseTags;
  }

  // Build the Rust rule-match static library for this item.
  // Fails the build loudly when cargo or the target is missing:
  // a default-replacement engine must never silently ship as
  // the Go stub. Opt out with ANGELA_RUST_SHADOW_BUILD=0.
  // Returns the Windows cdylib SHA-256 (injected into the core
  // via -ldflags for the runtime self-check), null elsewhere.
  static Future<String?> _buildRustRuleMatch(BuildItem buildItem) async {
    final triple = _rustTargetTriple(buildItem);
    if (triple == null) {
      throw 'no Rust target triple for ${buildItem.target} ${buildItem.arch}';
    }
    final env = <String, String>{};
    if (buildItem.target == Target.android) {
      // Link with the same NDK clang (API 21) the Go cgo build
      // uses, independent of any ~/.cargo/config.toml.
      final linkerKey =
          'CARGO_TARGET_${triple.toUpperCase().replaceAll('-', '_')}_LINKER';
      env[linkerKey] = _getCc(buildItem);
    }
    if (buildItem.target == Target.windows) {
      // Temporary crate-type override: Cargo.toml stays
      // static-only (a cdylib beside the .a caused the Android
      // DT_NEEDED accident); only this Windows build asks cargo
      // for a cdylib, and the .dll is copied beside the core.
      await exec(
        [
          'cargo', 'rustc', '--lib', '--release', '--target', triple,
          '--crate-type', 'cdylib',
        ],
        name: 'build rust rule-match cdylib ($triple)',
        environment: env,
        workingDirectory: join(_coreDir, 'rust-rule-match'),
      );
      final dll = File(
        join(
          _coreDir, 'rust-rule-match', 'target', triple, 'release',
          'angelaclash_rule_match.dll',
        ),
      );
      if (!dll.existsSync() || dll.lengthSync() == 0) {
        throw 'rust rule-match cdylib missing: ${dll.path}';
      }
      print('rust rule-match dll: ${dll.lengthSync()} bytes');
      return _fileSha256(dll);
    }
    await exec(
      ['cargo', 'build', '--release', '--target', triple],
      name: 'build rust rule-match ($triple)',
      environment: env,
      workingDirectory: join(_coreDir, 'rust-rule-match'),
    );
    final lib = File(
      join(
        _coreDir,
        'rust-rule-match',
        'target',
        triple,
        'release',
        'libangelaclash_rule_match.a',
      ),
    );
    if (!lib.existsSync() || lib.lengthSync() == 0) {
      throw 'rust rule-match static library missing: ${lib.path}';
    }
    // A stale shared library from an earlier cdylib build would
    // still win cgo's -l lookup over the .a and reintroduce the
    // unpackaged DT_NEEDED. Remove it so linking is static-only.
    for (final ext in ['.so', '.dylib']) {
      final stale = File(
        join(
          _coreDir,
          'rust-rule-match',
          'target',
          triple,
          'release',
          'libangelaclash_rule_match$ext',
        ),
      );
      if (stale.existsSync()) {
        print('removing stale shared rust library: ${stale.path}');
        stale.deleteSync();
      }
    }
    print('rust rule-match staticlib: ${lib.lengthSync()} bytes');
    return null;
  }

  // Android system libraries libmeta.so may legitimately need.
  // Anything else in DT_NEEDED is a library the APK does not
  // package, which only surfaces as a dlopen failure on device.
  static const _androidSystemLibs = {
    'libc.so',
    'libm.so',
    'libdl.so',
    'liblog.so',
    'libandroid.so',
    'libjnigraphics.so',
    'libEGL.so',
    'libGLESv1_CM.so',
    'libGLESv2.so',
    'libGLESv3.so',
    'libz.so',
    'libstdc++.so',
    'libcompiler_rt.so',
    'libmediandk.so',
    'libaaudio.so',
    'libOpenSLES.so',
    'libvulkan.so',
    'libnativewindow.so',
    'libsync.so',
  };

  // Packaging gate: fail the build when the Android core carries
  // a DT_NEEDED on a non-system (hence unpackaged) library.
  static void verifyAndroidCoreDeps(String path) {
    final needed = elfNeededLibraries(File(path).readAsBytesSync());
    final unpackaged = needed
        .where((name) => !_androidSystemLibs.contains(name))
        .toList();
    if (unpackaged.isNotEmpty) {
      throw 'libmeta.so needs unpackaged libraries $unpackaged '
          '(DT_NEEDED: $needed); link them statically or package them';
    }
    print('libmeta.so DT_NEEDED ok: $needed');
  }

  // glibc floor gate for the Linux core: the newest GLIBC_x.y
  // symbol version the binary requires must not exceed the
  // build runner's glibc (amd64 ubuntu-22.04 = 2.35, arm64
  // ubuntu-24.04-arm = 2.39), or the core would refuse to start
  // on systems at that floor. Prints the measured maximum.
  static void verifyLinuxGlibcFloor(String path, Arch? arch) {
    final floor = arch == Arch.arm64 ? (2, 39) : (2, 35);
    final text = String.fromCharCodes(File(path).readAsBytesSync());
    var maxVer = (0, 0);
    for (final m in RegExp(r'GLIBC_(\d+)\.(\d+)').allMatches(text)) {
      final v = (int.parse(m.group(1)!), int.parse(m.group(2)!));
      if (v.$1 > maxVer.$1 || (v.$1 == maxVer.$1 && v.$2 > maxVer.$2)) {
        maxVer = v;
      }
    }
    print('linux core max GLIBC symbol: ${maxVer.$1}.${maxVer.$2} '
        '(floor ${floor.$1}.${floor.$2})');
    if (maxVer.$1 > floor.$1 ||
        (maxVer.$1 == floor.$1 && maxVer.$2 > floor.$2)) {
      throw 'linux core requires GLIBC_${maxVer.$1}.${maxVer.$2}, '
          'above the ${floor.$1}.${floor.$2} floor';
    }
  }

  // Desktop core startup smoke: a core whose empty c-shared
  // main won over the real entry point exits 0 silently; the
  // real main prints "Arguments error" and exits 1 with no
  // argument. Runs only when the built core matches the host.
  static Future<void> smokeDesktopCore(String outPath, BuildItem item) async {
    if (!item.target.same) {
      print('core smoke skipped (cross target ${item.target.name})');
      return;
    }
    String? hostArch;
    if (Platform.isWindows) {
      hostArch = Platform.environment['PROCESSOR_ARCHITECTURE'];
    } else {
      final r = await Process.run('uname', ['-m']);
      hostArch = r.stdout.toString().trim();
    }
    final normalized = switch (hostArch?.toLowerCase()) {
      'amd64' || 'x86_64' || 'x64' => 'amd64',
      'arm64' || 'aarch64' => 'arm64',
      _ => null,
    };
    if (normalized != item.arch?.name) {
      print('core smoke skipped (host $hostArch != ${item.arch?.name})');
      return;
    }
    final result = await Process.run(outPath, const []);
    final out = '${result.stdout}${result.stderr}';
    if (result.exitCode != 1 || !out.contains('Arguments error')) {
      throw 'desktop core smoke failed: exit=${result.exitCode} '
          'output=$out (empty main regression?)';
    }
    print('desktop core smoke ok: exit 1, Arguments error');
  }

  // DT_NEEDED entries of a little-endian ELF (32- or 64-bit).
  static List<String> elfNeededLibraries(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    if (bytes.length < 64 ||
        bytes[0] != 0x7f ||
        bytes[1] != 0x45 || // E
        bytes[2] != 0x4c || // L
        bytes[3] != 0x46) {
      // F
      throw 'not an ELF file';
    }
    final is64 = bytes[4] == 2;
    if (bytes[5] != 1) throw 'only little-endian ELF is supported';
    int u16(int o) => data.getUint16(o, Endian.little);
    int u32(int o) => data.getUint32(o, Endian.little);
    int word(int o) =>
        is64 ? data.getUint64(o, Endian.little) : u32(o);
    final phoff = is64 ? word(0x20) : u32(0x1c);
    final phentsize = u16(is64 ? 0x36 : 0x2a);
    final phnum = u16(is64 ? 0x38 : 0x2c);
    int? dynamicOffset;
    int? dynamicSize;
    final loads = <(int, int, int)>[]; // (vaddr, offset, filesz)
    for (var i = 0; i < phnum; i++) {
      final ph = phoff + i * phentsize;
      final type = u32(ph);
      final offset = word(ph + (is64 ? 0x08 : 0x04));
      final vaddr = word(ph + (is64 ? 0x10 : 0x08));
      final filesz = word(ph + (is64 ? 0x20 : 0x10));
      if (type == 1) loads.add((vaddr, offset, filesz)); // PT_LOAD
      if (type == 2) {
        // PT_DYNAMIC
        dynamicOffset = offset;
        dynamicSize = filesz;
      }
    }
    if (dynamicOffset == null) return const [];
    final entrySize = is64 ? 16 : 8;
    final neededOffsets = <int>[];
    int? strtabVaddr;
    for (
      var o = dynamicOffset;
      o + entrySize <= dynamicOffset + (dynamicSize ?? 0);
      o += entrySize
    ) {
      final tag = is64
          ? data.getInt64(o, Endian.little)
          : data.getInt32(o, Endian.little);
      final value = word(o + (is64 ? 8 : 4));
      if (tag == 0) break; // DT_NULL
      if (tag == 1) neededOffsets.add(value); // DT_NEEDED
      if (tag == 5) strtabVaddr = value; // DT_STRTAB
    }
    if (neededOffsets.isEmpty || strtabVaddr == null) return const [];
    int? strtabOffset;
    for (final (vaddr, offset, filesz) in loads) {
      if (strtabVaddr >= vaddr && strtabVaddr < vaddr + filesz) {
        strtabOffset = offset + (strtabVaddr - vaddr);
      }
    }
    if (strtabOffset == null) throw 'DT_STRTAB outside PT_LOAD segments';
    String readString(int start) {
      var end = start;
      while (end < bytes.length && bytes[end] != 0) {
        end++;
      }
      return String.fromCharCodes(bytes.sublist(start, end));
    }

    return [
      for (final o in neededOffsets) readString(strtabOffset + o),
    ];
  }

  static String tagsMarkerPath(BuildItem buildItem) => join(
    outDir,
    '.tags',
    '${buildItem.target.name}-${buildItem.archName ?? buildItem.arch?.name}',
  );

  static Future<void> exec(
    List<String> executable, {
    String? name,
    Map<String, String>? environment,
    String? workingDirectory,
    bool runInShell = true,
  }) async {
    if (name != null) print('run $name');
    final process = await Process.start(
      executable[0],
      executable.sublist(1),
      environment: environment,
      workingDirectory: workingDirectory,
      runInShell: runInShell,
    );
    process.stdout.listen((data) {
      print(utf8.decode(data));
    });
    process.stderr.listen((data) {
      print(utf8.decode(data));
    });
    final exitCode = await process.exitCode;
    if (exitCode != 0 && name != null) throw '$name error';
  }

  static Future<String> calcSha256(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw 'File not exists';
    }
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static Future<String> resolveCoreVersion({String? explicitVersion}) async {
    final explicit = explicitVersion?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }

    final envVersion = Platform.environment['CORE_VERSION']?.trim();
    if (envVersion != null && envVersion.isNotEmpty) {
      return envVersion;
    }

    // AngelaMihomo: the vendored Mihomo tree carries no version of its
    // own, so the snapshot identity is pinned in core/CORE_VERSION.
    // The upstream commit the snapshot was taken from is recorded in
    // core/CORE_SOURCE. The pinned file wins over the network probe
    // below; update both files whenever the vendored core is synced.
    try {
      final coreVersionFile = File(join(_coreDir, 'CORE_VERSION'));
      if (coreVersionFile.existsSync()) {
        final fileVersion = coreVersionFile.readAsStringSync().trim();
        if (fileVersion.isNotEmpty) {
          return fileVersion;
        }
      }
    } catch (_) {}

    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 3);
      final request = await client.getUrl(
        Uri.parse('https://github.com/MetaCubeX/mihomo/releases/latest'),
      );
      request.followRedirects = false;
      final response =
          await request.close().timeout(const Duration(seconds: 3));
      final location = response.headers.value(HttpHeaders.locationHeader);
      client.close(force: true);
      if (location != null) {
        final tag = Uri.parse(location).pathSegments.last.trim();
        if (tag.isNotEmpty) {
          return tag;
        }
      }
    } catch (_) {}

    return 'alpha';
  }

  /// REA c51 item 10: release core builds must stamp a clean tree
  /// (the formal chain.36 libmeta carried vcs.modified=true, so the
  /// shipped core could not be traced to an exact commit). When
  /// ANGELA_REQUIRE_CLEAN_TREE=1 (set by CI on tag builds), refuse
  /// to build if any tracked file under core/ is modified. Untracked
  /// build outputs (downloaded geo assets, libclash products) do
  /// not count: they are not source. Local/dev builds are ungated.
  static Future<void> assertCleanCoreTreeIfRequired() async {
    if (Platform.environment['ANGELA_REQUIRE_CLEAN_TREE'] != '1') return;
    final result = await Process.run('git', [
      '-C',
      _coreDir,
      'status',
      '--porcelain',
      '--untracked-files=no',
      '--',
      '.',
    ], runInShell: true);
    if (result.exitCode != 0) {
      throw 'clean-tree gate: git status failed in $_coreDir: '
          '${result.stderr}';
    }
    final dirty = (result.stdout as String).trim();
    if (dirty.isNotEmpty) {
      throw 'clean-tree gate: tracked files under core/ are modified, '
          'refusing release core build (vcs.modified would be true):\n'
          '$dirty';
    }
    print('clean-tree gate: core/ tracked tree is clean');
  }

  static Future<List<String>> buildCore({
    required Mode mode,
    required Target target,
    Arch? arch,
    bool compatible = false,
    bool lite = false,
    String? coreVersion,
  }) async {
    await assertCleanCoreTreeIfRequired();
    final isLib = mode == Mode.lib;
    final resolvedVersion = await resolveCoreVersion(
      explicitVersion: coreVersion,
    );

    final items = buildItems.where((element) {
      return element.target == target &&
          (arch == null ? true : element.arch == arch);
    }).toList();

    final List<String> corePaths = [];

    for (final item in items) {
      final outFileDir = join(outDir, item.target.name, item.archName);

      final file = File(outFileDir);
      if (file.existsSync()) {
        file.deleteSync(recursive: true);
      }

      final fileName = isLib
          ? '$libName${item.target.dynamicLibExtensionName}'
          : '$coreName${item.target.executableExtensionName}';
      final outPath = join(outFileDir, fileName);
      corePaths.add(outPath);

      final Map<String, String> env = {};
      env['GOOS'] = item.target.os;
      if (item.arch != null) {
        env['GOARCH'] = item.arch!.name;
      }
      if (item.arch == Arch.amd64 && item.target == Target.macos) {
        env['GOAMD64'] = 'v1';
      } else if (item.arch == Arch.amd64 &&
          (item.target == Target.windows || item.target == Target.linux)) {
        env['GOAMD64'] = compatible ? 'v1' : 'v3';
      }
      final rustRuleMatch = rustRuleMatchEnabled(item, lite: lite);
      if (isLib) {
        env['CGO_ENABLED'] = '1';
        env['CC'] = _getCc(item);
        env['CFLAGS'] = '-O3 -Werror';
      } else if (rustRuleMatch && item.target != Target.windows) {
        // Linux/macOS core links the Rust static library via
        // cgo. Windows core stays CGO-free (LazyDLL cdylib).
        env['CGO_ENABLED'] = '1';
        env['CC'] = item.target == Target.macos
            ? 'clang -arch ${item.arch == Arch.arm64 ? 'arm64' : 'x86_64'}'
            : 'gcc';
      } else {
        env['CGO_ENABLED'] = '0';
      }

      final buildTags = getTags(item, lite: lite, coreExec: !isLib);

      String? rustDllHash;
      if (rustRuleMatch) {
        rustDllHash = await _buildRustRuleMatch(item);
      }

      await exec(
        ['go', 'mod', 'tidy'],
        name: 'go mod tidy',
        environment: env,
        workingDirectory: _coreDir,
      );

      final ldflags = [
        '-w',
        '-s',
        '-X github.com/metacubex/mihomo/constant.Version=$resolvedVersion',
        if (item.target == Target.android &&
            (item.arch == Arch.arm64 || item.arch == Arch.amd64))
          '-extldflags "-Wl,-z,max-page-size=16384"',
        if (rustDllHash != null) '-X main.rustRuleDLLHash=$rustDllHash',
      ].join(' ');

      final execLines = [
        'go',
        'build',
        '-trimpath',
        '-ldflags=$ldflags',
        '-tags=$buildTags',
        if (isLib) '-buildmode=c-shared',
        '-o',
        outPath,
      ];
      await exec(
        execLines,
        name: 'build core',
        environment: env,
        workingDirectory: _coreDir,
      );
      if (isLib && item.target == Target.android) {
        verifyAndroidCoreDeps(outPath);
      }
      if (rustDllHash != null) {
        // Package the cdylib beside the core executable; the
        // core loads it by absolute path and verifies this hash.
        final triple = _rustTargetTriple(item)!;
        final dllSrc = File(
          join(
            _coreDir, 'rust-rule-match', 'target', triple, 'release',
            'angelaclash_rule_match.dll',
          ),
        );
        final dllDst = join(outFileDir, 'angelaclash_rule_match.dll');
        dllSrc.copySync(dllDst);
        if (_fileSha256(File(dllDst)) != rustDllHash) {
          throw 'packaged rust dll hash mismatch: $dllDst';
        }
        print('rust dll packaged: $dllDst sha256=$rustDllHash');
        // Gate: the injected hash must be present in the core
        // binary, or the runtime self-check would (correctly)
        // fall back whole-set to Go and Windows would silently
        // never use the Rust engine.
        final coreBytes = File(outPath).readAsBytesSync();
        if (!String.fromCharCodes(coreBytes).contains(rustDllHash)) {
          throw 'rust dll hash not injected into core binary: $outPath';
        }
        print('rust dll hash injection verified in core binary');
      }
      if (!isLib && item.target == Target.linux) {
        verifyLinuxGlibcFloor(outPath, item.arch);
      }
      if (!isLib) {
        await smokeDesktopCore(outPath, item);
      }
      final marker = File(tagsMarkerPath(item));
      marker.parent.createSync(recursive: true);
      marker.writeAsStringSync(buildTags);
    }

    return corePaths;
  }

  static Future<void> buildHelper(Target target, String token) async {
    await exec(
      ['cargo', 'build', '--release', '--features', 'windows-service'],
      environment: {
        'TOKEN': token,
        'APP_EXE_NAME': '$appName${target.executableExtensionName}',
        'CORE_EXE_NAME': '${appName}Core${target.executableExtensionName}',
        'DEV_CORE_EXE_NAME':
            '${appName}DevCore${target.executableExtensionName}',
      },
      name: 'build helper',
      workingDirectory: _servicesDir,
    );
    final outPath = join(
      _servicesDir,
      'target',
      'release',
      'helper${target.executableExtensionName}',
    );
    final targetPath = join(
      Build.outDir,
      target.name,
      '${Build.helperName}${target.executableExtensionName}',
    );
    await _replaceFile(File(outPath), targetPath);
  }

  static Future<void> _replaceFile(File source, String destinationPath) async {
    final staleFile = File('$destinationPath.old');
    if (staleFile.existsSync()) {
      try {
        staleFile.deleteSync();
      } catch (_) {}
    }

    try {
      await source.copy(destinationPath);
    } on PathExistsException catch (e) {
      if (!Platform.isWindows || !File(destinationPath).existsSync()) {
        rethrow;
      }
      print(
        'Cannot replace $destinationPath (${e.osError?.message ?? e.message}), '
        'renaming the running binary aside and retrying.',
      );
      await File(destinationPath).rename(staleFile.path);
      await source.copy(destinationPath);
    }

    File(destinationPath).setLastModifiedSync(DateTime.now());

    if (staleFile.existsSync()) {
      try {
        staleFile.deleteSync();
      } catch (_) {}
    }
  }

  static List<String> getExecutable(String command) {
    return command.split(' ');
  }

  static Future<void> getDistributor() async {
    final distributorDir = join(
      current,
      'plugins',
      'flutter_distributor',
      'packages',
      'flutter_distributor',
    );

    await exec(
      name: 'clean distributor',
      Build.getExecutable('flutter clean'),
      workingDirectory: distributorDir,
    );
    await exec(
      name: 'upgrade distributor',
      Build.getExecutable('flutter pub upgrade'),
      workingDirectory: distributorDir,
    );
    await exec(
      name: 'get distributor',
      Build.getExecutable('dart pub global activate -s path $distributorDir'),
    );
  }

  static void copyFile(String sourceFilePath, String destinationFilePath) {
    final sourceFile = File(sourceFilePath);
    if (!sourceFile.existsSync()) {
      throw 'SourceFilePath not exists';
    }
    final destinationFile = File(destinationFilePath);
    final destinationDirectory = destinationFile.parent;
    if (!destinationDirectory.existsSync()) {
      destinationDirectory.createSync(recursive: true);
    }
    try {
      sourceFile.copySync(destinationFilePath);
      print('File copied successfully!');
    } catch (e) {
      print('Failed to copy file: $e');
    }
  }

  // Geo data is downloaded from the project's own data repository
  // (angelamihomo-geo, geo-data-2026.12), which mirrors the official
  // sources: MetaCubeX/meta-rules-dat for geoip.metadb and geosite.dat,
  // and the DB-IP ASN Lite database for ASN.mmdb.
  static const List<AssetDownloadItem> assetDownloadItems = [
    // The three geo assets below are pinned to the SHA-256 values in
    // the geo-data-2026.12 release's signed checksum manifest
    // (sha256sums.txt, Ed25519-signed by the project data key), the
    // same enforcement as BundleMRS.7z and zash.zip further down: a
    // download (or a cached copy) that does not match its pin fails
    // the build. When the bundled fallback data is refreshed (new
    // geo-data release), bump these three pins from the new release's
    // signed manifest in the same change.
    AssetDownloadItem(
      url:
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geosite.dat',
      fileName: 'GeoSite.dat',
      sha256:
          '96d7213b0ac12facf99e85375b02b2c719b20b931260957147fbc9f96d535e8e',
    ),
    AssetDownloadItem(
      url:
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/geoip.metadb',
      fileName: 'geoip.metadb',
      sha256:
          '5ab7b7fdbffb008bb8306d1e675b51e407986e6682a7a88f3ae50d6a50f9c9af',
    ),
    AssetDownloadItem(
      url:
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.12/ASN.mmdb',
      fileName: 'ASN.mmdb',
      sha256:
          'c9d3c3f57a9dc394e754094f5ff8d596857066efd4a5a862afe817bc97b98f66',
    ),
    AssetDownloadItem(
      // The official MetaCubeX rule set bundle, mirrored into the
      // project's own data repo; see the angelamihomo-geo release
      // notes. The pinned digest is the mirrored file's SHA-256 from
      // the signed core-bundle-2026.12 manifest; a download (or a
      // cached copy) that does not match it fails the build.
      url:
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/core-bundle-2026.12/BundleMRS.7z',
      fileName: 'BundleMRS.7z',
      sha256:
          '7c33c961f8c4f3f341e12d24549c4c0518abf940ed106d429c94adbf338a95af',
    ),
    AssetDownloadItem(
      // zashboard v3.30.0 dist-no-fonts, mirrored into the project's
      // own data repo (T214); original: Zephyruso/zashboard. Pinned
      // to the mirrored file's SHA-256, like BundleMRS.7z above.
      url:
          'https://github.com/dukangalex/angelamihomo-geo/releases/download/core-bundle-2026.12/zash.zip',
      fileName: 'zash.zip',
      sha256:
          'ec794e7c4daf4c839ecbc0a1292fdaf7bc7a6e3e4a4ce284db2b32379145c278',
    ),
  ];

  static String _fileSha256(File file) =>
      sha256.convert(file.readAsBytesSync()).toString();

  static Future<void> ensureAssets({bool force = false}) async {
    final dataDir = Directory(join(current, 'assets', 'data'));
    if (!dataDir.existsSync()) {
      dataDir.createSync(recursive: true);
    }

    final now = DateTime.now();
    final maxAge = const Duration(hours: 48);

    for (final item in assetDownloadItems) {
      final targetFile = File(join(dataDir.path, item.fileName));
      var shouldDownload = force;

      if (!shouldDownload) {
        if (!targetFile.existsSync() || targetFile.lengthSync() == 0) {
          shouldDownload = true;
        } else if (item.sha256 != null &&
            _fileSha256(targetFile) != item.sha256) {
          // A pinned asset whose bytes differ from the pin — e.g. a
          // cached copy of the previous bundle release, which ships
          // under the same file name — is never trusted as current.
          print(
            '${item.fileName} does not match its pinned SHA-256, '
            'downloading again.',
          );
          shouldDownload = true;
        } else {
          final lastModified = targetFile.lastModifiedSync();
          final age = now.difference(lastModified);
          if (age >= maxAge) {
            shouldDownload = true;
          }
        }
      }

      if (shouldDownload) {
        print('Downloading ${item.fileName} from ${item.url} ...');
        await _downloadAsset(item.url, targetFile.path);
        if (item.sha256 != null && _fileSha256(targetFile) != item.sha256) {
          targetFile.deleteSync();
          throw StateError(
            'SHA-256 mismatch for ${item.fileName} downloaded from '
            '${item.url}: expected ${item.sha256}. Refusing to build '
            'with an unverified bundle asset.',
          );
        }
        print('Downloaded ${item.fileName} successfully.');
      } else {
        final ageHours = now.difference(targetFile.lastModifiedSync()).inHours;
        print('${item.fileName} is up to date (${ageHours}h < 48h).');
      }
    }
  }

  static Future<void> _downloadAsset(
    String url,
    String destinationPath, {
    int maxRetries = 3,
  }) async {
    final tempPath = '$destinationPath.tmp';
    final tempFile = File(tempPath);
    if (tempFile.existsSync()) {
      tempFile.deleteSync();
    }

    for (var attempt = 1; attempt <= maxRetries; attempt++) {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 30);
      try {
        final request = await client.getUrl(Uri.parse(url));
        request.followRedirects = true;
        request.maxRedirects = 10;
        final response = await request.close();
        if (response.statusCode != HttpStatus.ok) {
          throw HttpException(
            'Failed with status ${response.statusCode}',
            uri: Uri.parse(url),
          );
        }
        final sink = tempFile.openWrite();
        await response.pipe(sink);
        await sink.flush();
        await sink.close();

        final destinationFile = File(destinationPath);
        if (destinationFile.existsSync()) {
          destinationFile.deleteSync();
        }
        tempFile.renameSync(destinationPath);
        File(destinationPath).setLastModifiedSync(DateTime.now());
        return;
      } catch (e) {
        if (tempFile.existsSync()) {
          try {
            tempFile.deleteSync();
          } catch (_) {}
        }
        if (attempt == maxRetries) {
          rethrow;
        }
        print('Download failed ($e), retrying ($attempt/$maxRetries)...');
        await Future.delayed(Duration(seconds: attempt * 2));
      } finally {
        client.close();
      }
    }
  }
}

class AssetDownloadItem {
  final String url;
  final String fileName;

  /// Pinned SHA-256 for assets whose bytes are part of the build's
  /// integrity contract (the core bundle). Null for the geo data
  /// files, whose freshness is the data channel's business instead.
  final String? sha256;

  const AssetDownloadItem({
    required this.url,
    required this.fileName,
    this.sha256,
  });
}

final _managedVersionPattern = RegExp(
  r'^//\s*@version\s+(\d+)\s*$',
  multiLine: true,
);

Future<void> _bumpManagedScriptVersion() async {
  const path = 'assets/scripts/managed.js';
  final file = File(path);
  final current = await file.readAsString();
  final currentVersion = _managedVersionPattern.firstMatch(current)?.group(1);
  if (currentVersion == null) return;
  final now = DateTime.now().toUtc();
  final day =
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  final today = int.parse('${day}01');
  final next = int.parse(currentVersion) + 1;
  final version = today > next ? today : next;
  await file.writeAsString(
    current.replaceFirst(_managedVersionPattern, '// @version $version'),
  );
  print('managed.js version $currentVersion -> $version');
}

class BuildCommand extends Command {
  Target target;

  BuildCommand({required this.target}) {
    if (target == Target.android || target == Target.linux) {
      argParser.addOption(
        'arch',
        valueHelp: [
          if (target != Target.android) 'auto',
          ...arches.map((e) => e.name),
        ].join(','),
        help: 'The $name build desc',
      );
    } else {
      argParser.addOption(
        'arch',
        valueHelp: ['auto', ...arches.map((e) => e.name)].join(','),
        help: 'The $name build archName',
      );
    }
    argParser.addOption(
      'out',
      valueHelp: [
        if (target.same) 'app',
        'core',
        'core-only',
        'helper',
      ].join(','),
      help: 'The $name build arch',
    );
    argParser.addOption(
      'core-hash',
      help:
          'SHA256 hash of the (signed) core binary, used when --out=helper to embed the correct TOKEN',
    );
    argParser.addOption(
      'env',
      valueHelp: ['pre', 'stable'].join(','),
      help: 'The $name build env',
    );
    argParser.addFlag(
      'compatible',
      help: 'Build with GOAMD64=v2 for broader compatibility on amd64',
    );
    argParser.addFlag('dev', help: 'Build debug/dev variant');
    argParser.addFlag(
      'ensure',
      help: 'Skip build if output artifact already exists',
    );
    argParser.addFlag(
      'lite',
      help:
          'Build the Lite variant without easytier, tailscale, zerotier, fake-tcp and gVisor',
    );
    argParser.addOption(
      'core-version',
      help: 'Version string injected into the core binary',
    );
  }

  @override
  String get description => 'build $name application';

  @override
  String get name => target.name;

  List<Arch> get arches => Build.buildItems
      .where((element) => element.target == target && element.arch != null)
      .map((e) => e.arch!)
      .toList();

  Future<void> _getLinuxDependencies(Arch arch) async {
    await Build.exec(Build.getExecutable('sudo apt update -y'));
    await Build.exec(
      Build.getExecutable('sudo apt install -y ninja-build libgtk-3-dev'),
    );
    await Build.exec(
      Build.getExecutable('sudo apt install -y libayatana-appindicator3-dev'),
    );
    await Build.exec(
      Build.getExecutable('sudo apt-get install -y libkeybinder-3.0-dev'),
    );
    await Build.exec(Build.getExecutable('sudo apt install -y locate'));
    if (arch == Arch.amd64) {
      await Build.exec(
        Build.getExecutable('sudo apt install -y rpm patchelf libfuse2'),
      );

      // T253: appimagetool is pinned to AppImageKit release 12 (the
      // last versioned release) and hash-verified before install —
      // the previous 'continuous' URL was a moving target whose
      // bytes could change under the build at any time. Bump the
      // version and the pinned digest together.
      await Build.exec(
        Build.getExecutable(
          'wget -O appimagetool https://github.com/AppImage/AppImageKit/releases/download/12/appimagetool-x86_64.AppImage',
        ),
      );
      await Build.exec(
        Build.getExecutable(
          'echo "d918b4df547b388ef253f3c9e7f6529ca81a885395c31f619d9aaf7030499a13  appimagetool" | sha256sum -c -',
        ),
      );
      await Build.exec(Build.getExecutable('chmod +x appimagetool'));
      await Build.exec(
        Build.getExecutable('sudo mv appimagetool /usr/local/bin/'),
      );
    }
  }

  Future<void> _setLinuxCoreSetuid() async {
    final coreFile = File('libclash/linux/AngelaMihomoCore');
    if (!coreFile.existsSync()) return;
    try {
      await Process.run('chmod', ['0755', coreFile.path]);
    } catch (_) {}
  }

  Future<void> _getMacosDependencies() async {
    // T253: appdmg pinned to an exact version; npm verifies the
    // tarball against the registry's published integrity digest.
    await Build.exec(Build.getExecutable('npm install -g appdmg@0.6.6'));
  }

  Future<void> _buildDistributor({
    required Target target,
    required String targets,
    String args = '',
    required String env,
    required String suffix,
    bool lite = false,
  }) async {
    final suffixArg = suffix.isNotEmpty
        ? ' --build-dart-define=APP_ASSET_SUFFIX=$suffix'
        : '';

    final appDevArg = Build.isDev ? ' --build-dart-define=APP_DEV=true' : '';
    final appLiteArg = lite ? ' --build-dart-define=APP_LITE=true' : '';

    await Build.getDistributor();
    await Build.exec(
      name: name,
      Build.getExecutable(
        'flutter_distributor package --skip-clean --platform ${target.name} --targets $targets --flutter-build-args=verbose$args$suffixArg --build-dart-define=APP_ENV=$env$appDevArg$appLiteArg',
      ),
    );
  }

  Future<String?> get systemArch async {
    if (Platform.isWindows) {
      return Platform.environment['PROCESSOR_ARCHITECTURE'];
    } else if (Platform.isLinux || Platform.isMacOS) {
      final result = await Process.run('uname', ['-m']);
      return result.stdout.toString().trim();
    }
    return null;
  }

  String? _mapHostArch(String? hostArch) {
    if (hostArch == null) return null;
    final lower = hostArch.toLowerCase();
    if (lower == 'amd64' || lower == 'x86_64' || lower == 'x64') return 'amd64';
    if (lower == 'arm64' || lower == 'aarch64') return 'arm64';
    if (lower.startsWith('arm')) return 'arm';
    return null;
  }

  List<String> _expectedOutputs(Arch? arch) {
    final items = Build.buildItems.where((element) {
      return element.target == target &&
          (arch == null ? true : element.arch == arch);
    });

    final outputs = <String>[];
    for (final item in items) {
      final outFileDir = join(Build.outDir, item.target.name, item.archName);
      if (target == Target.android) {
        outputs.add(join(outFileDir, '${Build.libName}.so'));
        outputs.add(join(outFileDir, '${Build.libName}.h'));
        continue;
      }

      outputs.add(
        join(outFileDir, '${Build.coreName}${target.executableExtensionName}'),
      );

      if (target == Target.windows) {
        outputs.add(
          join(
            outFileDir,
            '${Build.helperName}${target.executableExtensionName}',
          ),
        );
      }
    }
    return outputs;
  }

  DateTime _latestModified(Iterable<FileSystemEntity> entities) {
    var latest = DateTime.fromMillisecondsSinceEpoch(0);
    for (final entity in entities) {
      if (!entity.existsSync()) continue;
      final modified = entity.statSync().modified;
      if (modified.isAfter(latest)) latest = modified;
    }
    return latest;
  }

  DateTime _windowsSourcesLastModified() {
    final sources = <FileSystemEntity>[File(join(current, 'setup.dart'))];

    final helperDir = Directory(Build._servicesDir);
    if (helperDir.existsSync()) {
      sources.addAll(
        helperDir.listSync(recursive: true).where((entity) {
          return entity is File &&
              !isWithin(join(Build._servicesDir, 'target'), entity.path);
        }),
      );
    }

    final coreDir = Directory(Build._coreDir);
    if (coreDir.existsSync()) {
      sources.addAll(coreDir.listSync(recursive: true).whereType<File>());
    }

    return _latestModified(sources);
  }

  bool _outputsAreFresh(Arch? arch, bool lite) {
    final outputs = _expectedOutputs(arch);
    if (outputs.isEmpty || !outputs.every((path) => File(path).existsSync())) {
      return false;
    }

    final tagsMatch = Build.buildItems
        .where((item) {
          return item.target == target &&
              (arch == null ? true : item.arch == arch);
        })
        .every((item) {
          final marker = File(Build.tagsMarkerPath(item));
          return marker.existsSync() &&
              marker.readAsStringSync() ==
                Build.getTags(item, lite: lite, coreExec: target != Target.android);
        });
    if (!tagsMatch) {
      return false;
    }

    if (target == Target.windows) {
      final latestInput = _windowsSourcesLastModified();
      final oldestOutput = outputs
          .map((path) => File(path).statSync().modified)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      return !oldestOutput.isBefore(latestInput);
    }

    return true;
  }

  @override
  Future<void> run() async {
    await execute(
      archName: argResults?['arch'],
      out: argResults?['out'],
      env: argResults?['env'] ?? 'pre',
      dev: argResults?['dev'] ?? false,
      ensure: argResults?['ensure'] ?? false,
      compatible: argResults?['compatible'] ?? false,
      coreHash: argResults?['core-hash'] as String?,
      lite: argResults?['lite'] ?? false,
      coreVersion: argResults?['core-version'] as String?,
    );
  }

  Future<void> execute({
    String? archName,
    String? out,
    String env = 'pre',
    bool dev = false,
    bool ensure = false,
    bool compatible = false,
    String? coreHash,
    bool lite = false,
    String? coreVersion,
  }) async {
    if (compatible && target != Target.windows && target != Target.linux) {
      throw '--compatible is only supported for windows and linux';
    }
    final mode = target == Target.android ? Mode.lib : Mode.core;
    final String actualOut = out ?? (target.same ? 'app' : 'core');
    Build.isDev = dev;

    await Build.ensureAssets();

    if (archName == 'auto') {
      if (target == Target.android) {
        throw '--arch auto is not supported for android; choose the device ABI explicitly';
      }
      if (!target.same) {
        throw '--arch auto can only be used for the current host platform';
      }
      archName = _mapHostArch(await systemArch);
      if (archName == null) {
        throw 'Unable to detect host architecture';
      }
    }

    final currentArches = arches
        .where((element) => element.name == archName)
        .toList();
    final arch = currentArches.isEmpty ? null : currentArches.first;

    if (arch == null && target != Target.android) {
      throw 'Invalid arch parameter';
    }

    if (ensure && actualOut != 'app') {
      if (_outputsAreFresh(arch, lite)) {
        print('${target.name} output already exists');
        return;
      }
    }

    final corePaths = await Build.buildCore(
      target: target,
      arch: arch,
      mode: mode,
      compatible: compatible,
      lite: lite,
      coreVersion: coreVersion,
    );

    if (actualOut == 'core-only') {
      return;
    }

    if (actualOut == 'helper') {
      if (target != Target.windows) {
        throw '--out helper is only supported for windows';
      }
      if (coreHash == null || coreHash.isEmpty) {
        throw '--core-hash is required when --out=helper';
      }
      await Build.buildHelper(target, coreHash);
      return;
    }

    if (actualOut != 'app') {
      if (target == Target.windows) {
        final token = await Build.calcSha256(corePaths.first);
        await Build.buildHelper(target, token);
      }
      return;
    }

    await _bumpManagedScriptVersion();

    final String desc = [
      if (archName != null && archName.isNotEmpty) archName,
      if (compatible) 'compatible',
      if (lite && target != Target.android) 'lite',
    ].join('-');

    String appAssetSuffix = '';
    switch (target) {
      case Target.windows:
        appAssetSuffix = 'windows-$desc-setup.exe';
        break;
      case Target.macos:
        appAssetSuffix = 'macos-$desc.dmg';
        break;
      case Target.linux:
        break;
      case Target.android:
        final variant = lite ? 'android-lite' : 'android';
        if (archName == 'universal') {
          appAssetSuffix = '$variant-universal.apk';
        } else if (arch == Arch.arm64) {
          appAssetSuffix = '$variant-arm64-v8a.apk';
        } else if (arch == Arch.arm) {
          appAssetSuffix = '$variant-armeabi-v7a.apk';
        } else if (arch == Arch.amd64) {
          appAssetSuffix = '$variant-x86_64.apk';
        }
        break;
    }

    switch (target) {
      case Target.windows:
        final token = target != Target.android
            ? await Build.calcSha256(corePaths.first)
            : null;
        Build.buildHelper(target, token!);
        await _buildDistributor(
          target: target,
          targets: 'exe',
          args: ' --description $desc --build-dart-define=CORE_SHA256=$token',
          env: env,
          suffix: appAssetSuffix,
          lite: lite,
        );
        return;
      case Target.linux:
        final targetMap = {Arch.arm64: 'linux-arm64', Arch.amd64: 'linux-x64'};
        final targets = [
          'deb',
          if (arch == Arch.amd64) 'appimage',
          if (arch == Arch.amd64) 'rpm',
        ];
        final defaultTarget = targetMap[arch];
        await _getLinuxDependencies(arch!);
        await _setLinuxCoreSetuid();
        for (final t in targets) {
          final ext = t == 'appimage' ? 'AppImage' : t;
          final currentSuffix = 'linux-$desc.$ext';
          await _buildDistributor(
            target: target,
            targets: t,
            args: ' --description $desc --build-target-platform $defaultTarget',
            env: env,
            suffix: currentSuffix,
            lite: lite,
          );
        }
        return;
      case Target.android:
        final targetMap = {
          Arch.arm: 'android-arm',
          Arch.arm64: 'android-arm64',
          Arch.amd64: 'android-x64',
        };
        final defaultArches = [Arch.arm, Arch.arm64, Arch.amd64];
        final defaultTargets = defaultArches
            .where((element) => arch == null ? true : element == arch)
            .map((e) => targetMap[e])
            .toList();

        final buildArgs = archName == 'universal'
            ? ' --build-target-platform ${defaultTargets.join(",")} --description ${lite ? 'lite-universal' : 'universal'}'
            : ',split-per-abi --build-target-platform ${defaultTargets.join(",")}${lite ? ' --description lite' : ''}';

        _buildDistributor(
          target: target,
          targets: 'apk',
          args: buildArgs,
          env: env,
          suffix: appAssetSuffix,
          lite: lite,
        );
        return;
      case Target.macos:
        await _getMacosDependencies();
        await Build.exec(
          Build.getExecutable('rm -rf Pods Podfile.lock'),
          workingDirectory: 'macos',
        );
        await Build.exec(Build.getExecutable('flutter pub get'));
        await Build.exec(
          Build.getExecutable('pod install --repo-update'),
          workingDirectory: 'macos',
        );
        await _buildDistributor(
          target: target,
          targets: 'dmg',
          args: ' --description $desc',
          env: env,
          suffix: appAssetSuffix,
          lite: lite,
        );
        return;
    }
  }
}

class AutoBuildCommand extends Command {
  AutoBuildCommand() {
    argParser.addOption(
      'device-id',
      help:
          'Target Flutter device ID (e.g. from \${command:flutter.getSelectedDeviceId})',
    );
    argParser.addOption(
      'arch',
      help: 'Target architecture (default: auto detect based on device)',
    );
    argParser.addOption(
      'out',
      valueHelp: ['app', 'core', 'core-only', 'helper'].join(','),
      defaultsTo: 'core',
      help: 'Build output type',
    );
    argParser.addOption(
      'core-hash',
      help: 'SHA256 hash of the core binary when --out=helper',
    );
    argParser.addOption(
      'env',
      valueHelp: ['pre', 'stable'].join(','),
      help: 'Build env',
    );
    argParser.addFlag(
      'compatible',
      help: 'Build with GOAMD64=v2 for broader compatibility on amd64',
    );
    argParser.addFlag('dev', help: 'Build debug/dev variant');
    argParser.addFlag(
      'ensure',
      help: 'Skip build if output artifact already exists',
    );
    argParser.addFlag(
      'lite',
      help:
          'Build the Lite variant without easytier, tailscale, zerotier, fake-tcp and gVisor',
    );
    argParser.addOption(
      'core-version',
      help: 'Version string injected into the core binary',
    );
  }

  @override
  String get description => 'Automatically detect target device and build core';

  @override
  String get name => 'auto';

  @override
  Future<void> run() async {
    final optDeviceId = argResults?['device-id']?.toString().trim() ?? '';
    final rawDeviceId = optDeviceId.startsWith('-') ? '' : optDeviceId;
    final String? explicitArch = argResults?['arch'];

    Target? target;
    String? archName = explicitArch;

    if (rawDeviceId == 'windows') {
      target = Target.windows;
      archName ??= 'auto';
    } else if (rawDeviceId == 'macos') {
      target = Target.macos;
      archName ??= 'auto';
    } else if (rawDeviceId == 'linux') {
      target = Target.linux;
      archName ??= 'auto';
    } else if (rawDeviceId == 'chrome' ||
        rawDeviceId == 'edge' ||
        rawDeviceId == 'web-server') {
      print(
        'Web device "$rawDeviceId" does not require core binary. Skipping.',
      );
      return;
    } else if (rawDeviceId.isEmpty) {
      if (Platform.isWindows) {
        target = Target.windows;
      } else if (Platform.isMacOS) {
        target = Target.macos;
      } else if (Platform.isLinux) {
        target = Target.linux;
      } else {
        throw 'No device specified and unable to determine host platform.';
      }
      archName ??= 'auto';
    } else {
      final res = await Process.run('flutter', [
        'devices',
        '--machine',
      ], runInShell: true);
      if (res.exitCode != 0) {
        throw 'Failed to execute "flutter devices --machine": ${res.stderr}';
      }
      final jsonList = jsonDecode(res.stdout.toString()) as List<dynamic>;
      final device = jsonList.cast<Map<String, dynamic>?>().firstWhere(
        (d) => d?['id'] == rawDeviceId,
        orElse: () => null,
      );

      if (device == null) {
        throw 'Device "$rawDeviceId" not found in flutter devices list.';
      }

      final targetPlatform = (device['targetPlatform'] as String? ?? '')
          .toLowerCase();
      if (targetPlatform.startsWith('android')) {
        target = Target.android;
        if (archName == null) {
          if (targetPlatform.contains('arm64')) {
            archName = 'arm64';
          } else if (targetPlatform.contains('x64') ||
              targetPlatform.contains('x86_64')) {
            archName = 'amd64';
          } else if (targetPlatform.contains('arm')) {
            archName = 'arm';
          } else {
            throw 'Unsupported android platform architecture: $targetPlatform';
          }
        }
      } else if (targetPlatform.startsWith('darwin') ||
          targetPlatform.startsWith('macos')) {
        target = Target.macos;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('windows')) {
        target = Target.windows;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('linux')) {
        target = Target.linux;
        archName ??= 'auto';
      } else if (targetPlatform.startsWith('web')) {
        print(
          'Web target platform "$targetPlatform" does not require core binary. Skipping.',
        );
        return;
      } else {
        throw 'Unknown or unsupported targetPlatform: $targetPlatform';
      }
    }

    final cmd = BuildCommand(target: target);
    await cmd.execute(
      archName: archName,
      out: argResults?['out'] ?? 'core',
      env: argResults?['env'] ?? 'pre',
      dev: argResults?['dev'] ?? false,
      ensure: argResults?['ensure'] ?? false,
      compatible: argResults?['compatible'] ?? false,
      coreHash: argResults?['core-hash'] as String?,
      lite: argResults?['lite'] ?? false,
      coreVersion: argResults?['core-version'] as String?,
    );
  }
}

class AssetsCommand extends Command {
  AssetsCommand() {
    argParser.addFlag(
      'force',
      abbr: 'f',
      help: 'Force download assets even if within 48 hours',
    );
  }

  @override
  String get description => 'Download or update assets if older than 48 hours';

  @override
  String get name => 'assets';

  @override
  Future<void> run() async {
    final force = argResults?['force'] as bool? ?? false;
    await Build.ensureAssets(force: force);
  }
}

Future<void> main(Iterable<String> args) async {
  final runner = CommandRunner('setup', 'build Application');
  runner.addCommand(AutoBuildCommand());
  runner.addCommand(AssetsCommand());
  runner.addCommand(BuildCommand(target: Target.android));
  runner.addCommand(BuildCommand(target: Target.linux));
  runner.addCommand(BuildCommand(target: Target.windows));
  runner.addCommand(BuildCommand(target: Target.macos));
  await runner.run(args);
}
