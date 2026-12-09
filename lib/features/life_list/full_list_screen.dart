import 'package:material_ui/material_ui.dart';

// Placeholder until the screen is built.
class FullLifeListScreen extends StatelessWidget {
  const new({this.initialQuery = const {}, super.key});

  final Map<String, String> initialQuery;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('FullLifeListScreen')));
  }
}
