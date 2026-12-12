import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Whether photos are fetched from the network. Widget tests turn this off:
/// the test host has no image cache. A data-saver setting could later.
final networkPhotosProvider = Provider<bool>((ref) => true);

/// A photo from the network, cached on the phone. [placeholder] shows while
/// it loads and when photos are off; [error] (or [placeholder]) if it fails.
///
/// When the photo arrives it and the placeholder cross-fade over [fadeIn],
/// or swap at once for someone who has asked for less motion.
class RemotePhoto extends ConsumerWidget {
  const new({
    required this.url,
    required this.placeholder,
    super.key,
    this.error,
    this.imageBuilder,
    this.fit = BoxFit.cover,
    this.fadeIn = Motion.micro,
  });

  final String url;
  final Widget placeholder;
  final Widget? error;

  /// Allows a caption to appear with its image and never with a placeholder.
  final ImageWidgetBuilder? imageBuilder;
  final BoxFit fit;
  final Duration fadeIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url.isEmpty || !ref.watch(networkPhotosProvider)) return placeholder;
    // The placeholder fades out on top of the photo, so its fade sets how
    // soon the photo shows: the library's default for it is a full second.
    final fade = Motion.of(context, fadeIn);
    return CachedNetworkImage(
      imageUrl: url,
      imageBuilder: imageBuilder,
      fit: fit,
      fadeInDuration: fade,
      fadeInCurve: Motion.easeOut,
      fadeOutDuration: fade,
      fadeOutCurve: Motion.easeOut,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, failure) => error ?? placeholder,
    );
  }
}
