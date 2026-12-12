import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:lifer/app/widgets/photos.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';
import 'package:material_ui/material_ui.dart';

/// Android detail pages use the same inset plate as the latest sighting.
/// The controls stay put while photos load, fail or change. The caption
/// can wrap below the image without changing the size of the gallery.
class FieldPhotoHeader extends StatefulWidget {
  const new({required this.photos, required this.name, required this.actions, super.key});

  final List<TaxonPhotoRow> photos;
  final String name;
  final List<Widget> actions;

  @override
  State<FieldPhotoHeader> createState() => _FieldPhotoHeaderState();
}

class _FieldPhotoHeaderState extends State<FieldPhotoHeader> {
  int _page = 0;
  final _loaded = <String>{};

  String _url(TaxonPhotoRow photo) => photo.urlLarge ?? photo.urlMedium ?? photo.urlSquare ?? '';

  Widget _image(int index) {
    final url = _url(widget.photos[index]);
    return RemotePhoto(
      key: ValueKey(url),
      url: url,
      fadeIn: Motion.long,
      placeholder: const FieldLandscape(FieldScene.riverbank),
      imageBuilder: (context, provider) {
        // The gallery can preload neighbours. Only credit the current page
        // and only after its image builder has produced the first frame.
        if (!_loaded.contains(url)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _loaded.add(url)) setState(() {});
          });
        }
        return Image(image: provider, fit: BoxFit.cover, semanticLabel: 'Photo of ${widget.name}');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final current = photos.isEmpty ? null : photos[_page.clamp(0, photos.length - 1)];
    final credited = current != null && _loaded.contains(_url(current));
    return SafeArea(
      bottom: false,
      child: Measured(
        builder: (context, extra) => Padding(
          padding: EdgeInsets.fromLTRB(Insets.screen + extra, Insets.xs, Insets.screen + extra, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.sheet),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (photos.isEmpty)
                        const FieldLandscape(FieldScene.riverbank)
                      else if (photos.length == 1)
                        _image(0)
                      else
                        PageView.builder(
                          itemCount: photos.length,
                          onPageChanged: (page) => setState(() => _page = page),
                          itemBuilder: (context, index) => _image(index),
                        ),
                      PositionedDirectional(
                        top: Insets.xs,
                        start: Insets.xs,
                        end: Insets.xs,
                        child: Row(
                          children: [
                            HeaderIconButton(
                              icon: Icons.adaptive.arrow_back,
                              label: 'Back',
                              overPhoto: true,
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            ...widget.actions,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (credited)
                Row(
                  children: [
                    Expanded(child: PhotoCredit(photo: current)),
                    if (photos.length > 1)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: Insets.sm,
                          top: Insets.xxs,
                        ),
                        child: Text(
                          '${_page + 1} of ${photos.length}',
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
