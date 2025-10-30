import 'package:flutter/material.dart';

import '../../../catalog/data/demo_products.dart';
import '../../../catalog/data/models/product.dart';
import '../../../catalog/presentation/widgets/product_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  final List<String> _recentSearches = ['Running shoes', 'Leather bag', 'Smartwatch'];
  bool _showGrid = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _filteredProducts {
    if (_query.isEmpty) {
      return demoProducts.take(6).toList();
    }
    final q = _query.toLowerCase();
    return demoProducts
        .where((product) => product.name.toLowerCase().contains(q) || product.category.toLowerCase().contains(q))
        .toList();
  }

  void _submitQuery(String value) {
    setState(() {
      _query = value.trim();
      if (_query.isNotEmpty && !_recentSearches.contains(_query)) {
        _recentSearches.insert(0, _query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _filteredProducts;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _SearchHeaderDelegate(
              minExtent: 110,
              maxExtent: 110,
              builder: (context, shrinkOffset, overlapsContent) => Container(
                color: theme.colorScheme.background,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onSubmitted: _submitQuery,
                      decoration: InputDecoration(
                        hintText: 'Search for products',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  setState(() {
                                    _query = '';
                                    _searchController.clear();
                                  });
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('On sale'),
                            selected: false,
                            onSelected: (_) {},
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Prime picks'),
                            selected: false,
                            onSelected: (_) {},
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Newest'),
                            selected: false,
                            onSelected: (_) {},
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Price < \$150'),
                            selected: false,
                            onSelected: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_recentSearches.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent searches', style: theme.textTheme.titleMedium),
                        TextButton(
                          onPressed: () {
                            setState(() => _recentSearches.clear());
                          },
                          child: const Text('Clear all'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: _recentSearches
                          .map(
                            (term) => ActionChip(
                              label: Text(term),
                              avatar: const Icon(Icons.history, size: 18),
                              onPressed: () {
                                _searchController.text = term;
                                _submitQuery(term);
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _query.isEmpty ? 'Popular suggestions' : 'Results for "$_query"',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _showGrid = !_showGrid),
                        icon: Icon(_showGrid ? Icons.view_list_outlined : Icons.grid_view_rounded),
                        tooltip: _showGrid ? 'Show list' : 'Show grid',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_showGrid)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ProductCard(
                    product: results[index],
                    onTap: () {},
                  ),
                  childCount: results.length,
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = results[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.images.first,
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(product.name),
                    subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  );
                },
                childCount: results.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SearchHeaderDelegate({
    required this.builder,
    required this.minExtent,
    required this.maxExtent,
  });

  final double minExtent;
  final double maxExtent;
  final Widget Function(BuildContext, double, bool) builder;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return builder(context, shrinkOffset, overlapsContent);
  }

  @override
  bool shouldRebuild(covariant _SearchHeaderDelegate oldDelegate) => true;
}
