import 'dart:convert';
import 'dart:io';

class LocalFileStorage {
  static const JsonEncoder _prettyJson = JsonEncoder.withIndent('  ');

  Future<Directory> ensureDirectory(String path) async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Map<String, dynamic>?> readJsonFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return null;

    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  }

  /// Writes via a temporary sibling file and renames atomically so sync tools
  /// like Syncthing never observe a partially-written JSON file.
  Future<void> writeJsonAtomically(
    String filePath,
    Map<String, dynamic> data,
  ) async {
    final targetFile = File(filePath);
    await ensureDirectory(targetFile.parent.path);

    final tempFile = File('$filePath.tmp');
    final encoded = '${_prettyJson.convert(data)}\n';
    await tempFile.writeAsString(encoded, flush: true);

    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await tempFile.rename(filePath);
  }

  Future<List<File>> listJsonFiles(String dirPath) async {
    final dir = Directory(dirPath);
    if (!await dir.exists()) return const [];

    final files = <File>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File) {
        final name = entity.uri.pathSegments.last;
        if (name.endsWith('.json') &&
            !name.startsWith('.') &&
            !name.contains('.sync-conflict-')) {
          files.add(entity);
        }
      }
    }

    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  Future<void> deleteFileIfExists(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
