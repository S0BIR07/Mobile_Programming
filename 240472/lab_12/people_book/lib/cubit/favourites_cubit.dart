import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    this.favourites = const [],
    this.favouriteIds = const {},
    this.query = '',
  });

  final List<Person> favourites;
  final Set<String> favouriteIds;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesState());

  final FavouritesDb _db;

  Future<void> load([String? query]) async {
    final activeQuery = query ?? state.query;
    final all = await _db.all();
    final filtered = activeQuery.trim().isEmpty
        ? all
        : await _db.search(activeQuery);

    if (isClosed) return;
    emit(FavouritesState(
      favourites: filtered,
      favouriteIds: all.map((p) => p.uuid).toSet(),
      query: activeQuery,
    ));
  }

  Future<void> toggle(Person person) async {
    if (state.favouriteIds.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> saveNote(String uuid, String? note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}