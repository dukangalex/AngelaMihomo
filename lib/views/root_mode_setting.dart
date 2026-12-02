import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/root_mode.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/plugins/service.dart' as service_plugin;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// T448 (user, 2026-11-30): every root item carries an
/// operation guide reachable from its own settings row. A
/// guide always has the same five sections: prerequisites,
/// enable/switch steps, when to use it, troubleshooting,
/// notes.
enum RootGuideTopic { tproxy, tunRoot, tun2socks, bpf2socks, daemon, zygisk }

extension RootGuideTopicExt on RootGuideTopic {
  String get title => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.runModeTproxy,
    RootGuideTopic.tunRoot => appLocalizations.runModeTunRoot,
    RootGuideTopic.tun2socks => appLocalizations.runModeTun2socks,
    RootGuideTopic.bpf2socks => appLocalizations.runModeBpf2socks,
    RootGuideTopic.daemon => appLocalizations.rootDaemonWatch,
    RootGuideTopic.zygisk => appLocalizations.zygiskEnhance,
  };

  String get prereq => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.tproxyGuidePrereq,
    RootGuideTopic.tunRoot => appLocalizations.tunRootGuidePrereq,
    RootGuideTopic.tun2socks => appLocalizations.tun2socksGuidePrereq,
    RootGuideTopic.bpf2socks => appLocalizations.bpf2socksGuidePrereq,
    RootGuideTopic.daemon => appLocalizations.daemonGuidePrereq,
    RootGuideTopic.zygisk => appLocalizations.zygiskGuidePrereq,
  };

  String get steps => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.tproxyGuideSteps,
    RootGuideTopic.tunRoot => appLocalizations.tunRootGuideSteps,
    RootGuideTopic.tun2socks => appLocalizations.tun2socksGuideSteps,
    RootGuideTopic.bpf2socks => appLocalizations.bpf2socksGuideSteps,
    RootGuideTopic.daemon => appLocalizations.daemonGuideSteps,
    RootGuideTopic.zygisk => appLocalizations.zygiskGuideSteps,
  };

  String get scenes => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.tproxyGuideScenes,
    RootGuideTopic.tunRoot => appLocalizations.tunRootGuideScenes,
    RootGuideTopic.tun2socks => appLocalizations.tun2socksGuideScenes,
    RootGuideTopic.bpf2socks => appLocalizations.bpf2socksGuideScenes,
    RootGuideTopic.daemon => appLocalizations.daemonGuideScenes,
    RootGuideTopic.zygisk => appLocalizations.zygiskGuideScenes,
  };

  String get troubles => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.tproxyGuideTroubles,
    RootGuideTopic.tunRoot => appLocalizations.tunRootGuideTroubles,
    RootGuideTopic.tun2socks => appLocalizations.tun2socksGuideTroubles,
    RootGuideTopic.bpf2socks => appLocalizations.bpf2socksGuideTroubles,
    RootGuideTopic.daemon => appLocalizations.daemonGuideTroubles,
    RootGuideTopic.zygisk => appLocalizations.zygiskGuideTroubles,
  };

  String get notes => switch (this) {
    RootGuideTopic.tproxy => appLocalizations.tproxyGuideNotes,
    RootGuideTopic.tunRoot => appLocalizations.tunRootGuideNotes,
    RootGuideTopic.tun2socks => appLocalizations.tun2socksGuideNotes,
    RootGuideTopic.bpf2socks => appLocalizations.bpf2socksGuideNotes,
    RootGuideTopic.daemon => appLocalizations.daemonGuideNotes,
    RootGuideTopic.zygisk => appLocalizations.zygiskGuideNotes,
  };

  static RootGuideTopic forMode(RunMode mode) => switch (mode) {
    RunMode.tproxy => RootGuideTopic.tproxy,
    RunMode.tunRoot => RootGuideTopic.tunRoot,
    RunMode.tun2socks => RootGuideTopic.tun2socks,
    RunMode.bpf2socks => RootGuideTopic.bpf2socks,
    RunMode.vpn => RootGuideTopic.tunRoot,
  };
}

class RootModeGuidePage extends StatelessWidget {
  final RootGuideTopic topic;

  const RootModeGuidePage({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    final sections = <(String, String)>[
      (appLocalizations.rootGuidePrereq, topic.prereq),
      (appLocalizations.rootGuideSteps, topic.steps),
      (appLocalizations.rootGuideScenes, topic.scenes),
      (appLocalizations.rootGuideTroubles, topic.troubles),
      (appLocalizations.rootGuideNotes, topic.notes),
    ];
    return CommonScaffold(
      title: '${topic.title} · ${appLocalizations.rootGuide}',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          for (final (header, body) in sections) ...[
            Text(
              header,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                // T459 (user, on-device): the section headers were
                // near-black on the dark ground. This file imports
                // flutter/material, whose Theme.of resolves to the
                // fallback LIGHT theme (the app runs on the
                // material_ui fork's Theme), so the title style's
                // own colour is the light theme's near-black text.
                // Pin the colour to the app theme's onSurface —
                // read through the common extension, which
                // resolves the fork's theme — so the headers
                // follow the active brightness in both modes;
                // size and weight stay the title style's own, a
                // clear step over the body text.
                color: context.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(body),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

/// The per-item operation-guide entry (T448), rendered as a
/// settings navigation row (T468): the ListItem.next form
/// the settings hub uses (lib/views/config/config.dart) —
/// chevron trailing, full-row tap — without a leading icon,
/// like every other row on this page. The guide page passes
/// through unwrapped: it is a full scaffold with its own
/// title (and the T459 header contrast fix), not a sheet
/// body waiting for the sheet's scaffold.
Widget _guideRow(BuildContext context, RootGuideTopic topic) {
  return ListItem.next(
    title: Text(appLocalizations.rootGuide),
    delegate: NextDelegate(
      title: '${topic.title} · ${appLocalizations.rootGuide}',
      wrap: false,
      builder: (_) => RootModeGuidePage(topic: topic),
    ),
  );
}

/// The run-mode picker plus live environment status. Picking
/// a root mode probes first: when the environment cannot run
/// it, the change is refused with the concrete reason and
/// remedy instead of failing later at start time.
class RunModeItem extends ConsumerStatefulWidget {
  const RunModeItem({super.key});

  @override
  ConsumerState<RunModeItem> createState() => _RunModeItemState();
}

class _RunModeItemState extends ConsumerState<RunModeItem> {
  RootProbe? _probe;

  @override
  void initState() {
    super.initState();
    _refreshProbe();
  }

  Future<void> _refreshProbe() async {
    try {
      final raw = await service_plugin.Service().rootProbe();
      if (!mounted) return;
      setState(() => _probe = parseRootProbe(raw));
    } catch (_) {
      // Probe is advisory in the settings page; start-time
      // gating does not depend on it.
    }
  }

  Future<void> _onChanged(RunMode? value) async {
    if (value == null) return;
    if (value.isRoot) {
      final raw = await service_plugin.Service().rootProbe();
      final probe = parseRootProbe(raw);
      if (!mounted) return;
      setState(() => _probe = probe);
      final blocker = probe.startBlocker(value);
      if (blocker != null) {
        await globalState.showMessage(
          message: TextSpan(text: blocker),
          cancelable: false,
        );
        return;
      }
    }
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(runMode: value));
  }

  @override
  Widget build(BuildContext context) {
    final runMode = ref.watch(
      appSettingProvider.select((state) => state.runMode),
    );
    final probe = _probe;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem<RunMode>.options(
          title: Text(appLocalizations.runMode),
          subtitle: Text(appLocalizations.runModeDesc),
          delegate: OptionsDelegate<RunMode>(
            title: appLocalizations.runMode,
            options: RunMode.values,
            onChanged: _onChanged,
            textBuilder: (mode) => mode.localizedName,
            subtitleBuilder: (mode) {
              if (mode == RunMode.bpf2socks &&
                  probe != null &&
                  !probe.ebpfSupported) {
                return appLocalizations.rootEbpfHelp;
              }
              return mode.desc;
            },
            value: runMode,
          ),
        ),
        if (probe != null)
          // T452: a bare ListTile from package:flutter throws
          // "No Material widget found" here — the app tree is
          // built on the material_ui fork, whose Material is a
          // different class than the one Flutter's ListTile
          // looks up. In release builds the failed subtree
          // turned into a giant ErrorWidget blank swallowing
          // the rest of the page. ListItem is the fork-side
          // row used by every other settings item. T468: no
          // leading icon and no dense shrink — the row takes
          // the page's standard row rhythm like its neighbours.
          ListItem(
            title: Text(
              probe.hasRoot
                  ? appLocalizations.rootStatusRooted
                  : appLocalizations.rootStatusNoRoot,
            ),
            subtitle: Text(
              probe.ebpfSupported
                  ? appLocalizations.rootStatusEbpfOk
                  : appLocalizations.rootStatusEbpfNo,
            ),
          ),
        if (runMode.isRoot)
          _guideRow(context, RootGuideTopicExt.forMode(runMode)),
      ],
    );
  }
}

class RootDaemonWatchItem extends ConsumerWidget {
  const RootDaemonWatchItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      appSettingProvider.select((state) => state.rootDaemonWatch),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          title: Text(appLocalizations.rootDaemonWatch),
          subtitle: Text(appLocalizations.rootDaemonWatchDesc),
          delegate: SwitchDelegate(
            value: enabled,
            onChanged: (value) {
              ref
                  .read(appSettingProvider.notifier)
                  .updateState((state) => state.copyWith(rootDaemonWatch: value));
            },
          ),
        ),
        _guideRow(context, RootGuideTopic.daemon),
      ],
    );
  }
}

class ZygiskEnhanceItem extends ConsumerStatefulWidget {
  const ZygiskEnhanceItem({super.key});

  @override
  ConsumerState<ZygiskEnhanceItem> createState() => _ZygiskEnhanceItemState();
}

class _ZygiskEnhanceItemState extends ConsumerState<ZygiskEnhanceItem> {
  RootProbe? _probe;

  @override
  void initState() {
    super.initState();
    _refreshProbe();
  }

  Future<void> _refreshProbe() async {
    try {
      final raw = await service_plugin.Service().rootProbe();
      if (!mounted) return;
      setState(() => _probe = parseRootProbe(raw));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(
      appSettingProvider.select((state) => state.zygiskDnsEnhance),
    );
    final probe = _probe;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItem.switchItem(
          title: Text(appLocalizations.zygiskEnhance),
          subtitle: Text(appLocalizations.zygiskEnhanceDesc),
          delegate: SwitchDelegate(
            value: enabled,
            onChanged: (value) {
              ref
                  .read(appSettingProvider.notifier)
                  .updateState((state) => state.copyWith(zygiskDnsEnhance: value));
            },
          ),
        ),
        if (probe != null)
          // T452: same bare-ListTile defect as in RunModeItem
          // above — use the fork-side ListItem row instead.
          // T468: standard row rhythm, no leading icon, no
          // dense shrink, like the run-mode status row.
          ListItem(
            title: Text(
              probe.zygiskPresent
                  ? appLocalizations.zygiskStatusOk
                  : appLocalizations.zygiskStatusMissing,
            ),
          ),
        _guideRow(context, RootGuideTopic.zygisk),
      ],
    );
  }
}
