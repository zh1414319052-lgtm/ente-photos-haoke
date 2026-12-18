import "dart:io";

import "package:ente_components/ente_components.dart";
import "package:ente_components/hugeicons.dart";
import "package:ente_strings/ente_strings.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:logging/logging.dart";
import "package:path/path.dart" as p;
import "package:photos/models/file/file.dart";
import "package:photos/models/file/file_type.dart";
import "package:photos/module/download/file.dart";
import "package:photos/services/collections_service.dart";
import "package:photos/ui/notification/toast.dart";
import "package:photos/utils/dialog_util.dart";
import "package:photos/utils/metadata_stripper.dart";

final _logger = Logger("SafFolderExport");
const _channel = MethodChannel("io.ente.photos/saf_export");

enum _ExportOrganization { byYearMonth, byAlbum, flat }

class _ExportOptions {
  const _ExportOptions(this.organization, this.stripMetadata);
  final _ExportOrganization organization;
  final bool stripMetadata;
}

String _sanitizeSegment(String input, String fallback) {
  final cleaned = input
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_')
      .replaceAll('..', '_')
      .trim();
  if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
    return fallback;
  }
  return cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
}

String _mimeForPath(String path, bool isVideo) {
  final ext = p.extension(path).toLowerCase();
  return switch (ext) {
    '.jpg' || '.jpeg' || '.jpe' => 'image/jpeg',
    '.png' => 'image/png',
    '.webp' => 'image/webp',
    '.gif' => 'image/gif',
    '.heic' => 'image/heic',
    '.heif' => 'image/heif',
    '.mp4' || '.m4v' => 'video/mp4',
    '.mov' => 'video/quicktime',
    '.mkv' => 'video/x-matroska',
    '.webm' => 'video/webm',
    '.3gp' => 'video/3gpp',
    _ => isVideo ? 'video/*' : 'image/*',
  };
}

String _subDirFor(EnteFile file, _ExportOrganization org, String? albumName) {
  switch (org) {
    case _ExportOrganization.flat:
      return "";
    case _ExportOrganization.byYearMonth:
      final micros = file.creationTime ?? file.modificationTime ?? 0;
      if (micros <= 0) return "unknown-date";
      final dt = DateTime.fromMicrosecondsSinceEpoch(micros);
      final month = dt.month.toString().padLeft(2, '0');
      return "${dt.year}-$month";
    case _ExportOrganization.byAlbum:
      if (albumName != null && albumName.trim().isNotEmpty) {
        return _sanitizeSegment(albumName, "album");
      }
      if (file.collectionID != null) {
        final col = CollectionsService.instance.getCollectionByID(
          file.collectionID!,
        );
        final name = col?.displayName;
        if (name != null && name.trim().isNotEmpty) {
          return _sanitizeSegment(name, "album");
        }
      }
      if ((file.deviceFolder ?? '').trim().isNotEmpty) {
        return _sanitizeSegment(file.deviceFolder!, "album");
      }
      return "Unsorted";
  }
}

/// Prompts the user for folder export options and an Android SAF target folder,
/// then exports [files] (optionally stripping metadata) into that directory.
Future<void> showExportToFolderFlow(
  BuildContext context,
  List<EnteFile> files, {
  String? albumName,
}) async {
  if (!Platform.isAndroid || files.isEmpty) return;
  final l10n = context.strings;

  final options = await showBottomSheetComponent<_ExportOptions>(
    context: context,
    builder: (_) => const _ExportOptionsSheet(),
  );
  if (options == null || !context.mounted) return;

  String? treeUri;
  try {
    treeUri = await _channel.invokeMethod<String>("pickDirectory");
  } on PlatformException catch (e) {
    _logger.warning("SAF pickDirectory failed", e);
    if (context.mounted) {
      showShortToast(context, l10n.exportFolderFailed);
    }
    return;
  }
  if (treeUri == null || treeUri.isEmpty || !context.mounted) return;

  final total = files.length;
  final dialog = createProgressDialog(
    context,
    l10n.exportingToFolderProgress(current: 0, total: total),
    isDismissible: false,
  );
  await dialog.show();

  var exported = 0;
  var failed = 0;
  var skippedStrip = 0;

  try {
    for (var idx = 0; idx < files.length; idx++) {
      final file = files[idx];
      dialog.update(
        message: l10n.exportingToFolderProgress(current: idx + 1, total: total),
      );
      String? tempStripped;
      try {
        final local = await getFile(file, isOrigin: true) ??
            (file.isUploaded ? await getFileFromServer(file) : null);
        if (local == null) {
          failed++;
          continue;
        }
        final isVideo = file.fileType == FileType.video;
        var sourcePath = local.path;
        var displayName = _sanitizeSegment(
          file.displayName,
          "media_${idx + 1}${p.extension(local.path)}",
        );
        if (options.stripMetadata) {
          tempStripped = await stripMetadataToTempFile(
            local.path,
            displayName: displayName,
            isVideo: isVideo,
            uniquePrefix: "exp_$idx",
          );
          if (tempStripped != null) {
            sourcePath = tempStripped;
            final newExt = p.extension(tempStripped);
            final oldBase = p.basenameWithoutExtension(displayName);
            if (newExt.isNotEmpty) {
              displayName = "$oldBase$newExt";
            }
          } else {
            skippedStrip++;
          }
        }
        final subDir = _subDirFor(file, options.organization, albumName);
        final ok = await _channel.invokeMethod<bool>("exportFile", {
          "treeUri": treeUri,
          "subDir": subDir,
          "displayName": displayName,
          "mimeType": _mimeForPath(sourcePath, isVideo),
          "sourcePath": sourcePath,
        });
        if (ok == true) {
          exported++;
        } else {
          failed++;
        }
      } catch (e, s) {
        _logger.warning("Failed exporting file ${file.displayName}", e, s);
        failed++;
      } finally {
        if (tempStripped != null) {
          try {
            final f = File(tempStripped);
            if (await f.exists()) await f.delete();
          } catch (_) {}
        }
      }
    }
  } finally {
    await dialog.hide();
  }

  if (!context.mounted) return;
  if (failed == 0 && skippedStrip == 0) {
    showShortToast(context, l10n.exportedToFolderSuccess(count: exported));
  } else if (failed == 0) {
    showShortToast(
      context,
      l10n.exportedToFolderPartialStrip(
        exported: exported,
        keptOriginal: skippedStrip,
      ),
    );
  } else {
    showShortToast(
      context,
      l10n.exportedToFolderSummary(exported: exported, failed: failed),
    );
  }
}

class _ExportOptionsSheet extends StatefulWidget {
  const _ExportOptionsSheet();

  @override
  State<_ExportOptionsSheet> createState() => _ExportOptionsSheetState();
}

class _ExportOptionsSheetState extends State<_ExportOptionsSheet> {
  _ExportOrganization _org = _ExportOrganization.byYearMonth;
  bool _stripMetadata = false;

  Widget _orgOption(_ExportOrganization value, String label) {
    final selected = _org == value;
    return MenuComponent(
      title: label,
      trailing: selected
          ? Icon(Icons.check, color: context.componentColors.primary)
          : null,
      onTap: () => setState(() => _org = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    return BottomSheetComponent(
      title: l10n.exportToFolder,
      closeTooltip: l10n.close,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MenuGroupComponent(
            showDividers: true,
            items: [
              _orgOption(_ExportOrganization.byYearMonth, l10n.exportOrgByMonth),
              _orgOption(_ExportOrganization.byAlbum, l10n.exportOrgByAlbum),
              _orgOption(_ExportOrganization.flat, l10n.exportOrgFlat),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: l10n.exportStripMetadata,
            subtitle: l10n.exportStripMetadataDesc,
            subtitleMaxLines: 2,
            icon: HugeIcons.strokeRoundedShield01,
            showChevron: false,
            trailing: Switch.adaptive(
              value: _stripMetadata,
              onChanged: (v) => setState(() => _stripMetadata = v),
            ),
            onTap: () => setState(() => _stripMetadata = !_stripMetadata),
          ),
        ],
      ),
      actions: [
        ButtonComponent(
          label: l10n.chooseFolderAndExport,
          shouldSurfaceExecutionStates: false,
          onTap: () => Navigator.of(
            context,
          ).pop(_ExportOptions(_org, _stripMetadata)),
        ),
      ],
    );
  }
}
