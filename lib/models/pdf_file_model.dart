class PdfFileModel {
  final String name;
  final String path;
  final int sizeInBytes;
  final DateTime modifiedAt;

  PdfFileModel({
    required this.name,
    required this.path,
    required this.sizeInBytes,
    required this.modifiedAt,
  });

  String get sizeLabel {
    if (sizeInBytes < 1024) return '$sizeInBytes B';
    if (sizeInBytes < 1024 * 1024) return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}