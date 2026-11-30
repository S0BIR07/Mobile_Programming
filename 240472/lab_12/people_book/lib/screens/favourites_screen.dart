import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  Future<void> _editNote(BuildContext context, Person person) async {
    final controller = TextEditingController(text: person.note ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Add a short note...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && context.mounted) {
      await context.read<FavouritesCubit>().saveNote(person.uuid, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Favourites (${state.favourites.length})'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search by first or last name...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (q) => context.read<FavouritesCubit>().load(q),
                ),
              ),
              Expanded(
                child: state.favourites.isEmpty
                    ? const Center(child: Text('No saved favourites'))
                    : ListView.separated(
                        itemCount: state.favourites.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final person = state.favourites[index];
                          return Dismissible(
                            key: ValueKey(person.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => context
                                .read<FavouritesCubit>()
                                .remove(person.uuid),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(person.firstName[0]),
                              ),
                              title: Text(person.fullName),
                              subtitle: Text(
                                person.note?.isNotEmpty == true
                                    ? '${person.city}, ${person.country} · Note: ${person.note}'
                                    : '${person.city}, ${person.country} · ${person.nat}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_note),
                                onPressed: () => _editNote(context, person),
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PersonDetailsScreen(person: person),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}