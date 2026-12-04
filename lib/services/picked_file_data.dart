class PickedFileData {
  final String filename;
  final String mimeType;
  final String base64;
  final int sizeBytes;

  const PickedFileData({
    required this.filename,
    required this.mimeType,
    required this.base64,
    required this.sizeBytes,
  });

  Map<String, dynamic> toUploadJson() => {
        'filename': filename,
        'mimeType': mimeType,
        'base64': base64,
      };
}
