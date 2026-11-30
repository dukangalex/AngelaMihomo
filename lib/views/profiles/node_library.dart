import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/scan.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// T407: the node library's page. Its home today is the
/// subscription detail page (the mount is one card there);
/// everything it shows and does comes from
/// [NodeLibraryStore], which knows nothing about the mount —
/// the one-page redesign's batch two relocates the card and
/// nothing else (see node_library.dart).
class NodeLibraryView extends StatefulWidget {
  /// The subscription this page was opened from, when any.
  /// Context only (its name heads the page's subtitle); the
  /// library itself is global.
  final Profile? profile;

  const NodeLibraryView({super.key, this.profile});

  @override
  State<NodeLibraryView> createState() => _NodeLibraryViewState();
}

enum _ImportWay { clipboard, scan, image, file, paste }

class _NodeLibraryViewState extends State<NodeLibraryView> {
  @override
  void initState() {
    super.initState();
    NodeLibraryStore.load();
  }

  Future<void> _report(NodeImportReport report) async {
    if (!mounted) return;
    if (report.isEmpty) {
      globalState.showMessage(
        title: appLocalizations.nodeLibrary,
        message: TextSpan(text: appLocalizations.nodeImportNothing),
      );
      return;
    }
    await globalState.showCommonDialog(
      child: AlertDialog(
        title: Text(appLocalizations.nodeImportResultTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appLocalizations.nodeImportResultDesc(
                  report.added.length,
                  report.skipped.length,
                ),
              ),
              if (report.skipped.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final reason in report.skipped) Text('· $reason'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(appLocalizations.confirm),
          ),
        ],
      ),
    );
  }

  Future<void> _import(_ImportWay way) async {
    String? text;
    try {
      switch (way) {
        case _ImportWay.clipboard:
          final data = await Clipboard.getData(Clipboard.kTextPlain);
          text = data?.text;
        case _ImportWay.scan:
          text = await BaseNavigator.push<String>(
            context,
            ScanPage(accept: (_) => true),
          );
        case _ImportWay.image:
          final file = await picker.pickerFile(
            allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
          );
          if (file?.path == null) return;
          text = await picker.decodeQrTextFromImage(file!.path!);
        case _ImportWay.file:
          final file = await picker.pickerFile(
            allowedExtensions: ['yaml', 'yml', 'txt', 'conf'],
          );
          if (file?.path == null) return;
          text = await File(file!.path!).readAsString();
        case _ImportWay.paste:
          text = await _askPasteText();
      }
    } catch (e) {
      if (!mounted) return;
      globalState.showMessage(
        title: appLocalizations.nodeLibrary,
        message: TextSpan(text: '$e'),
      );
      return;
    }
    if (!mounted || text == null || text.trim().isEmpty) return;
    await _report(await NodeLibraryStore.importText(text));
  }

  Future<String?> _askPasteText() async {
    final controller = TextEditingController();
    final result = await globalState.showCommonDialog<String>(
      child: AlertDialog(
        title: Text(appLocalizations.nodeImportPaste),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: InputDecoration(
            hintText: appLocalizations.nodeImportPasteHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(appLocalizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(appLocalizations.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _exportAll() async {
    final nodes = NodeLibraryStore.nodes.value;
    if (nodes.isEmpty) return;
    await picker.saveFile(
      'nodes.yaml',
      utf8.encode(
        proxiesToYamlDocument([for (final node in nodes) node.proxy]),
      ),
      allowedExtensions: ['yaml'],
    );
  }

  Future<void> _share(NodeEntry node, {required bool asUri}) async {
    if (asUri) {
      final uri = proxyToUri(node.proxy);
      if (uri == null) {
        globalState.showMessage(
          title: node.name,
          message: TextSpan(text: appLocalizations.nodeShareYamlOnly),
        );
        return;
      }
      await Clipboard.setData(ClipboardData(text: uri));
    } else {
      await Clipboard.setData(
        ClipboardData(text: proxiesToYamlDocument([node.proxy])),
      );
    }
    if (!mounted) return;
    globalState.showMessage(
      title: node.name,
      message: TextSpan(text: appLocalizations.nodeCopied),
    );
  }

  Future<void> _openEditor(NodeEntry? node) async {
    await BaseNavigator.push(
      context,
      NodeEditorPage(entry: node),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.nodeLibrary,
      actions: [
        PopupMenuButton<_ImportWay>(
          icon: const Icon(Icons.add),
          tooltip: appLocalizations.nodeImport,
          onSelected: _import,
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _ImportWay.clipboard,
              child: Text(appLocalizations.nodeImportClipboard),
            ),
            PopupMenuItem(
              value: _ImportWay.scan,
              child: Text(appLocalizations.nodeImportScan),
            ),
            PopupMenuItem(
              value: _ImportWay.image,
              child: Text(appLocalizations.nodeImportImage),
            ),
            PopupMenuItem(
              value: _ImportWay.file,
              child: Text(appLocalizations.nodeImportFile),
            ),
            PopupMenuItem(
              value: _ImportWay.paste,
              child: Text(appLocalizations.nodeImportPaste),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.file_download_outlined),
          tooltip: appLocalizations.nodeExportAll,
          onPressed: _exportAll,
        ),
      ],
      body: ValueListenableBuilder<List<NodeEntry>>(
        valueListenable: NodeLibraryStore.nodes,
        builder: (context, nodes, _) {
          if (nodes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  appLocalizations.nodeLibraryEmpty,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: nodes.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final node = nodes[index];
              final front = node.frontProxy;
              return ListItem(
                onTap: () => _openEditor(node),
                title: EmojiText(
                  node.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    node.type,
                    '${node.server}:${node.port ?? ''}',
                    if (front != null)
                      '${appLocalizations.nodeFrontProxy}: $front',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    switch (value) {
                      case 'edit':
                        await _openEditor(node);
                      case 'uri':
                        await _share(node, asUri: true);
                      case 'yaml':
                        await _share(node, asUri: false);
                      case 'delete':
                        await NodeLibraryStore.remove(node.id);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(appLocalizations.edit),
                    ),
                    PopupMenuItem(
                      value: 'uri',
                      child: Text(appLocalizations.nodeShareUri),
                    ),
                    PopupMenuItem(
                      value: 'yaml',
                      child: Text(appLocalizations.nodeShareYaml),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(appLocalizations.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// One node's editor: its name, its front-proxy designation
/// (any node or group name — the library's own nodes are
/// offered as candidates), and its definition as YAML text
/// that must parse back to a complete node before it saves.
class NodeEditorPage extends StatefulWidget {
  final NodeEntry? entry;

  const NodeEditorPage({super.key, this.entry});

  @override
  State<NodeEditorPage> createState() => _NodeEditorPageState();
}

class _NodeEditorPageState extends State<NodeEditorPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _frontController;
  late final TextEditingController _yamlController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final proxy = widget.entry?.proxy ?? const <String, dynamic>{};
    _nameController = TextEditingController(text: widget.entry?.name ?? '');
    _frontController = TextEditingController(
      text: widget.entry?.frontProxy ?? '',
    );
    _yamlController = TextEditingController(
      text: widget.entry == null ? '' : nodeToBlockYaml(proxy),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _frontController.dispose();
    _yamlController.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _parseDefinition() {
    final parsed = parseProxyText(_yamlController.text);
    if (parsed.proxies.length != 1) return null;
    final proxy = deepCopyProxy(parsed.proxies.single);
    return isValidProxyMap(proxy) ? proxy : null;
  }

  Future<void> _save() async {
    final proxy = _parseDefinition();
    final name = _nameController.text.trim();
    if (proxy == null || name.isEmpty) {
      setState(() => _error = appLocalizations.nodeInvalidDefinition);
      return;
    }
    proxy['name'] = name;
    final front = _frontController.text.trim();
    if (front.isEmpty || front == name) {
      proxy.remove('dialer-proxy');
    } else {
      proxy['dialer-proxy'] = front;
    }
    final entry = widget.entry;
    await NodeLibraryStore.upsert(
      entry?.copyWith(proxy: proxy) ??
          NodeEntry(
            id: 'manual-${DateTime.now().microsecondsSinceEpoch}',
            proxy: proxy,
            addedAt: DateTime.now(),
          ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final candidates = [
      for (final node in NodeLibraryStore.nodes.value)
        if (node.id != widget.entry?.id) node.name,
    ];
    return CommonScaffold(
      title: widget.entry == null
          ? appLocalizations.nodeAdd
          : appLocalizations.edit,
      actions: [
        IconButton(
          icon: const Icon(Icons.check),
          tooltip: appLocalizations.save,
          onPressed: _save,
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: appLocalizations.nodeName,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _frontController,
            decoration: InputDecoration(
              labelText: appLocalizations.nodeFrontProxy,
              helperText: appLocalizations.nodeFrontProxyHint,
            ),
          ),
          if (candidates.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final candidate in candidates)
                  ActionChip(
                    label: Text(candidate),
                    onPressed: () => _frontController.text = candidate,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _yamlController,
            maxLines: 14,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: InputDecoration(
              labelText: appLocalizations.nodeDefinition,
              alignLabelWithHint: true,
              errorText: _error,
            ),
          ),
          if (widget.entry != null) ...[
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () async {
                await NodeLibraryStore.remove(widget.entry!.id);
                if (context.mounted) Navigator.pop(context);
              },
              icon: Icon(
                Icons.delete_outline,
                color: context.colorScheme.error,
              ),
              label: Text(
                appLocalizations.delete,
                style: TextStyle(color: context.colorScheme.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A readable block-YAML rendering of one proxy map: the
/// identity keys first, nested values in flow style. The
/// importer parses this form back losslessly.
String nodeToBlockYaml(Map<String, dynamic> proxy) {
  const priority = ['name', 'type', 'server', 'port'];
  final keys = [
    for (final key in priority)
      if (proxy.containsKey(key)) key,
    for (final key in proxy.keys)
      if (!priority.contains(key) && key != 'dialer-proxy') key,
    if (proxy.containsKey('dialer-proxy')) 'dialer-proxy',
  ];
  final buffer = StringBuffer();
  for (final key in keys) {
    buffer.writeln('$key: ${_yamlScalar(proxy[key])}');
  }
  return buffer.toString();
}

String _yamlScalar(Object? value) {
  if (value is Map || value is List) return json.encode(value);
  if (value is String) {
    final needsQuotes =
        value.contains(':') ||
        value.contains('#') ||
        value.contains('"') ||
        value.trim() != value;
    return needsQuotes ? json.encode(value) : value;
  }
  return '$value';
}
