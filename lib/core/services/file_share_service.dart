import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:coinpath/core/utils/default_share_origin.dart';
import 'package:coinpath/core/widgets/app_notice.dart';

/// Single place that saves or shares generated text as a real file.
///
/// Sharing a whole backup/CSV as *text* (the previous behaviour) puts the full
/// payload in an Android Intent, which fails with TransactionTooLargeException
/// for large ledgers, and `subject` was being misused as a "file name".
class FileShareService {
  FileShareService._();

  static Future<void> shareTextFile({
    required String fileName,
    required String content,
    required String mimeType,
    String? subject,
  }) {
    final bytes = Uint8List.fromList(utf8.encode(content));
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        subject: subject ?? fileName,
        sharePositionOrigin: defaultShareOrigin(),
      ),
    );
  }

  /// Opens the system "save as" screen so the user picks where the file goes
  /// (Downloads, Drive, an SD card...). Returns false if they cancelled.
  static Future<bool> saveTextFile({
    required String fileName,
    required String content,
    required String mimeType,
    String? dialogTitle,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: dialogTitle,
    );
    return saved != null;
  }

  /// Asks "Save to this device" or "Share", then does it. Reports the outcome
  /// in a snackbar, so callers just await this.
  static Future<void> exportTextFile(
    BuildContext context, {
    required String fileName,
    required String content,
    required String mimeType,
    String title = 'Export file',
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showModalBottomSheet<_ExportChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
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
                title: const Text('Save to this device'),
                onTap: () => Navigator.pop(ctx, _ExportChoice.save),
              ),
              ListTile(
                leading: const Icon(Icons.ios_share_rounded),
                title: const Text('Share'),
                onTap: () => Navigator.pop(ctx, _ExportChoice.share),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null) return;

    try {
      if (choice == _ExportChoice.save) {
        final ok = await saveTextFile(
          fileName: fileName,
          content: content,
          mimeType: mimeType,
          dialogTitle: title,
        );
        if (ok) {
          showNotice(messenger, 'Saved $fileName', kind: NoticeKind.success);
        }
      } else {
        await shareTextFile(
          fileName: fileName,
          content: content,
          mimeType: mimeType,
        );
      }
    } catch (e) {
      showNotice(
        messenger,
        'Could not export the file: $e',
        kind: NoticeKind.error,
      );
    }
  }
}

enum _ExportChoice { save, share }
