import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/common/chain_health.dart';
import 'package:angelamihomo/common/path_score.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:angelamihomo/common/warp_relay.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/proxies_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The chain combination notice text: red (theme error
/// colour), normal size, fully wrapped — never small print
/// or grey hint text (user定版 2026-12-23: a front that does
/// not support UDP is stated in red, Bettbox-style). The
/// surrounding ListItem supplies the normal subtitle size;
/// only the colour is forced here so no subtitle tone can
/// soften it.
class ChainComboWarningText extends StatelessWidget {
  final String text;

  const ChainComboWarningText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(color: context.colorScheme.error));
  }
}

class ProfileChainPage extends ConsumerStatefulWidget {
  final Profile profile;

  const ProfileChainPage({super.key, required this.profile});

  @override
  ConsumerState<ProfileChainPage> createState() => _ProfileChainPageState();
}

class _ChainChoice {
  final ChainTargetKind kind;
  final String name;

  const _ChainChoice(this.kind, this.name);

  String get key => chainTargetKey(kind, name);
}

class _ChainProfileChoices {
  final Profile profile;
  final List<_ChainChoice> choices;
  final Map<String, dynamic>? config;

  const _ChainProfileChoices(this.profile, this.choices, [this.config]);
}

class _ProfileChainPageState extends ConsumerState<ProfileChainPage> {
  var _ready = false;
  var _loading = true;
  var _saving = false;

  String? _error;
  Map<String, _ChainProfileChoices> _byProfile = {};
  List<Profile> _profiles = const [];

  /// Choice lists survive page visits (2026-12-22: the page
  /// spun ~20s and reported a load timeout). Keyed by the
  /// profile content stamp, so an updated profile reloads.
  static final Map<String, List<_ChainChoice>> _choicesCache = {};

  static String _cacheKey(Profile profile) =>
      '${profile.id}|${profile.lastUpdateDate?.toIso8601String()}|'
      '${profile.useScriptOverride}|${profile.scriptId}|'
      '${profile.groupSwitches}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _kindLabel(ChainTargetKind kind) => switch (kind) {
    ChainTargetKind.proxy => appLocalizations.chainTargetProxy,
    ChainTargetKind.group => appLocalizations.chainTargetGroup,
  };

  String _choiceLabel(_ChainChoice choice) =>
      '${_kindLabel(choice.kind)} · ${choice.name}';

  Future<void> _load() async {
    try {
      await ProfileChainStore.instance.ensureLoaded();
      await WarpRelayStore.instance.load();
      final profiles = [...globalState.config.profiles];
      if (!profiles.any((item) => item.id == widget.profile.id)) {
        profiles.add(widget.profile);
      }
      if (!mounted) return;
      // Render at once from cache; the per-profile config
      // reads fill in behind the page instead of blocking it
      // (serial reads over every profile took ~20s and the
      // UI timeout then misreported a load failure).
      setState(() {
        _profiles = profiles;
        _byProfile = {
          for (final profile in profiles)
            profile.id: _ChainProfileChoices(
              profile,
              _choicesCache[_cacheKey(profile)] ?? const [],
            ),
        };
        _ready = true;
      });
      await Future.wait([
        for (final profile in profiles) _loadProfile(profile),
        _loadLiveGroups(),
      ]);
    } on Object catch (e) {
      commonPrint.error('profile chain load failed: $e');
      if (mounted) {
        setState(() {
          _error = failureNoticeOf(e);
          _ready = true;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadProfile(Profile profile) async {
    try {
      final raw = await globalState.getProfileConfig(
        profile.id,
        effective: true,
      );
      final choices = _choicesFromConfig(raw);
      _choicesCache[_cacheKey(profile)] = choices;
      if (!mounted) return;
      setState(() {
        _byProfile = {
          ..._byProfile,
          profile.id: _ChainProfileChoices(profile, choices, raw),
        };
      });
    } on Object catch (e) {
      // An unavailable profile remains visible as a source choice, but has
      // no targets; it is never silently replaced with another profile.
      commonPrint.warn('chain choices for ${profile.id} failed: $e');
    }
  }

  Future<void> _loadLiveGroups() async {
    final current = globalState.config.currentProfile?.id == widget.profile.id;
    if (!current || !globalState.isStart) return;
    try {
      final groups = await clashCore.getProxiesGroups();
      if (!mounted) return;
      final existing = _byProfile[widget.profile.id];
      final all = [...?existing?.choices];
      for (final group in groups) {
        for (final proxy in group.all) {
          if (!isLeafPath(proxy.type) ||
              reservedPathNames.contains(proxy.name)) {
            continue;
          }
          if (!all.any(
            (choice) =>
                choice.kind == ChainTargetKind.proxy &&
                choice.name == proxy.name,
          )) {
            all.add(_ChainChoice(ChainTargetKind.proxy, proxy.name));
          }
        }
      }
      setState(() {
        _byProfile = {
          ..._byProfile,
          widget.profile.id: _ChainProfileChoices(
            widget.profile,
            all,
            existing?.config,
          ),
        };
      });
    } on Object catch (e) {
      commonPrint.warn('chain live groups load failed: $e');
    }
  }

  // The extraction rules live in common/chain_health.dart so the chain
  // page's choice lists and the profile-card health projection read the
  // same definition of what exists in a profile.
  List<_ChainChoice> _choicesFromConfig(Map<String, dynamic> config) => [
    for (final target in chainTargetsOf(config))
      _ChainChoice(target.kind, target.name),
  ];

  Map<String, Set<String>> get _landingTargetsByProfile => {
    for (final entry in _byProfile.entries)
      entry.key: {for (final choice in entry.value.choices) choice.key},
  };

  Set<String> get _entryKeys => {
    for (final choice in _byProfile[widget.profile.id]?.choices ?? const [])
      choice.key,
  };

  /// The chain has exactly one exit (T310: the user's clarification that
  /// choice belongs in the generated landing group, not in extra exits
  /// configured here). Stored lists keep only their first entry in effect.
  ChainLanding? _exitLanding(ProfileChain chain) =>
      chain.landings.isEmpty ? null : chain.landings.first;

  String _exitProfileId(ProfileChain chain) =>
      _exitLanding(chain)?.resolvedProfileId(widget.profile.id) ??
      widget.profile.id;

  ProfileChainIssue? get _currentIssue => _loading
      ? null
      : ProfileChainStore.instance
            .of(widget.profile.id)
            .selectionIssue(
              currentProfileId: widget.profile.id,
              entryTargets: _entryKeys,
              landingTargetsByProfile: _landingTargetsByProfile,
            );

  String _comboWarningMessage(ChainComboWarning warning) => switch (warning) {
    ChainComboWarning.ipv6OnlyExitIpv6Off =>
      appLocalizations.chainWarnIpv6OnlyOff,
    // The WARP relay covers an airport ws entry automatically;
    // the notice still states in red that a Cloudflare
    // self-built front in this combination is unsupported.
    // Only a failed registration falls back to the direct
    // chain, and that fallback is stated, never silent.
    ChainComboWarning.entryTcpOnlyTransport =>
      WarpRelayStore.instance.lastError == null
          ? appLocalizations.chainWarnEntryTcpOnly
          : appLocalizations.chainWarnWarpRelayFailed,
    ChainComboWarning.cfSelfBuiltEntryWgExitUnsupported =>
      appLocalizations.chainWarnCfEntryWgUnsupported,
  };

  String _issueMessage(ProfileChainIssue issue) => switch (issue) {
    ProfileChainIssue.incomplete => appLocalizations.chainIssueIncomplete,
    ProfileChainIssue.sameNode => appLocalizations.chainIssueSameNode,
    ProfileChainIssue.otherProfileRequired =>
      appLocalizations.chainIssueOtherProfile,
    ProfileChainIssue.unavailable => appLocalizations.chainIssueUnavailable,
  };

  Future<void> _commit(ProfileChain candidate) async {
    if (_saving) return;
    final issue = candidate.selectionIssue(
      currentProfileId: widget.profile.id,
      entryTargets: _entryKeys,
      landingTargetsByProfile: _landingTargetsByProfile,
    );
    if (issue != null) {
      setState(() => _error = _issueMessage(issue));
      return;
    }
    // A deliberate chain-page action is the one manual retry
    // for a latched relay registration failure; periodic
    // applies never retry on their own.
    WarpRelayStore.instance.requestManualRetry();
    setState(() {
      _saving = true;
      _error = null;
    });
    final store = ProfileChainStore.instance;
    final previous = store.of(widget.profile.id);
    try {
      if (candidate.enabled) {
        final setup = await globalState.buildSetupParams(
          patchConfig: globalState.config.patchClashConfig,
          profile: widget.profile,
          chainOverride: candidate,
        );
        final message = await clashCore.validateConfig('', setup: setup);
        if (message.isNotEmpty) throw message;
      }
      // Do not replace the last saved choice on validation or storage failure.
      store.byProfile[widget.profile.id] = candidate;
      try {
        await store.save();
      } catch (_) {
        store.byProfile[widget.profile.id] = previous;
        rethrow;
      }
      // The saved selection changed: the profile cards' chain health
      // markers (T152) must be recomputed against it.
      ref.invalidate(chainCardHealthProvider);
      if (globalState.config.currentProfile?.id == widget.profile.id) {
        globalState.appController.applyProfileDebounce();
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = failureNoticeOf(error));
    } finally {
      // A commit may have registered the WARP relay during
      // validation; the rebuild refreshes the form/warning lines.
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Replace the single exit and commit. Any extra stored exits from
  /// the T303 multi-exit layout are dropped here: only the first exit
  /// was ever in effect under T310, and saving makes that explicit.
  void _commitLanding(ProfileChain chain, ChainLanding landing) {
    _commit(chain.copyWith(landings: [landing]));
  }

  ListItem<String> _targetItem({
    required String title,
    required ChainTargetKind selectedKind,
    required String selectedName,
    required List<_ChainChoice> choices,
    required void Function(_ChainChoice choice) onChanged,
    required String unavailableHint,
    Map<String, String> labelSuffixes = const {},
  }) {
    final keys = [for (final choice in choices) choice.key];
    final currentKey = chainTargetKey(selectedKind, selectedName);
    final valid = keys.contains(currentKey);
    final options = List<String>.unmodifiable(keys);
    final value = valid ? currentKey : (options.isEmpty ? '' : options.first);
    final labels = {
      for (final choice in choices)
        choice.key: '${_choiceLabel(choice)}${labelSuffixes[choice.key] ?? ''}',
    };
    return ListItem<String>.options(
      title: Text(title),
      subtitle: Text(
        selectedName.isEmpty
            ? appLocalizations.chainChooseTarget
            : valid
            ? _choiceLabel(_ChainChoice(selectedKind, selectedName))
            : '$selectedName · $unavailableHint',
      ),
      delegate: OptionsDelegate<String>(
        title: title,
        options: options,
        value: value,
        textBuilder: (key) => labels[key] ?? key,
        onChanged: (key) {
          if (_saving || key == null || key.isEmpty) return;
          final choice = choices.firstWhere((item) => item.key == key);
          onChanged(choice);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chain = ProfileChainStore.instance.of(widget.profile.id);
    final label = widget.profile.label ?? widget.profile.id;
    final entryChoices = _byProfile[widget.profile.id]?.choices ?? const [];
    final exitProfiles = _profiles
        .where((profile) => profile.id != widget.profile.id)
        .toList(growable: false);
    final editing = _exitLanding(chain);
    final editingProfileId = _exitProfileId(chain);
    final selectedExitProfileId =
        exitProfiles.any((profile) => profile.id == editingProfileId)
        ? editingProfileId
        : '';
    final landingProfile = selectedExitProfileId.isEmpty
        ? null
        : _byProfile[selectedExitProfileId];
    final landingChoices = landingProfile?.choices ?? const [];
    final issue = _currentIssue;
    // Same entry view the assembly judges with: profile config
    // plus library nodes bound to this profile.
    final entryConfig = {
      ...?_byProfile[widget.profile.id]?.config,
      'proxies': [
        ...?_byProfile[widget.profile.id]?.config?['proxies'] as List?,
        for (final node in globalState.config.nodes)
          if (node.activeOf(
            widget.profile.id,
            managed: widget.profile.isManaged,
          ))
            node.proxy,
      ],
    };
    // No form line until both configs are in: judging from a
    // partial view would flash 直达 before flipping to 翻译中转.
    final chainForm =
        chain.enabled &&
            editing != null &&
            _byProfile[widget.profile.id]?.config != null &&
            landingProfile?.config != null
        ? chainFormOf(
            entryConfig: entryConfig,
            entryKind: chain.entryKind,
            entry: chain.entry,
            exitConfig: landingProfile?.config,
            exitKind: editing.kind,
            exit: editing.name,
          )
        : null;
    // Same merged entry view as the form judgement above, so
    // a library-node entry warns (or not) exactly as assembly
    // will judge it.
    final comboWarnings = chain.enabled && editing != null
        ? chainComboWarnings(
            entryConfig: entryConfig,
            entryKind: chain.entryKind,
            entry: chain.entry,
            exitConfig: landingProfile?.config,
            exitKind: editing.kind,
            exit: editing.name,
            globalIpv6Enabled: globalState.config.patchClashConfig.ipv6,
          )
        : const <ChainComboWarning>[];
    return CommonScaffold(
      title: appLocalizations.chainTitle,
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : generateListView(
              generateSection(
                title: label,
                items: [
                  ListItem.switchItem(
                    title: Text(appLocalizations.chainEnable),
                    subtitle: Text(appLocalizations.chainEnableDesc),
                    trailing: const ProxiesGuideInfoButton(
                      ProxiesGuideSection.chainMediator,
                    ),
                    delegate: SwitchDelegate(
                      value: chain.enabled,
                      onChanged: _saving
                          ? null
                          : (on) => _commit(chain.copyWith(enabled: on)),
                    ),
                  ),
                  if (chainForm != null)
                    ListItem(
                      title: Text(appLocalizations.chainForm),
                      // The unsupported form is red too: the
                      // combination itself is unsupported, not
                      // a grey footnote.
                      subtitle: chainForm == ChainForm.unsupportedCfWg
                          ? ChainComboWarningText(
                              appLocalizations.chainFormUnsupported,
                            )
                          : Text(
                              chainForm == ChainForm.warpRelay
                                  ? appLocalizations.chainFormWarpRelay
                                  : appLocalizations.chainFormDirect,
                            ),
                      subtitleWrap: true,
                    ),
                  if (_error != null || issue != null)
                    ListItem(
                      title: Text(appLocalizations.chainAttention),
                      subtitle: Text(
                        _error ?? _issueMessage(issue!),
                        style: TextStyle(
                          // T460: same root as T459 — this file imports
                          // flutter/material, whose Theme.of resolves to
                          // the fallback light theme (the app runs on
                          // the material_ui fork's Theme), so the error
                          // colour was the fallback's, not the active
                          // theme's. Read it through the common
                          // extension, which resolves the fork's theme.
                          color: context.colorScheme.error,
                        ),
                      ),
                    ),
                  for (final warning in comboWarnings)
                    // A front that does not support UDP is
                    // stated in red, Bettbox-style (user定版
                    // 2026-12-23) — never buried in the grey
                    // tip row, even while the relay covers an
                    // airport entry. Tapping a failed-registration
                    // notice is the one manual retry; the
                    // definite unsupported notice has no retry,
                    // only the alternatives in its text.
                    ListItem(
                      title: Text(appLocalizations.chainAttention),
                      subtitle: ChainComboWarningText(
                        warning == ChainComboWarning.entryTcpOnlyTransport &&
                                WarpRelayStore.instance.lastError != null
                            ? '${_comboWarningMessage(warning)}\n'
                                  '${WarpRelayStore.instance.lastError}'
                            : _comboWarningMessage(warning),
                      ),
                      subtitleWrap: true,
                      onTap:
                          warning == ChainComboWarning.entryTcpOnlyTransport &&
                              WarpRelayStore.instance.lastError != null
                          ? () => _commit(chain)
                          : null,
                    ),
                  ListItem(
                    title: Text(appLocalizations.tip),
                    subtitle: Text(appLocalizations.chainExitScriptHint),
                    subtitleWrap: true,
                  ),
                  if (entryChoices.isEmpty)
                    ListItem(
                      title: Text(appLocalizations.chainNoEntry),
                      subtitle: Text(appLocalizations.chainNoEntryDesc),
                    )
                  else
                    _targetItem(
                      title: appLocalizations.chainEntry,
                      selectedKind: chain.entryKind,
                      selectedName: chain.entry,
                      choices: entryChoices,
                      unavailableHint: appLocalizations.chainNotInProfile,
                      onChanged: (choice) {
                        _commit(
                          chain.copyWith(
                            entry: choice.name,
                            entryKind: choice.kind,
                          ),
                        );
                      },
                    ),
                  if (exitProfiles.isNotEmpty)
                    ListItem<String>.options(
                      title: Text(appLocalizations.chainExitProfile),
                      subtitle: Text(
                        landingProfile?.profile.label ??
                            landingProfile?.profile.id ??
                            appLocalizations.chainChooseOtherProfile,
                      ),
                      delegate: OptionsDelegate<String>(
                        title: appLocalizations.chainExitProfile,
                        options: [
                          '',
                          for (final profile in exitProfiles) profile.id,
                        ],
                        value: selectedExitProfileId,
                        textBuilder: (id) {
                          if (id.isEmpty) {
                            return appLocalizations.chainChooseOtherProfile;
                          }
                          final profile = exitProfiles.firstWhere(
                            (item) => item.id == id,
                          );
                          return profile.label ?? profile.id;
                        },
                        onChanged: (profileId) {
                          if (_saving ||
                              profileId == null ||
                              profileId.isEmpty) {
                            return;
                          }
                          final choices =
                              _byProfile[profileId]?.choices ?? const [];
                          final current = editing;
                          final existing =
                              current != null &&
                              choices.any(
                                (choice) =>
                                    choice.kind == current.kind &&
                                    choice.name == current.name,
                              );
                          final next = existing
                              ? choices.firstWhere(
                                  (choice) =>
                                      choice.kind == current.kind &&
                                      choice.name == current.name,
                                )
                              : (choices.isEmpty ? null : choices.first);
                          if (next == null) {
                            setState(
                              () => _error = appLocalizations.chainNoExits,
                            );
                            return;
                          }
                          _commitLanding(
                            chain,
                            ChainLanding(
                              profileId: profileId,
                              kind: next.kind,
                              name: next.name,
                            ),
                          );
                        },
                      ),
                    ),
                  if (exitProfiles.isEmpty)
                    ListItem(
                      title: Text(appLocalizations.chainNoOtherProfiles),
                      subtitle: Text(appLocalizations.chainNoOtherProfilesDesc),
                    ),
                  if (landingChoices.isEmpty)
                    ListItem(
                      title: Text(appLocalizations.chainNoExitChoices),
                      subtitle: Text(appLocalizations.chainNoExitChoicesDesc),
                    )
                  else
                    _targetItem(
                      title: appLocalizations.chainExit,
                      selectedKind: editing?.kind ?? ChainTargetKind.proxy,
                      selectedName: editing?.name ?? '',
                      choices: landingChoices,
                      unavailableHint:
                          appLocalizations.chainNotInSelectedProfile,
                      onChanged: (choice) {
                        _commitLanding(
                          chain,
                          ChainLanding(
                            profileId: selectedExitProfileId,
                            kind: choice.kind,
                            name: choice.name,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
