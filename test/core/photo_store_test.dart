import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shop_galla/core/camera/frame_throttle.dart';
import 'package:shop_galla/core/photos/photo_store.dart';

void main() {
  test('photos are saved small with a thumbnail, upright', () async {
    final dir = await Directory.systemTemp.createTemp('photos');
    addTearDown(() => dir.delete(recursive: true));
    final store = PhotoStore(root: () async => dir);
    // A tall 2000 × 3000 shot taken with the phone on its side (EXIF 6).
    final src = img.Image(width: 3000, height: 2000)
      ..exif.imageIfd.orientation = 6;
    img.fill(src, color: img.ColorRgb8(200, 30, 30));
    final saved = await store.save(
      img.encodeJpg(src),
      now: DateTime(2026, 12, 24, 9, 5, 7),
    );
    expect(saved, isNotNull);
    expect(saved!.photo, startsWith('photos/20261224-090507-'));
    expect(saved.thumb, startsWith('photos/thumbs/'));
    final photo = img.decodeJpg(
      await (await store.file(saved.photo)).readAsBytes(),
    )!;
    final thumb = img.decodeJpg(
      await (await store.file(saved.thumb)).readAsBytes(),
    )!;
    expect((photo.width, photo.height), (1067, 1600));
    expect((thumb.width, thumb.height), (133, 200));

    // Small pictures are kept as they are.
    final small = await store.save(
      img.encodePng(img.Image(width: 640, height: 480)),
    );
    final s = img.decodeJpg(
      await (await store.file(small!.photo)).readAsBytes(),
    )!;
    expect((s.width, s.height), (640, 480));

    expect(await store.save(Uint8List.fromList([1, 2, 3])), isNull);
    await store.delete(saved);
    expect((await store.file(saved.photo)).existsSync(), isFalse);
    expect((await store.file(saved.thumb)).existsSync(), isFalse);
  });

  test('frames: at most 3 a second, dropped while busy', () async {
    var now = DateTime(2026, 12, 24, 9);
    final t = FrameThrottle(clock: () => now);
    expect(t.take(), isTrue);
    now = now.add(const Duration(milliseconds: 400));
    expect(t.take(), isFalse, reason: 'still busy: dropped, not queued');
    t.done();
    now = now.add(const Duration(milliseconds: 100));
    expect(t.take(), isTrue);
    t.done();
    now = now.add(const Duration(milliseconds: 200));
    expect(t.take(), isFalse, reason: 'only 200 ms since the last');
    now = now.add(const Duration(milliseconds: 140));
    var ran = 0;
    await t.run(() async => ran++);
    await t.run(() async => ran++);
    expect(ran, 1);
    expect(t.busy, isFalse);
  });
}
