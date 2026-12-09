import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether photos are fetched from the network. Widget tests turn this off:
/// the test host has no image cache. A data-saver setting could later.
final networkPhotosProvider = Provider<bool>((ref) => true);

/// A photo from the network, cached on the phone. [placeholder] shows while
/// it loads and when photos are off; [error] (or [placeholder]) if it fails.
class RemotePhoto extends ConsumerWidget {
  const new({
    required this.url,
    required this.placeholder,
    super.key,
    this.error,
    this.fit = BoxFit.cover,
    this.fadeIn = const Duration(milliseconds: 150),
  });

  final String url;
  final Widget placeholder;
  final Widget? error;
  final BoxFit fit;
  final Duration fadeIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url.isEmpty || !ref.watch(networkPhotosProvider)) return placeholder;
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      fadeInDuration: fadeIn,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, failure) => error ?? placeholder,
    );
  }
}
