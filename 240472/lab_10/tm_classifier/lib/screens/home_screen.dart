import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/classification_record.dart';
import '../services/classifier.dart';
import '../services/image_sources.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.classifier,
    required this.latestRecord,
    required this.onClassified,
  });

  final Classifier classifier;
  final ClassificationRecord? latestRecord;
  final void Function(ClassificationRecord record) onClassified;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _sources = ImageSources();
  bool _busy = false;

  Future<void> _classifyBytes(Uint8List bytes, ImageSourceType source) async {
    setState(() => _busy = true);
    try {
      final sw = Stopwatch()..start();
      final predictions = widget.classifier.classify(bytes);
      sw.stop();

      final record = ClassificationRecord(
        bytes: bytes,
        predictions: predictions,
        source: source,
        elapsedMs: sw.elapsedMilliseconds,
      );
      widget.onClassified(record);

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(record: record)),
      );
    } on FormatException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Classification failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _handleCamera() async {
    try {
      final bytes = await _sources.fromCamera();
      if (bytes == null) return; // Cancelled: do nothing
      await _classifyBytes(bytes, ImageSourceType.camera);
    } catch (e) {
      _showError('Camera unavailable: $e');
    }
  }

  Future<void> _handleGallery() async {
    try {
      final bytes = await _sources.fromGallery();
      if (bytes == null) return; // Cancelled: do nothing
      await _classifyBytes(bytes, ImageSourceType.gallery);
    } catch (e) {
      _showError('Gallery error: $e');
    }
  }

  Future<void> _handleUrlPrompt() async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Download an image'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            hintText: 'https://example.com/photo.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Classify'),
          ),
        ],
      ),
    );

    if (url == null || url.trim().isEmpty) return;

    setState(() => _busy = true);
    try {
      final bytes = await _sources.fromUrl(url);
      await _classifyBytes(bytes, ImageSourceType.url);
    } on ImageSourceException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// T12 helper: verifies graceful error handling on non-image bytes
  Future<void> _testInvalidBytes() async {
    final textBytes = await rootBundle.load('assets/model/labels.txt');
    await _classifyBytes(textBytes.buffer.asUint8List(), ImageSourceType.gallery);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = widget.latestRecord;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Classifier'),
        actions: [
          IconButton(
            tooltip: 'Test invalid image bytes (T12)',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: _busy ? null : _testInvalidBytes,
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            children: [
              Text(
                'Choose an image source',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              FilledButton.icon(
                onPressed: _busy ? null : _handleCamera,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take a photo'),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              OutlinedButton.icon(
                onPressed: _busy ? null : _handleGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose from gallery'),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              OutlinedButton.icon(
                onPressed: _busy ? null : _handleUrlPrompt,
                icon: const Icon(Icons.link_rounded),
                label: const Text('Download an image'),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              Text(
                'Most recent result',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              if (latest == null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Text(
                      'No classifications yet. Pick any source above to start.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.spacingSm),
                      child: Image.memory(
                        latest.bytes,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      latest.top.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${(latest.top.confidence * 100).toStringAsFixed(1)} % · ${latest.source.label} (${latest.elapsedMs} ms)',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ResultScreen(record: latest),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_busy)
            ColoredBox(
              color: theme.colorScheme.scrim.withValues(alpha: 0.35),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}