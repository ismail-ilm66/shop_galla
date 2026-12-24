import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A bill photo as stored: paths are relative to the photo root, so a
/// backup restored on another phone still finds them.
class StoredPhoto {
  const StoredPhoto({required this.photo, required this.thumb});

  final String photo;
  final String thumb;

  @override
  bool operator ==(Object other) =>
      other is StoredPhoto && other.photo == photo && other.thumb == thumb;

  @override
  int get hashCode => Object.hash(photo, thumb);
}

/// The longest edge of a saved photo and of its thumbnail (brief §4.2 #8).
const photoEdge = 1600;
const thumbEdge = 200;
const photoQuality = 80;

/// Saves photos small, off the UI thread: 1600 px on the long edge at
/// JPEG 80 and a 200 px thumbnail, both in the app folder. The DB keeps
/// only the relative paths.
class PhotoStore {
  PhotoStore({Future<Directory> Function()? root})
    : _root = root ?? _defaultRoot;

  final Future<Directory> Function() _root;
  Directory? _dir;

  static Future<Directory> _defaultRoot() => getApplicationDocumentsDirectory();

  /// The folder relative paths start from.
  Future<Directory> get root async => _dir ??= await _root();

  /// The file behind a stored relative path.
  Future<File> file(String relative) async =>
      File(p.join((await root).path, relative));

  /// Resizes and saves [bytes] (any format the `image` package reads,
  /// with EXIF rotation applied). Null when the bytes are not an image.
  Future<StoredPhoto?> save(Uint8List bytes, {DateTime? now}) async {
    final dir = (await root).path;
    final t = now ?? DateTime.now();
    final stamp =
        '${t.year}${_two(t.month)}${_two(t.day)}-'
        '${_two(t.hour)}${_two(t.minute)}${_two(t.second)}-'
        '${Random().nextInt(1 << 32).toRadixString(36)}';
    final photo = p.join('photos', '$stamp.jpg');
    final thumb = p.join('photos', 'thumbs', '$stamp.jpg');
    final ok = await Isolate.run(
      () => _writeBoth(bytes, p.join(dir, photo), p.join(dir, thumb)),
    );
    return ok ? StoredPhoto(photo: photo, thumb: thumb) : null;
  }

  /// Saves a picked or captured file.
  Future<StoredPhoto?> saveFile(String path) async =>
      save(await File(path).readAsBytes());

  /// Removes both files (missing files are fine).
  Future<void> delete(StoredPhoto s) async {
    for (final rel in [s.photo, s.thumb]) {
      final f = await file(rel);
      if (f.existsSync()) await f.delete();
    }
  }
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Runs in an isolate.
bool _writeBoth(Uint8List bytes, String photoPath, String thumbPath) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    decoded = null;
  }
  if (decoded == null) return false;
  final upright = img.bakeOrientation(decoded);
  final photo = _fit(upright, photoEdge);
  final thumb = _fit(photo, thumbEdge);
  File(photoPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodeJpg(photo, quality: photoQuality));
  File(thumbPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodeJpg(thumb, quality: photoQuality));
  return true;
}

/// Scales down so the long edge is at most [edge]; never scales up.
img.Image _fit(img.Image src, int edge) {
  final long = max(src.width, src.height);
  if (long <= edge) return src;
  return src.width >= src.height
      ? img.copyResize(
          src,
          width: edge,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          src,
          height: edge,
          interpolation: img.Interpolation.average,
        );
}
