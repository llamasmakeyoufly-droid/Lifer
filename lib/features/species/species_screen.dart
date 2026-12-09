import 'package:material_ui/material_ui.dart';

// Placeholder until the screen is built.
class SpeciesScreen extends StatelessWidget {
  const new({required this.taxonId, super.key});

  final String taxonId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('SpeciesScreen')));
  }
}
