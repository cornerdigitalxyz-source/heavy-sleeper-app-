import 'package:alarm_engine/alarm_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Minimal harness that prints capabilities and reliability checks.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  String _text = 'Loading...';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    const engine = AlarmEngine();
    final caps = await engine.getCapabilities();
    final checks = await engine.getReliabilityChecks();
    setState(() {
      _text = [
        '${caps.platform} ${caps.osVersion} ${caps.manufacturer} ${caps.model}',
        for (final c in checks) '${c.id}: ${c.state.name} ${c.detail ?? ''}',
      ].join('\n');
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('alarm_engine example')),
      body: Padding(padding: const EdgeInsets.all(16), child: Text(_text)),
    ),
  );
}
