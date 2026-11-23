import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'models/classification_record.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/model_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/classifier.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeachableMachineApp());
}

class TeachableMachineApp extends StatefulWidget {
  const TeachableMachineApp({super.key});

  @override
  State<TeachableMachineApp> createState() => _TeachableMachineAppState();
}

class _TeachableMachineAppState extends State<TeachableMachineApp> {
  Classifier? _classifier;
  bool _loading = true;
  String? _loadError;
  bool _started = false;
  int _tabIndex = 0;
  final List<ClassificationRecord> _history = [];

  @override
  void initState() {
    super.initState();
    _initClassifier();
  }

  Future<void> _initClassifier() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final classifier = await Classifier.load();
      await _runSmokeTest(classifier);
      if (!mounted) {
        classifier.close();
        return;
      }
      setState(() {
        _classifier = classifier;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError =
            'Could not load model from ${Classifier.defaultModelPath}.\nDetails: $e';
        _loading = false;
      });
    }
  }

  /// T10 Smoke test if assets/model/sample.jpg exists
  Future<void> _runSmokeTest(Classifier classifier) async {
    try {
      final data = await rootBundle.load('assets/model/sample.jpg');
      final results = classifier.classify(data.buffer.asUint8List());
      debugPrint('--- Smoke Test (sample.jpg) ---');
      for (final p in results) {
        debugPrint('${p.label}: ${(p.confidence * 100).toStringAsFixed(2)}%');
      }
    } catch (_) {
      // sample.jpg optional after smoke test
    }
  }

  void _addRecord(ClassificationRecord record) {
    setState(() {
      _history.insert(0, record);
    });
  }

  @override
  void dispose() {
    _classifier?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teach It, Ship It',
      theme: AppTheme.light(),
      home: !_started || _classifier == null
          ? WelcomeScreen(
              isLoading: _loading,
              errorMessage: _loadError,
              classifier: _classifier,
              onRetry: _initClassifier,
              onGetStarted: () => setState(() => _started = true),
            )
          : Scaffold(
              body: IndexedStack(
                index: _tabIndex,
                children: [
                  HomeScreen(
                    classifier: _classifier!,
                    latestRecord: _history.isEmpty ? null : _history.first,
                    onClassified: _addRecord,
                  ),
                  HistoryScreen(records: _history),
                  ModelScreen(classifier: _classifier!),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.history_outlined),
                    selectedIcon: Icon(Icons.history),
                    label: 'History',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.memory_outlined),
                    selectedIcon: Icon(Icons.memory),
                    label: 'Model',
                  ),
                ],
              ),
            ),
    );
  }
}