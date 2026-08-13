import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// Result of picking a file from disk — the raw bytes are what actually get
/// uploaded to Supabase Storage, not just a filename.
class PickedFile {
  final String name;
  final Uint8List bytes;
  final int sizeBytes;

  const PickedFile({
    required this.name,
    required this.bytes,
    required this.sizeBytes,
  });
}

/// Opens the native file picker restricted to the given [extensions]
/// (e.g. `['pdf', 'doc', 'docx']`) and returns the picked file's bytes.
///
/// Returns `null` if the user cancels the picker. `withData: true` forces
/// file_picker to hand back raw bytes on every platform (including web,
/// where there is no filesystem path to read from afterwards).
Future<PickedFile?> pickFile({
  required List<String> extensions,
  int maxSizeBytes = 10 * 1024 * 1024, // 10 MB
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: extensions,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.single;
  final bytes = file.bytes;
  if (bytes == null) {
    throw Exception('Could not read the selected file. Please try again.');
  }
  if (bytes.lengthInBytes > maxSizeBytes) {
    final maxMb = (maxSizeBytes / (1024 * 1024)).toStringAsFixed(0);
    throw Exception('File is too large. Maximum size is ${maxMb}MB.');
  }
  return PickedFile(name: file.name, bytes: bytes, sizeBytes: bytes.length);
}
