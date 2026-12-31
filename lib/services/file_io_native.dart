import 'dart:io';

bool _isDirectoryWritable(Directory dir) {
  try {
    if (!dir.existsSync()) return false;
    final probe = File('${dir.path}/.seven_write_probe');
    probe.writeAsStringSync('ok');
    probe.deleteSync();
    return true;
  } catch (_) {
    return false;
  }
}

Future<String?> resolveStorageDirectoryPath() async {
  final projectAssetsDir = Directory('${Directory.current.path}/assets/data');
  if (_isDirectoryWritable(projectAssetsDir)) {
    return projectAssetsDir.path;
  }

  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  if (home != null && home.isNotEmpty) {
    final docsDir = Directory('$home/Documents/seven_data');
    try {
      if (!docsDir.existsSync()) {
        docsDir.createSync(recursive: true);
      }
      if (_isDirectoryWritable(docsDir)) {
        return docsDir.path;
      }
    } catch (_) {}
  }

  final tempDir = Directory('${Directory.systemTemp.path}/seven_data');
  try {
    if (!tempDir.existsSync()) {
      tempDir.createSync(recursive: true);
    }
    if (_isDirectoryWritable(tempDir)) {
      return tempDir.path;
    }
  } catch (_) {}

  return null;
}

Future<String?> readLocalFile(String dirPath, String fileName) async {
  try {
    final file = File('$dirPath/$fileName');
    if (await file.exists()) {
      return await file.readAsString();
    }
  } catch (_) {}
  return null;
}

Future<bool> writeLocalFile(
  String dirPath,
  String fileName,
  String content,
) async {
  try {
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final file = File('$dirPath/$fileName');
    await file.writeAsString(content);
    return true;
  } catch (_) {
    return false;
  }
}

Future<String?> exportFilesToDownloads(Map<String, String> files) async {
  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  Directory targetDir;
  if (home != null && home.isNotEmpty) {
    final downloads = Directory('$home/Downloads');
    if (await downloads.exists()) {
      targetDir = Directory('${downloads.path}/seven_export');
    } else {
      targetDir = Directory('$home/Documents/seven_export');
    }
  } else {
    targetDir = Directory('${Directory.systemTemp.path}/seven_export');
  }

  try {
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    for (final entry in files.entries) {
      final file = File('${targetDir.path}/${entry.key}');
      await file.writeAsString(entry.value);
    }
    return targetDir.path;
  } catch (_) {
    return null;
  }
}
