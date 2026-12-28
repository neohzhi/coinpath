import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:coinpath/core/utils/default_share_origin.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Single place that saves or shares generated content as a real file.
///
/// Content travels as file bytes, never as share *text*: a large ledger in an
/// Android Intent fails with TransactionTooLargeException.
class FileShareService {
  FileShareService._();

  // A second export while the system screen is still opening would fail.
  static bool _exporting = false;

  /// Removes stale temporary Coinpath export files written by share_plus.
  static Future<void> cleanupStaleExports() async {
    if (kIsWeb) return;
    try {
      final dir = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}share_plus',
      );
      if (!await dir.exists()) return;
      final cutoff = DateTime.now().subtract(const Duration(hours: 1));
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty
            ? ''
            : entity.uri.pathSegments.last;
        if (!name.startsWith('Coinpath_')) continue;
        final modified = (await entity.stat()).modified;
        if (modified.isBefore(cutoff)) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    } catch (e) {
      developer.log('Coinpath: export cleanup failed: $e', name: 'coinpath');
    }
  }

  static Future<void> _share(
    String fileName,
    Uint8List bytes,
    String mimeType,
  ) {
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        subject: fileName,
        sharePositionOrigin: defaultShareOrigin(),
      ),
    );
  }

  /// [exportFile] for UTF-8 text such as CSV or JSON.
  static Future<void> exportTextFile(
    BuildContext context, {
    required String fileName,
    required String content,
    required String mimeType,
    String? title,
  }) => exportFile(
    context,
    fileName: fileName,
    bytes: utf8.encode(content),
    mimeType: mimeType,
    title: title,
  );

  /// Asks "Save to this device" or "Share", then does it. Reports the outcome
  /// in a snackbar, so callers just await this.
  static Future<void> exportFile(
    BuildContext context, {
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? title,
  }) async {
    if (_exporting) return;
    _exporting = true;
    try {
      await _chooseAndExport(
        context,
        fileName,
        bytes,
        mimeType,
        title ?? context.l10n.exportTitleDefault,
      );
    } finally {
      _exporting = false;
    }
  }

  static Future<void> _chooseAndExport(
    BuildContext context,
    String fileName,
    Uint8List bytes,
    String mimeType,
    String title,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showModalBottomSheet<_ExportChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final sheetL10n = ctx.l10n;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(ctx).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.save_alt_rounded),
                  title: Text(sheetL10n.exportSaveDevice),
                  onTap: () => Navigator.pop(ctx, _ExportChoice.save),
                ),
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: Text(sheetL10n.exportShare),
                  onTap: () => Navigator.pop(ctx, _ExportChoice.share),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (choice == null) return;

    try {
      if (choice == _ExportChoice.save) {
        final saved = await FilePicker.saveFile(
          fileName: fileName,
          bytes: bytes,
          mimeType: mimeType,
          dialogTitle: title,
        );
        if (saved != null) {
          showNotice(
            messenger,
            l10n.exportSavedNotice(fileName),
            kind: NoticeKind.success,
          );
        }
      } else {
        await _share(fileName, bytes, mimeType);
      }
    } catch (e, st) {
      developer.log(
        'Coinpath: export failed: $e',
        name: 'coinpath',
        stackTrace: st,
      );
      showNotice(messenger, l10n.exportFailedNotice, kind: NoticeKind.error);
    }
  }
}

enum _ExportChoice { save, share }
