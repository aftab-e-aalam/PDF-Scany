import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import '../models/pdf_file_model.dart';

class FileService {
  static const String _folderName = 'ScanyPDFs';

  static Future<Directory> getScanyDirectory() async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final Directory scanyDir = Directory('${appDir.path}/$_folderName');
    if (!await scanyDir.exists()) {
      await scanyDir.create(recursive: true);
    }
    return scanyDir;
  }

  static Future<List<File>> pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null) return [];
    return result.paths.whereType<String>().map((p) => File(p)).toList();
  }

  static Future<File?> pickSinglePdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.single.path == null) return null;
    return File(result.files.single.path!);
  }

  static Future<List<File>> pickMultiplePdfs() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result == null) return [];
    return result.paths.whereType<String>().map((p) => File(p)).toList();
  }

  static Future<File> savePdf(List<int> bytes, String fileName) async {
    final dir = await getScanyDirectory();
    final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
    final file = File('${dir.path}/$safeName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<List<PdfFileModel>> listSavedPdfs() async {
    final dir = await getScanyDirectory();
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.pdf'))
        .toList();
    final models = files.map((f) {
      final stat = f.statSync();
      return PdfFileModel(
        name: f.uri.pathSegments.last,
        path: f.path,
        sizeInBytes: stat.size,
        modifiedAt: stat.modified,
      );
    }).toList();
    models.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return models;
  }

  static Future<void> deleteFile(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  static Future<void> shareFile(String path) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }

  static Future<void> openFile(String path) async {
    await OpenFilex.open(path);
  }
}