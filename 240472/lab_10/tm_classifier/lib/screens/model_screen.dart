import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../theme/app_theme.dart';

class ModelScreen extends StatelessWidget {
  const ModelScreen({super.key, required this.classifier});

  final Classifier classifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Model & Credits')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Model File'),
                  subtitle: Text(classifier.modelAssetPath),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Number of Classes'),
                  subtitle: Text('${classifier.labels.length}'),
                ),
                const Divider(height: 1),
                const ListTile(
                  title: Text('Input Tensor Size'),
                  subtitle: Text('${Classifier.inputSize} × ${Classifier.inputSize} × 3 (Float32)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Exported Labels (labels.txt)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Wrap(
                spacing: AppTheme.spacingSm,
                runSpacing: AppTheme.spacingSm,
                children: [
                  for (var i = 0; i < classifier.labels.length; i++)
                    Chip(label: Text('$i · ${classifier.labels[i]}')),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Design Credit',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          const Card(
            child: ListTile(
              leading: Icon(Icons.design_services_outlined),
              title: Text('Material 3 Mobile UI Kit'),
              subtitle: Text(
                'Adapted from Figma Community (CC BY 4.0) — see NOTES.md for link & reference frames.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}