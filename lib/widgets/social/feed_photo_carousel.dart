import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/feed_reaction.dart';
import 'feed_photo_frame.dart';

/// Fotos de una publicación. Una sola respeta su proporción (hasta 4:5); varias
/// van en carrusel 4:5. Tocar abre el visor a pantalla completa.
class FeedPhotoCarousel extends StatefulWidget {
  const FeedPhotoCarousel({super.key, required this.images, this.onDoubleTap});

  final List<FeedImage> images;
  final VoidCallback? onDoubleTap;

  @override
  State<FeedPhotoCarousel> createState() => _FeedPhotoCarouselState();
}

class _FeedPhotoCarouselState extends State<FeedPhotoCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open() => FeedPhotoViewer.open(context, widget.images, initialIndex: _index);

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();

    if (images.length == 1) {
      return GestureDetector(
        onTap: _open,
        onDoubleTap: widget.onDoubleTap,
        child: FeedPhotoFrame(child: FeedNetworkPhoto(image: images.first)),
      );
    }

    return AspectRatio(
      aspectRatio: FeedPhotoFrame.maxPortraitAspect,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => GestureDetector(
              onTap: _open,
              onDoubleTap: widget.onDoubleTap,
              child: FeedNetworkPhoto(image: images[i], expand: true),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: _CounterPill(text: '${_index + 1}/${images.length}'),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: IgnorePointer(child: _Dots(count: images.length, index: _index)),
          ),
        ],
      ),
    );
  }
}

/// Foto firmada con caché por ruta: al renovar la URL no se vuelve a descargar.
class FeedNetworkPhoto extends StatelessWidget {
  const FeedNetworkPhoto({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.expand = false,
  });

  final FeedImage image;
  final BoxFit fit;

  /// Llena el espacio dado en vez de tomar la altura de la foto.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Widget placeholder(IconData? icon) {
      final box = ColoredBox(
        color: AppColors.cardElevated,
        child: Center(
          child: icon == null
              ? null
              : Icon(icon, color: AppColors.textMuted.withValues(alpha: 0.7)),
        ),
      );
      if (expand) return box;
      return AspectRatio(aspectRatio: FeedPhotoFrame.maxPortraitAspect, child: box);
    }

    return CachedNetworkImage(
      imageUrl: image.url,
      cacheKey: image.path,
      fit: fit,
      width: double.infinity,
      height: expand ? double.infinity : null,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, __) => placeholder(null),
      errorWidget: (_, __, ___) => placeholder(Icons.broken_image_outlined),
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: i == index ? 0.95 : 0.5),
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 4)],
            ),
          ),
      ],
    );
  }
}

/// Visor a pantalla completa con zoom y deslizamiento entre fotos.
abstract final class FeedPhotoViewer {
  static Future<void> open(
    BuildContext context,
    List<FeedImage> images, {
    int initialIndex = 0,
  }) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => _FeedPhotoViewerPage(
          images: images,
          initialIndex: initialIndex,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}

class _FeedPhotoViewerPage extends StatefulWidget {
  const _FeedPhotoViewerPage({required this.images, required this.initialIndex});

  final List<FeedImage> images;
  final int initialIndex;

  @override
  State<_FeedPhotoViewerPage> createState() => _FeedPhotoViewerPageState();
}

class _FeedPhotoViewerPageState extends State<_FeedPhotoViewerPage> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: images[i].url,
                  cacheKey: images[i].path,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const SizedBox.shrink(),
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.45),
                    ),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const Spacer(),
                  if (images.length > 1)
                    _CounterPill(text: '${_index + 1}/${images.length}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
