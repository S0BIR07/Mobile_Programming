import 'package:flutter/material.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
  });

  final Person person;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => CircleAvatar(
            radius: 24,
            child: Text(person.firstName.isNotEmpty ? person.firstName[0] : '?'),
          ),
        ),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: IconButton(
        icon: Icon(
          isFavourite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isFavourite ? Colors.amber.shade700 : null,
        ),
        onPressed: onToggleFavourite,
      ),
    );
  }
}