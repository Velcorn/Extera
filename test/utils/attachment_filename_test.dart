import 'package:flutter_test/flutter_test.dart';

import 'package:extera_next/utils/attachment_filename.dart';

void main() {
  test('uses the basename from Windows and Unix attachment filenames', () {
    expect(safeAttachmentName(r'..\clips\video.mp4'), 'video.mp4');
    expect(safeAttachmentName('../clip.mp4'), 'clip.mp4');
    expect(safeAttachmentName('..'), 'attachment');
    expect(safeAttachmentName('clip\u0000.mp4'), 'clip_.mp4');
  });
}
