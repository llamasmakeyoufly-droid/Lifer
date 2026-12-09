import 'package:material_ui/material_ui.dart';

// Placeholder until the screen is built.
class LogSightingScreen extends StatelessWidget {
  const new({this.taxonId, this.unidentifiedName, this.sightingId, super.key});

  final String? taxonId;
  final String? unidentifiedName;
  final String? sightingId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('LogSightingScreen')));
  }
}
