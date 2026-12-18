import "dart:async";
import "dart:io";
import "dart:isolate";

import "package:crypto/crypto.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_pure_utils/ente_pure_utils.dart";
import "package:ente_strings/ente_strings.dart";
import "package:flutter/material.dart";
import "package:logging/logging.dart";
import "package:photo_manager/photo_manager.dart";
import "package:photo_manager_image_provider/photo_manager_image_provider.dart";
import "package:photos/theme/ente_theme.dart";
import "package:photos/ui/components/buttons/button_widget.dart";
import "package:photos/ui/notification/toast.dart";
import "package:photos/utils/delete_file_util.dart";
import "package:photos/utils/dialog_util.dart";

const _largeFileThresholdBytes = 10 * 1024 * 1024; // 10 MB

class _LocalItem {
  const _LocalItem({
    required this.asset,
    required this.sizeBytes,
    required this.title,
    required this.path,
    required this.createDate,
  });

  final AssetEntity asset;
  final int sizeBytes;
  final String title;
  final String path;
  final DateTime createDate;
}

Future<Map<String, String>> _hashFilesInIsolate(List<String> paths) async {
  final results = <String, String>{};
  for (final path in paths) {
    try {
      final f = File(path);
      if (!f.existsSync()) continue;
      final digest = await sha256.bind(f.openRead()).first;
      results[path] = digest.toString();
    } catch (_) {}
  }
  return results;
}

bool _isScreenshot(AssetEntity asset, String title) {
  final rel = (asset.relativePath ?? '').toLowerCase();
  final name = title.toLowerCase();
  return rel.contains('screenshot') ||
      rel.contains('screen_capture') ||
      rel.contains('截屏') ||
      rel.contains('截图') ||
      name.startsWith('screenshot') ||
      name.startsWith('截屏') ||
      name.startsWith('截图');
}

class LocalCleanupPage extends StatefulWidget {
  const LocalCleanupPage({super.key});

  @override
  State<LocalCleanupPage> createState() => _LocalCleanupPageState();
}

class _LocalCleanupPageState extends State<LocalCleanupPage>
    with SingleTickerProviderStateMixin {
  static final _logger = Logger("LocalCleanupPage");
  late final TabController _tabController;

  bool _scanning = true;
  bool _deleting = false;
  int _scannedCount = 0;
  String? _error;

  List<List<_LocalItem>> _duplicateGroups = const [];
  List<_LocalItem> _largeFiles = const [];
  List<_LocalItem> _screenshots = const [];
  final Map<String, _LocalItem> _byId = {};
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    unawaited(_scan());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _scannedCount = 0;
      _error = null;
      _selectedIds.clear();
    });
    try {
      final perm = await PhotoManager.requestPermissionExtend();
      if (!perm.hasAccess) {
        if (!mounted) return;
        setState(() {
          _scanning = false;
          _error = context.strings.localCleanupNoPermission;
        });
        return;
      }

      final albums = await PhotoManager.getAssetPathList(
        onlyAll: true,
        type: RequestType.common,
      );
      if (albums.isEmpty) {
        if (!mounted) return;
        setState(() {
          _scanning = false;
          _duplicateGroups = const [];
          _largeFiles = const [];
          _screenshots = const [];
          _byId.clear();
        });
        return;
      }

      final all = albums.first;
      final total = await all.assetCountAsync;
      final sizeBuckets = <int, List<_LocalItem>>{};
      final large = <_LocalItem>[];
      final shots = <_LocalItem>[];
      final map = <String, _LocalItem>{};

      const pageSize = 100;
      for (var page = 0; page * pageSize < total; page++) {
        if (!mounted) return;
        final assets = await all.getAssetListPaged(page: page, size: pageSize);
        if (assets.isEmpty) break;
        for (final asset in assets) {
          final file = await asset.originFile ?? await asset.file;
          if (file == null) continue;
          int size;
          try {
            size = await file.length();
          } catch (_) {
            continue;
          }
          if (size <= 0) continue;
          final title = asset.title ?? file.uri.pathSegments.last;
          final item = _LocalItem(
            asset: asset,
            sizeBytes: size,
            title: title,
            path: file.path,
            createDate: asset.createDateTime,
          );
          map[asset.id] = item;
          sizeBuckets.putIfAbsent(size, () => <_LocalItem>[]).add(item);
          if (size >= _largeFileThresholdBytes) {
            large.add(item);
          }
          if (_isScreenshot(asset, title)) {
            shots.add(item);
          }
        }
        if (mounted) {
          setState(() => _scannedCount = map.length);
        }
      }

      final candidatePaths = <String>[];
      for (final bucket in sizeBuckets.values) {
        if (bucket.length > 1) {
          candidatePaths.addAll(bucket.map((e) => e.path));
        }
      }

      final dupGroups = <List<_LocalItem>>[];
      if (candidatePaths.isNotEmpty) {
        final hashes = await Isolate.run(
          () => _hashFilesInIsolate(candidatePaths),
        );
        final byHash = <String, List<_LocalItem>>{};
        for (final bucket in sizeBuckets.values) {
          if (bucket.length <= 1) continue;
          for (final item in bucket) {
            final h = hashes[item.path];
            if (h != null) {
              byHash.putIfAbsent(h, () => <_LocalItem>[]).add(item);
            }
          }
        }
        for (final group in byHash.values) {
          if (group.length > 1) {
            group.sort((a, b) => a.createDate.compareTo(b.createDate));
            dupGroups.add(group);
          }
        }
        dupGroups.sort(
          (a, b) => (b.first.sizeBytes * (b.length - 1)).compareTo(
            a.first.sizeBytes * (a.length - 1),
          ),
        );
      }

      large.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
      shots.sort((a, b) => b.createDate.compareTo(a.createDate));

      if (!mounted) return;
      setState(() {
        _byId
          ..clear()
          ..addAll(map);
        _duplicateGroups = dupGroups;
        _largeFiles = large;
        _screenshots = shots;
        _scanning = false;
      });
    } catch (e, s) {
      _logger.severe("Local cleanup scan failed", e, s);
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _error = context.strings.somethingWentWrong;
      });
    }
  }

  int get _selectedBytes {
    var total = 0;
    for (final id in _selectedIds) {
      total += _byId[id]?.sizeBytes ?? 0;
    }
    return total;
  }

  void _toggle(String id) {
    setState(() {
      if (!_selectedIds.add(id)) {
        _selectedIds.remove(id);
      }
    });
  }

  void _selectExtraDuplicates() {
    setState(() {
      for (final group in _duplicateGroups) {
        for (var i = 1; i < group.length; i++) {
          _selectedIds.add(group[i].asset.id);
        }
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty || _deleting) return;
    final l10n = context.strings;
    final count = _selectedIds.length;
    final sizeText = formatBytes(_selectedBytes);
    final choice = await showChoiceActionSheet(
      context,
      title: l10n.localCleanupDeleteConfirmTitle(count: count),
      body: l10n.localCleanupDeleteConfirmBody(size: sizeText),
      firstButtonLabel: l10n.delete,
      isCritical: true,
    );
    if (choice?.action != ButtonAction.first || !mounted) return;

    setState(() => _deleting = true);
    try {
      final result = await deleteLocalFiles(context, _selectedIds.toList());
      if (!mounted) return;
      final deleted = result.deletedIDs;
      if (deleted.isNotEmpty) {
        setState(() {
          _selectedIds.removeAll(deleted);
          for (final id in deleted) {
            _byId.remove(id);
          }
          _largeFiles =
              _largeFiles.where((e) => !deleted.contains(e.asset.id)).toList();
          _screenshots =
              _screenshots.where((e) => !deleted.contains(e.asset.id)).toList();
          _duplicateGroups = [
            for (final g in _duplicateGroups)
              if (g.where((e) => !deleted.contains(e.asset.id)).length > 1)
                g.where((e) => !deleted.contains(e.asset.id)).toList(),
          ];
        });
        showShortToast(
          context,
          l10n.localCleanupDeletedCount(count: deleted.length),
        );
      } else if (result.isFailed) {
        showShortToast(context, l10n.somethingWentWrong);
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Widget _buildTile(_LocalItem item) {
    final selected = _selectedIds.contains(item.asset.id);
    final colors = context.componentColors;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image(
          image: AssetEntityImageProvider(
            item.asset,
            isOriginal: false,
            thumbnailSize: const ThumbnailSize.square(140),
          ),
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            width: 52,
            height: 52,
            color: colors.fillLight,
            child: Icon(Icons.image_not_supported_outlined, color: colors.textLight),
          ),
        ),
      ),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.body,
      ),
      subtitle: Text(
        "${formatBytes(item.sizeBytes)} · ${item.asset.relativePath ?? ''}",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.mini.copyWith(color: colors.textLight),
      ),
      trailing: Checkbox(
        value: selected,
        onChanged: (_) => _toggle(item.asset.id),
      ),
      onTap: () => _toggle(item.asset.id),
    );
  }

  Widget _buildDuplicatesTab() {
    final l10n = context.strings;
    if (_duplicateGroups.isEmpty) {
      return Center(child: Text(l10n.localCleanupEmpty));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.localCleanupDupGroups(count: _duplicateGroups.length),
                  style: TextStyles.mini.copyWith(
                    color: context.componentColors.textLight,
                  ),
                ),
              ),
              TextButton(
                onPressed: _selectExtraDuplicates,
                child: Text(l10n.localCleanupKeepOnePerGroup),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _duplicateGroups.length,
            itemBuilder: (context, index) {
              final group = _duplicateGroups[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                    child: Text(
                      "${group.length} × ${formatBytes(group.first.sizeBytes)}",
                      style: TextStyles.bodyBold.copyWith(
                        color: context.componentColors.textLight,
                      ),
                    ),
                  ),
                  for (final item in group) _buildTile(item),
                  const Divider(height: 1),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFlatTab(List<_LocalItem> items) {
    if (items.isEmpty) {
      return Center(child: Text(context.strings.localCleanupEmpty));
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => _buildTile(items[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final colors = getEnteColorScheme(context);
    return Scaffold(
      backgroundColor: colors.backgroundColour,
      appBar: AppBar(
        title: Text(l10n.localCleanupTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: _scanning || _deleting ? null : _scan,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "${l10n.localCleanupTabDuplicates} (${_duplicateGroups.length})"),
            Tab(text: "${l10n.localCleanupTabLarge} (${_largeFiles.length})"),
            Tab(text: "${l10n.localCleanupTabScreenshots} (${_screenshots.length})"),
          ],
        ),
      ),
      body: _scanning
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.localCleanupScanning(count: _scannedCount)),
                ],
              ),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDuplicatesTab(),
                _buildFlatTab(_largeFiles),
                _buildFlatTab(_screenshots),
              ],
            ),
      bottomNavigationBar: _selectedIds.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ButtonComponent(
                  label: l10n.localCleanupDeleteButton(
                    count: _selectedIds.length,
                    size: formatBytes(_selectedBytes),
                  ),
                  variant: ButtonComponentVariant.critical,
                  isDisabled: _deleting,
                  shouldSurfaceExecutionStates: false,
                  onTap: _deleteSelected,
                ),
              ),
            ),
    );
  }
}
