import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

final _photoFileProvider = FutureProvider.autoDispose.family<File?, String>((
  ref,
  path,
) async {
  final f = await ref.watch(photoStoreProvider).file(path);
  return f.existsSync() ? f : null;
});

/// A stored bill photo's thumbnail (brief §4.2 #9: lists decode small).
class BillThumb extends ConsumerWidget {
  const BillThumb({
    super.key,
    required this.path,
    this.size = 56,
    this.radius = 10,
    this.onTap,
  });

  /// Relative path of the thumbnail (or the photo).
  final String path;
  final double size;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(_photoFileProvider(path)).value;
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Material(
        color: AppColors.separator,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: file == null
                ? const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.muted,
                  )
                : Image.file(
                    file,
                    fit: BoxFit.cover,
                    cacheWidth: px,
                    gaplessPlayback: true,
                  ),
          ),
        ),
      ),
    );
  }
}

/// The photo across the width, [height] tall; tap to zoom.
class BillPhotoBox extends ConsumerWidget {
  const BillPhotoBox({super.key, required this.path, this.height = 160});

  final String path;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(_photoFileProvider(path)).value;
    final px =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppColors.separator,
              child: file == null
                  ? const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.muted,
                    )
                  : Image.file(
                      file,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      cacheWidth: px,
                    ),
            ),
            PositionedDirectional(
              end: 10,
              bottom: 10,
              child: FilledButton.tonalIcon(
                key: const Key('photoZoomButton'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.92),
                  foregroundColor: AppColors.ink,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => showBillPhoto(context, path),
                icon: const Icon(Icons.zoom_in_rounded, size: 18),
                label: Text(context.l10n.zoom),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The full photo, pinch to zoom; loads only here (brief §4.2 #9).
Future<void> showBillPhoto(BuildContext context, String path) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _PhotoZoom(path: path),
      ),
    );

class _PhotoZoom extends ConsumerWidget {
  const _PhotoZoom({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(_photoFileProvider(path)).value;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(context.l10n.billPhoto),
      ),
      body: file == null
          ? const SizedBox.expand()
          : InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: Image.file(file, key: const Key('billPhotoFull')),
              ),
            ),
    );
  }
}
