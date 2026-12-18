import "dart:convert";
import "dart:io";
import "dart:isolate";
import "dart:typed_data";

import "package:ente_strings/ente_strings.dart";
import "package:exif_reader/exif_reader.dart";
import "package:flutter/widgets.dart";
import "package:flutter_image_compress/flutter_image_compress.dart";
import "package:logging/logging.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:photo_manager/photo_manager.dart";
import "package:photos/models/file/file.dart";
import "package:photos/models/file/file_type.dart";
import "package:photos/module/download/file.dart";
import "package:photos/services/ffmpeg_service.dart";
import "package:photos/ui/notification/toast.dart";
import "package:photos/utils/dialog_util.dart";

final _logger = Logger("MetadataStripper");
const _shareTempDirName = "haoke_stripped_share";

const _jpegExts = {".jpg", ".jpeg", ".jpe"};
const _pngExts = {".png"};
const _compressExts = {".heic", ".heif", ".webp"};
const _videoExts = {".mp4", ".mov", ".m4v", ".mkv", ".webm", ".3gp"};

/// Removes previously staged stripped share copies so temp storage does not grow.
Future<void> pruneStrippedShareCache() async {
  try {
    final tmp = await getTemporaryDirectory();
    final dir = Directory(p.join(tmp.path, _shareTempDirName));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  } catch (e) {
    _logger.warning("Failed to prune stripped share cache", e);
  }
}

Future<Directory> _ensureShareTempDir() async {
  final tmp = await getTemporaryDirectory();
  final dir = Directory(p.join(tmp.path, _shareTempDirName));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return dir;
}

String _safeBaseName(String raw, String fallbackExt) {
  final base = p.basenameWithoutExtension(raw).replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim();
  final ext = p.extension(raw).toLowerCase();
  final cleanBase = base.isEmpty || base == '.' || base == '..' ? 'media' : base;
  final cleanExt = ext.isNotEmpty && RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(ext) ? ext : fallbackExt;
  return '${cleanBase}_clean$cleanExt';
}

/// Strips EXIF/GPS/XMP/IPTC/comment metadata into a temporary copy and returns
/// the output file path, or `null` if the format cannot be stripped safely.
Future<String?> stripMetadataToTempFile(
  String inputPath, {
  required String displayName,
  required bool isVideo,
  String? uniquePrefix,
}) async {
  final outDir = await _ensureShareTempDir();
  final ext = p.extension(inputPath).toLowerCase().isNotEmpty
      ? p.extension(inputPath).toLowerCase()
      : p.extension(displayName).toLowerCase();
  final prefix = uniquePrefix ?? DateTime.now().microsecondsSinceEpoch.toString();

  if (isVideo || _videoExts.contains(ext)) {
    final targetExt = _videoExts.contains(ext) ? ext : ".mp4";
    final outPath = p.join(outDir.path, "${prefix}_${_safeBaseName(displayName, targetExt)}");
    final supportsFaststart = targetExt == ".mp4" || targetExt == ".mov" || targetExt == ".m4v";
    final args = <String>[
      "-y",
      "-i",
      inputPath,
      "-map_metadata",
      "-1",
      "-map",
      "0:v?",
      "-map",
      "0:a?",
      "-c",
      "copy",
      if (supportsFaststart) ...["-movflags", "+faststart"],
      outPath,
    ];
    try {
      final result = await FfmpegService.instance.start(args).completed;
      if (result.isSuccess && await File(outPath).exists()) {
        return outPath;
      }
      _logger.warning("FFmpeg metadata strip failed (${result.returnCode}): ${result.output}");
      if (await File(outPath).exists()) {
        await File(outPath).delete();
      }
    } catch (e, s) {
      _logger.warning("FFmpeg metadata strip threw", e, s);
    }
    return null;
  }

  if (_jpegExts.contains(ext)) {
    final bytes = await File(inputPath).readAsBytes();
    final hasNonNormalOrientation = await _hasNonNormalExifOrientation(bytes);
    final outPath = p.join(outDir.path, "${prefix}_${_safeBaseName(displayName, '.jpg')}");
    if (!hasNonNormalOrientation) {
      final stripped = await Isolate.run(() => _stripJpegLossless(bytes));
      if (stripped != null) {
        await File(outPath).writeAsBytes(stripped, flush: true);
        return outPath;
      }
    }
    final compressed = await FlutterImageCompress.compressAndGetFile(
      inputPath,
      outPath,
      quality: 96,
      autoCorrectionAngle: true,
      keepExif: false,
      format: CompressFormat.jpeg,
    );
    return compressed?.path;
  }

  if (_pngExts.contains(ext)) {
    final bytes = await File(inputPath).readAsBytes();
    final outPath = p.join(outDir.path, "${prefix}_${_safeBaseName(displayName, '.png')}");
    final stripped = await Isolate.run(() => _stripPngLossless(bytes));
    if (stripped != null) {
      await File(outPath).writeAsBytes(stripped, flush: true);
      return outPath;
    }
    return null;
  }

  if (_compressExts.contains(ext)) {
    final isWebp = ext == ".webp";
    final targetExt = isWebp ? ".webp" : ".jpg";
    final base = p.basenameWithoutExtension(displayName).replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim();
    final cleanBase = base.isEmpty ? 'image' : base;
    final outPath = p.join(outDir.path, "${prefix}_${cleanBase}_clean$targetExt");
    final compressed = await FlutterImageCompress.compressAndGetFile(
      inputPath,
      outPath,
      quality: 95,
      autoCorrectionAngle: true,
      keepExif: false,
      format: isWebp ? CompressFormat.webp : CompressFormat.jpeg,
    );
    return compressed?.path;
  }

  return null;
}

Future<bool> _hasNonNormalExifOrientation(Uint8List bytes) async {
  try {
    final exif = await readExifFromBytes(bytes);
    final orientation = exif.tags["Image Orientation"]?.printable ?? "";
    if (orientation.isEmpty) return false;
    final lower = orientation.toLowerCase();
    return !(lower.contains("horizontal (normal)") || lower.trim() == "1");
  } catch (_) {
    return false;
  }
}

/// Losslessly strips APP1 (EXIF/XMP), APP12, APP13 (IPTC/Photoshop), and COM
/// segments while keeping JFIF (APP0), ICC_PROFILE (APP2), Adobe (APP14),
/// quantization/Huffman tables, and entropy-coded image data intact.
Uint8List? _stripJpegLossless(Uint8List data) {
  if (data.length < 4 || data[0] != 0xFF || data[1] != 0xD8) {
    return null;
  }
  final out = BytesBuilder(copy: false);
  out.addByte(0xFF);
  out.addByte(0xD8);
  var i = 2;
  while (i < data.length) {
    if (data[i] != 0xFF) {
      return null;
    }
    while (i < data.length && data[i] == 0xFF) {
      i++;
    }
    if (i >= data.length) break;
    final marker = data[i++];
    if (marker == 0xD9) {
      out.addByte(0xFF);
      out.addByte(0xD9);
      break;
    }
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      out.addByte(0xFF);
      out.addByte(marker);
      continue;
    }
    if (i + 2 > data.length) return null;
    final segLen = (data[i] << 8) | data[i + 1];
    if (segLen < 2 || i + segLen > data.length) return null;

    if (marker == 0xDA) {
      // SOS header + entropy-coded payload through EOI (0xFFD9).
      out.addByte(0xFF);
      out.addByte(0xDA);
      out.add(Uint8List.sublistView(data, i, data.length));
      break;
    }

    var shouldDrop = false;
    if (marker == 0xE1 || marker == 0xEC || marker == 0xED || marker == 0xFE) {
      shouldDrop = true;
    } else if (marker == 0xE2) {
      // Keep ICC color profiles; drop other APP2 payloads (e.g., MPF thumbnails).
      const icc = "ICC_PROFILE\x00";
      final payloadStart = i + 2;
      if (segLen - 2 < icc.length ||
          latin1.decode(Uint8List.sublistView(data, payloadStart, payloadStart + icc.length), allowInvalid: true) !=
              icc) {
        shouldDrop = true;
      } else {
        shouldDrop = false;
      }
    } else if (marker >= 0xE3 && marker <= 0xEF && marker != 0xEE) {
      shouldDrop = true;
    }

    if (!shouldDrop) {
      out.addByte(0xFF);
      out.addByte(marker);
      out.add(Uint8List.sublistView(data, i, i + segLen));
    }
    i += segLen;
  }
  return out.takeBytes();
}

const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
const _pngDropChunks = {"eXIf", "tEXt", "zTXt", "iTXt", "tIME", "eXIF"};

Uint8List? _stripPngLossless(Uint8List data) {
  if (data.length < 8) return null;
  for (var k = 0; k < 8; k++) {
    if (data[k] != _pngSignature[k]) return null;
  }
  final out = BytesBuilder(copy: false);
  out.add(_pngSignature);
  var i = 8;
  while (i + 12 <= data.length) {
    final len = (data[i] << 24) | (data[i + 1] << 16) | (data[i + 2] << 8) | data[i + 3];
    final total = 12 + len;
    if (len < 0 || i + total > data.length) return null;
    final type = latin1.decode(Uint8List.sublistView(data, i + 4, i + 8), allowInvalid: true);
    if (!_pngDropChunks.contains(type)) {
      out.add(Uint8List.sublistView(data, i, i + total));
    }
    i += total;
    if (type == "IEND") break;
  }
  return out.takeBytes();
}

/// Saves a metadata-stripped copy of [file] into the device gallery.
Future<void> saveStrippedCopyToGallery(
  BuildContext context,
  EnteFile file,
) async {
  final l10n = context.strings;
  final dialog = createProgressDialog(
    context,
    l10n.strippingMetadata,
    isDismissible: false,
  );
  await dialog.show();
  String? tempPath;
  try {
    final source = await getFile(file, isOrigin: true) ??
        (file.isUploaded ? await getFileFromServer(file) : null);
    if (source == null) {
      await dialog.hide();
      if (context.mounted) {
        showShortToast(context, l10n.somethingWentWrong);
      }
      return;
    }
    final isVideo = file.fileType == FileType.video;
    final name = file.displayName;
    tempPath = await stripMetadataToTempFile(
      source.path,
      displayName: name,
      isVideo: isVideo,
    );
    if (tempPath == null) {
      await dialog.hide();
      if (context.mounted) {
        showShortToast(context, l10n.stripMetadataUnsupported);
      }
      return;
    }
    final savedTitle = p.basename(tempPath).replaceFirst(RegExp(r'^\d+_'), '');
    if (isVideo) {
      await PhotoManager.editor.saveVideo(File(tempPath), title: savedTitle);
    } else {
      await PhotoManager.editor.saveImageWithPath(tempPath, title: savedTitle);
    }
    await dialog.hide();
    if (context.mounted) {
      showShortToast(context, l10n.savedCopyWithoutMetadata);
    }
  } catch (e, s) {
    _logger.severe("Failed to save stripped copy", e, s);
    await dialog.hide();
    if (context.mounted) {
      await showGenericErrorDialog(context: context, error: e);
    }
  } finally {
    if (tempPath != null) {
      try {
        final f = File(tempPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}
