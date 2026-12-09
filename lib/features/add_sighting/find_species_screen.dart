import 'package:material_ui/material_ui.dart';

// Placeholder until the screen is built.
class FindSpeciesScreen extends StatelessWidget {
  const new({this.forSightingId, super.key});

  final String? forSightingId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('FindSpeciesScreen')));
  }
}
