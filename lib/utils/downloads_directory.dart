import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:extera_next/config/app_config.dart';
import 'package:extera_next/utils/platform_infos.dart';

String getDownloadsDirectory() {
  final String baseDirectory;
  if (PlatformInfos.isAndroid) {
    baseDirectory = '/sdcard/Download';
  } else if (PlatformInfos.isLinux) {
    baseDirectory = "${Platform.environment['HOME']}/Downloads";
  } else if (PlatformInfos.isWindows) {
    baseDirectory = "${Platform.environment['USERPROFILE']}\\Downloads";
  } else {
    return '';
  }

  final directory = p.join(baseDirectory, AppConfig.applicationName);
  final legacyDirectory = p.join(baseDirectory, 'Extera');
  if (directory != legacyDirectory &&
      !Directory(directory).existsSync() &&
      Directory(legacyDirectory).existsSync()) {
    return legacyDirectory;
  }
  return directory;
}
