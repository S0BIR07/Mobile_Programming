import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _natCodes = ['US', 'GB', 'FR', 'DE', 'ES', 'DK', 'NL', 'AU'];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, Settings>(
      builder: (context, settings) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: (val) =>
                    context.read<SettingsCubit>().setDarkMode(val),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'People per page',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final size in [10, 20, 50])
                    ChoiceChip(
                      label: Text('$size'),
                      selected: settings.pageSize == size,
                      onSelected: (_) async {
                        await context.read<SettingsCubit>().setPageSize(size);
                        if (context.mounted) {
                          context.read<PeopleCubit>().load();
                        }
                      },
                    ),
                ],
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Nationalities (empty = all)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final code in _natCodes)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) async {
                        await context
                            .read<SettingsCubit>()
                            .toggleNationality(code);
                        if (context.mounted) {
                          context.read<PeopleCubit>().load();
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.restore),
                label: const Text('Reset settings'),
                onPressed: () async {
                  await context.read<SettingsCubit>().reset();
                  if (context.mounted) {
                    context.read<PeopleCubit>().load();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}