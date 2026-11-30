import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../data/product_api.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchBloc(context.read<ProductApi>()),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products...',
                border: InputBorder.none,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    context.read<SearchBloc>().add(const SearchCleared());
                  },
                ),
              ),
              onSubmitted: (value) {
                context.read<SearchBloc>().add(SearchSubmitted(value));
              },
            ),
          ),
          body: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) => switch (state) {
              SearchIdle() => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Type a product name and press search'),
                    ],
                  ),
                ),
              SearchLoading() => const Center(child: CircularProgressIndicator()),
              SearchEmpty(:final query) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text('No products found for "$query"'),
                    ],
                  ),
                ),
              SearchError(:final message) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context
                              .read<SearchBloc>()
                              .add(SearchSubmitted(_controller.text)),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              SearchResults(:final products) => ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final product = products[i];
                    return ProductTile(
                      product,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DetailsScreen(productId: product.id),
                          ),
                        );
                      },
                    );
                  },
                ),
            },
          ),
        ),
      ),
    );
  }
}