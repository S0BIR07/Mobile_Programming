# Lab 11 Notes

## Part 1 Questions
1. **Field types in `product.json`:**
   - **Number:** `price` (`9.99`) or `id` (`1`)
   - **List of strings:** `tags` (`["beauty", "mascara"]`) or `images`
   - **Nested object:** `dimensions` (`{"width": ..., "height": ..., "depth": ...}`)
   - **List of objects:** `reviews` (`[{"rating": 3, "comment": "...", ...}, ...]`)
2. **`/products/0` response:** Returns HTTP status `404` with body `{"message":"Product with id '0' not found"}`.

## Part 2 Questions
1. **`json['price'] as double` when server sends `10`:** Dart decodes `10` without a decimal point as an `int`. Casting `int as double` throws a `TypeError` (`type 'int' is not a subtype of type 'double' in type cast`) at **runtime** because `json` is `Map<String, dynamic>`, bypassing static compile-time checks.
2. **Why test `fromJson` with a saved file instead of live requests:** Saved fixtures make tests fast, deterministic, and offline-capable. Live APIs can change data, rate-limit, or go down, causing false test failures unrelated to parsing logic.

## Part 4 Questions
1. **Leaving the screen mid-request without `isClosed`:** When the screen pops, `BlocProvider` closes the Cubit. Calling `emit()` on a closed Cubit throws a `StateError: Cannot emit new states after calling close`.
2. **Why `isA<...>()` is used instead of `ProductsLoaded([...])`:** By default, Dart classes use reference equality (`identical`), so two distinct `ProductsLoaded` instances with identical lists are not equal. To compare by value, override `operator ==` and `hashCode` (or extend `Equatable` from `package:equatable`).

## Part 5 Observation (T15)
- With `delay: 3000`, submitting `"phone"` and immediately submitting `"laptop"` cancels the in-flight `"phone"` handler via `restartable()`. Only `"laptop"` results appear on screen; `"phone"` results never overwrite them.

## Checkpoint Questions
1. **Trace a product from HTTP response to screen:**
   - `String` (`response.body` in `lib/data/product_api.dart`)
   - `Map<String, dynamic>` (`jsonDecode` in `lib/data/product_api.dart`)
   - `ProductPage` / `Product` (`ProductPage.fromJson` -> `Product.fromJson` in `lib/models/product_page.dart` and `lib/models/product.dart`)
   - `ProductsLoaded` state (`ProductsCubit` in `lib/cubit/products_cubit.dart`)
   - `ProductTile` widget (`ProductsScreen` `BlocBuilder` in `lib/screens/products_screen.dart` -> `lib/widgets/product_tile.dart`)
2. **Errors `getProducts` can meet and what the user sees:**
   - Non-200 HTTP status (`404`, `500`), `TimeoutException` (>10s), `http.ClientException` (no network), and `FormatException` (invalid JSON) are all caught in `ProductApi._get` and converted into an `ApiException`. `ProductsCubit` catches `ApiException` and emits `ProductsError(message)`, showing the error text and a **Retry** button on screen.
3. **When to choose Cubit vs Bloc:**
   - Use **Cubit** (`ProductsCubit`) for straightforward method-driven state transitions (like `load()` and `loadMore()`) where events aren't needed.
   - Use **Bloc** (`SearchBloc`) when user interactions are event-driven and require event transformations—such as `restartable()` to cancel outdated search requests when a new query arrives.
4. **What `restartable()` does vs the default transformer:**
   - `restartable()` cancels any active event handler when a new event of the same type arrives, ignoring late emissions. With the default `concurrent()` transformer, both requests run simultaneously; if `"phone"` finishes after `"laptop"`, stale `"phone"` results overwrite `"laptop"` results.
5. **Why widgets must never call `http.get` or read a `Map` directly:**
   - **Separation of concerns & testability:** Business/network logic belongs in services and Cubits/Blocs so UI widgets stay purely declarative and can be tested independently without mocking HTTP inside widget trees.
   - **Type safety & crash prevention:** Reading raw `Map<String, dynamic>` keys in widgets spreads runtime cast errors (`TypeError` / null crashes) across the UI instead of catching and validating data once at the model boundary.