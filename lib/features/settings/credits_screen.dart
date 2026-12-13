import 'dart:async';

import 'package:lifer/app/links.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/core/config.dart';
import 'package:material_ui/material_ui.dart';

/// Where Lifer's names, photos and text come from, and under what terms.
class CreditsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Measured(
          builder: (context, extra) => ListView(
            padding: EdgeInsets.fromLTRB(
              Insets.screen + extra,
              Insets.xs,
              Insets.screen + extra,
              Insets.xl,
            ),
            children: [
              const ScreenHeader(title: 'Sources and credits'),
              const SizedBox(height: Insets.sm),
              Text(
                'Lifer is free, and built on open data and open-source software. Thank you to '
                'everyone who shares them.',
                style: text.bodyMedium?.copyWith(color: colors.ink2),
              ),
              const SizedBox(height: Insets.md),
              const _Credit(
                title: 'iNaturalist',
                body:
                    'Names in many languages, the classification, photos and species totals, '
                    'the species recorded in each place for checklists, and when in the year '
                    'they are recorded. Lifer is an independent app, not made by iNaturalist.',
                links: [
                  ('inaturalist.org', 'https://www.inaturalist.org'),
                  ('Terms of use', 'https://www.inaturalist.org/terms'),
                ],
              ),
              const _Credit(
                title: 'Photos',
                body:
                    'Every photo is shown with its author and licence: CC0, CC BY, CC BY-SA, '
                    'CC BY-NC or CC BY-NC-SA. Photos without an open licence are never shown.',
                links: [('About the licences', 'https://creativecommons.org/licenses/')],
              ),
              const _Credit(
                title: 'Wikipedia',
                body:
                    'Species descriptions, under the Creative Commons Attribution-ShareAlike '
                    '4.0 licence, each with a link to its article.',
                links: [('Licence', 'https://creativecommons.org/licenses/by-sa/4.0/')],
              ),
              const _Credit(
                title: 'Catalogue of Life',
                body:
                    'A second opinion on each species: its accepted name and identifier, '
                    'under CC BY 4.0, matched through the GBIF API.',
                links: [
                  ('catalogueoflife.org', 'https://www.catalogueoflife.org'),
                  ('gbif.org', 'https://www.gbif.org'),
                ],
              ),
              const _Credit(
                title: 'Maps of where species are recorded',
                body:
                    'Records from GBIF.org, shared there by museums, surveys and recording '
                    'schemes. The base map is © OpenMapTiles © OpenStreetMap contributors.',
                links: [
                  ('gbif.org', 'https://www.gbif.org'),
                  ('OpenMapTiles', 'https://openmaptiles.org'),
                  ('OpenStreetMap', 'https://www.openstreetmap.org/copyright'),
                ],
              ),
              const _Credit(
                title: 'Fonts',
                body:
                    'Fira Sans and Fira Sans Condensed, by Erik Spiekermann and Carrois '
                    'Apostrophe, © The Mozilla Foundation and Telefónica S.A., under the SIL '
                    'Open Font License 1.1.',
                links: [('The licence', 'https://openfontlicense.org')],
              ),
              _Credit(
                title: 'Open-source software',
                body: 'Lifer is made with Flutter and many open-source packages.',
                actions: [
                  InlineLink(
                    label: 'Their licences',
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Lifer',
                      applicationVersion: AppConfig.version,
                    ),
                  ),
                ],
              ),
              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Credit extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    this.links = const [],
    this.actions = const [],
  });

  final String title;
  final String body;

  /// (label, address) pairs, opened in the browser.
  final List<(String, String)> links;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final buttons = [
      for (final (label, url) in links)
        InlineLink(label: label, onPressed: () => unawaited(openLink(context, url))),
      ...actions,
    ];
    // Each credit opens with a rule, like an entry in a printed index.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: Insets.md),
        Semantics(header: true, child: Text(title, style: text.titleMedium)),
        const SizedBox(height: Insets.xxs),
        Text(body, style: text.bodyMedium?.copyWith(color: context.colors.ink2)),
        if (buttons.isNotEmpty)
          Wrap(spacing: Insets.lg, children: buttons)
        else
          const SizedBox(height: Insets.md),
      ],
    );
  }
}
