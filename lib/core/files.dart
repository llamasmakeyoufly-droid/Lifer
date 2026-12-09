import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Moves files in and out of Lifer: out through the system share sheet (to
/// Files, Drive, email…), in through the system file picker.
abstract interface class FileGateway {
  /// Offers [contents] as a file called [name].
  Future<void> share({required String name, required String mimeType, required String contents});

  /// Lets you choose a file and returns its bytes, or null if you cancel.
  Future<List<int>?> pick({required String title});
}

/// The phone's own share sheet and file picker.
class PlatformFiles implements FileGateway {
  const new();

  @override
  Future<void> share({
    required String name,
    required String mimeType,
    required String contents,
  }) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/$name');
    await file.writeAsString(contents, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: name,
      ),
    );
  }

  @override
  Future<List<int>?> pick({required String title}) async {
    // Any type: Android greys out .json files that its picker can't classify.
    final file = await FilePicker.pickFile(dialogTitle: title);
    return file == null ? null : await file.readAsBytes();
  }
}
