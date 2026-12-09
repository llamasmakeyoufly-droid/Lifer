import 'package:material_ui/material_ui.dart';

// Placeholder until the screen is built.
class SightingDetailScreen extends StatelessWidget {
  const new({required this.sightingId, super.key});

  final String sightingId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('SightingDetailScreen')));
  }
}
