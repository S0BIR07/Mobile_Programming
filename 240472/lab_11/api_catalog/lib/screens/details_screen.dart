import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/details_cubit.dart';
import '../data/product_api.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetailsCubit(context.read<ProductApi>())..load(productId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) => switch (state) {
            DetailsLoading() => const Center(child: CircularProgressIndicator()),
            DetailsError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<DetailsCubit>().load(productId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            DetailsLoaded(:final product) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(
                    height: 220,
                    child: PageView.builder(
                      itemCount: product.images.isNotEmpty ? product.images.length : 1,
                      itemBuilder: (_, i) {
                        final url = product.images.isNotEmpty
                            ? product.images[i]
                            : product.thumbnail;
                        return Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 64),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
                  if (product.brand != null) ...[
                    const SizedBox(height: 4),
                    Text('Brand: ${product.brand}',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}  •  ★ ${product.rating.toStringAsFixed(1)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(product.description),
                  const SizedBox(height: 16),
                  Text(
                    'Dimensions: ${product.dimensions.width} × ${product.dimensions.height} × ${product.dimensions.depth} cm',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 32),
                  Text('Reviews (${product.reviews.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...product.reviews.map(
                    (r) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(r.reviewerName,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('★ ${r.rating}'),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(r.comment),
                            const SizedBox(height: 4),
                            Text(
                              r.date.toLocal().toString().split(' ').first,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          },
        ),
      ),
    );
  }
}