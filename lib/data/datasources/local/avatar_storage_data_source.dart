import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tasky/core/errors/exceptions.dart';

class AvatarStorageDataSource {
  static const String _avatarDirectoryName = 'avatars';

  static const Set<String> _allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  @visibleForTesting
  static bool isValidFileName(String fileName) {
    if (fileName.isEmpty) return false;
    if (fileName == '.' || fileName == '..') return false;
    if (fileName != p.basename(fileName)) return false;
    return true;
  }

  Future<Directory> _getAvatarDirectory() async {
    final appDirectory = await getApplicationSupportDirectory();
    final avatarDirectory = Directory(
      p.join(appDirectory.path, _avatarDirectoryName),
    );

    if (!await avatarDirectory.exists()) {
      await avatarDirectory.create(recursive: true);
    }

    return avatarDirectory;
  }

  Future<String> saveAvatar(String sourcePath) async {
    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      throw const FileSystemException('Source image does not exist.');
    }

    final pixels = await reencodeWithoutMetadata(
      await sourceFile.readAsBytes(),
    );
    return saveAvatarBytes(pixels, '.png');
  }

  /// Longest side of a saved avatar, in pixels.
  static const int _maxSide = 512;

  /// Draws the photo again from its pixels, so location, camera model and
  /// other metadata in the original file are never stored or uploaded.
  @visibleForTesting
  static Future<Uint8List> reencodeWithoutMetadata(Uint8List source) async {
    ui.Codec? codec;
    ui.Image? image;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(source);
      codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) {
          final longest = width > height ? width : height;
          if (longest <= _maxSide) return const ui.TargetImageSize();
          // Setting one side keeps the aspect ratio.
          return width > height
              ? const ui.TargetImageSize(width: _maxSide)
              : const ui.TargetImageSize(height: _maxSide);
        },
      );
      image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw const StorageException('The photo could not be encoded.');
      }
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } on StorageException {
      rethrow;
    } catch (_) {
      throw const StorageException('The file is not a readable image.');
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }

  Future<String> saveAvatarBytes(Uint8List bytes, String extension) async {
    final avatarDirectory = await _getAvatarDirectory();
    final ext = _allowedExtensions.contains(extension.toLowerCase())
        ? extension.toLowerCase()
        : '.jpg';
    final fileName = 'avatar_${DateTime.now().microsecondsSinceEpoch}$ext';
    final filePath = p.join(avatarDirectory.path, fileName);
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<String?> resolve(String fileName) async {
    if (!isValidFileName(fileName)) return null;

    final avatarDirectory = await _getAvatarDirectory();
    final joinedPath = p.join(avatarDirectory.path, fileName);

    if (!p.isWithin(avatarDirectory.path, joinedPath)) {
      return null;
    }

    return joinedPath;
  }

  Future<String?> fileNameIfOwned(String path) async {
    if (path.isEmpty) return null;

    final file = File(path);

    if (!await file.exists()) return null;

    if (!await _isOwned(path)) return null;

    return p.basename(path);
  }

  Future<void> deleteIfOwned(String path) async {
    if (!await _isOwned(path)) return;

    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> _isOwned(String path) async {
    if (path.isEmpty) return false;

    final avatarDirectory = await _getAvatarDirectory();
    final directoryPath = await avatarDirectory.resolveSymbolicLinks();
    final filePath = await _canonicalPath(path);

    return p.isWithin(directoryPath, filePath);
  }

  Future<String> _canonicalPath(String path) async {
    final file = File(path);

    if (await file.exists()) {
      return file.resolveSymbolicLinks();
    }

    return p.canonicalize(path);
  }
}
