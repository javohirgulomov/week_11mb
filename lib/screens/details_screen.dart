import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/review.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DetailsCubit(c.read<ProductApi>(), id)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) => switch (state) {
            DetailsLoading() =>
              const Center(child: CircularProgressIndicator()),
            DetailsError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<DetailsCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            DetailsLoaded(:final product) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(
                    height: 200,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final url in product.images)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Image.network(
                              url,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(product.title,
                      style: Theme.of(context).textTheme.headlineSmall),
                  Text(
                      '\$${product.price.toStringAsFixed(2)} · ★ ${product.rating.toStringAsFixed(1)}'),
                  const SizedBox(height: 8),
                  Text(product.description),
                  const SizedBox(height: 8),
                  Text(
                      'Size: ${product.dimensions.width} × ${product.dimensions.height} × ${product.dimensions.depth}'),
                  const Divider(height: 32),
                  Text('Reviews (${product.reviews.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  for (final r in product.reviews) _ReviewTile(r),
                ],
              ),
          },
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(this.review);
  final Review review;

  @override
  Widget build(BuildContext context) {
    final stars = review.rating.round().clamp(0, 5);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${'★' * stars}${'☆' * (5 - stars)}'),
      subtitle: Text(review.comment),
      trailing: Text(
          '${review.reviewerName}\n${review.date.toIso8601String().substring(0, 10)}',
          textAlign: TextAlign.right),
    );
  }
}