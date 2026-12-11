import 'package:path/path.dart' as p;

String safeAttachmentName(String originalName) {
  final basename = p
      .basename(
        originalName
            .replaceAll(r'\', '/')
            .replaceAll(RegExp(r'[\x00-\x1f]'), '_'),
      )
      .trim();
  return switch (basename) {
    '' || '.' || '..' || '/' => 'attachment',
    _ => basename,
  };
}
