import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final dobStr = person.birthday.toIso8601String().split('T').first;

    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, favState) {
              final isFav = favState.favouriteIds.contains(person.uuid);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFav ? Colors.amber.shade700 : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(person),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 140,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const CircleAvatar(
                  radius: 70,
                  child: Icon(Icons.person, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            person.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(person.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Phone'),
            subtitle: Text(person.phone),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Address'),
            subtitle: Text(
              '${person.city}, ${person.country} (${person.postcode}) · ${person.nat}',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: const Text('Birthday & Age'),
            subtitle: Text('$dobStr (${person.age} years old)'),
          ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: const Text('Coordinates'),
            subtitle: Text('${person.latitude}, ${person.longitude}'),
          ),
        ],
      ),
    );
  }
}