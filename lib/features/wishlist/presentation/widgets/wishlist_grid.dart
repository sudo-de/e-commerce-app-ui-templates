import 'package:flutter/material.dart';

import '../../../catalog/data/models/product.dart';

class WishlistGrid extends StatelessWidget {
  const WishlistGrid({
    super.key,
    required this.items,
    this.onMoveToCart,
    this.onRemove,
  });

  final List<Product> items;
  final void Function(Product product)? onMoveToCart;
  final void Function(Product product)? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int crossAxisCount = width >= 900
            ? 4
            : width >= 600
                ? 3
                : 2;
        final double spacing = 16;
        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: 0.68,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final product = items[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              elevation: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Image.network(
                      product.images.first,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: theme.colorScheme.primary.withOpacity(0.08),
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        alignment: Alignment.center,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onMoveToCart == null
                                    ? null
                                    : () => onMoveToCart!(product),
                                child: const Text('Move to cart'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: onRemove == null
                                  ? null
                                  : () => onRemove!(product),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Remove',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
