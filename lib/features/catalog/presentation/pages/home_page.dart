import 'package:flutter/material.dart';

import '../../data/demo_products.dart';
import '../../data/models/product.dart';
import '../widgets/featured_product_card.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'product_detail_page.dart';
import '../../../checkout/presentation/pages/checkout_flow_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _userName = 'Ashley';
  late final List<String> _categories;
  final TextEditingController _searchController = TextEditingController();
  final PageController _featuredController = PageController(viewportFraction: 0.88);
  String _selectedCategory = 'All';
  String _searchQuery = '';
  int _currentFeaturedPage = 0;

  List<Product> get _featuredProducts =>
      demoProducts.where((product) => product.isFeatured).toList();

  List<Product> get _filteredProducts {
    return demoProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesSearch =
          _searchQuery.isEmpty || product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _categories = [
      'All',
      ...{for (final product in demoProducts) product.category},
    ];
    _searchController.addListener(_handleSearchChanged);
    _featuredController.addListener(_handleFeaturedScroll);
  }

  void _handleSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim();
    });
  }

  void _handleFeaturedScroll() {
    final page = _featuredController.page?.round() ?? 0;
    if (page != _currentFeaturedPage) {
      setState(() => _currentFeaturedPage = page);
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchChanged);
    _featuredController.removeListener(_handleFeaturedScroll);
    _searchController.dispose();
    _featuredController.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    if (category == _selectedCategory) return;
    setState(() => _selectedCategory = category);
  }

  void _clearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPadding = width >= 1200
            ? 40.0
            : width >= 900
                ? 32.0
                : width >= 600
                    ? 20.0
                    : 16.0;
        final gridMaxExtent = width >= 1200
            ? 320.0
            : width >= 900
                ? 280.0
                : width >= 600
                    ? 250.0
                    : 220.0;
        final gridAspectRatio = width >= 1200
            ? 0.82
            : width >= 900
                ? 0.78
                : width >= 600
                    ? 0.7
                    : 0.6;

        final theme = Theme.of(context);
        final featuredProducts = _featuredProducts;
        final filteredProducts = _filteredProducts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Shop'),
            actions: [
              IconButton(
                tooltip: 'Search',
                onPressed: () {},
                icon: const Icon(Icons.search),
              ),
              IconButton(
                tooltip: 'Cart',
                onPressed: () => _openCheckout(context),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPersistentHeader(
                  pinned: false,
                  delegate: _FilterBarDelegate(
                    minExtent: 64,
                    maxExtent: 64,
                    builder: (context, shrinkOffset, overlapsContent) => Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        12,
                        horizontalPadding,
                        0,
                      ),
                      child: _FilterBar(
                        selectedSort: _selectedSort,
                        onSortChanged: _onSortChanged,
                        onOpenFilters: () => _openFilters(context),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    24,
                    horizontalPadding,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search products',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _CategoryHeaderDelegate(
                    minExtent: 72,
                    maxExtent: 72,
                    builder: (context, shrinkOffset, overlapsContent) {
                      return Container(
                        color: theme.scaffoldBackgroundColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 12,
                        ),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final selected = category == _selectedCategory;
                            final icon = _categoryIcon(category);
                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (icon != null) ...[
                                    Icon(icon, size: 18),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(category),
                                ],
                              ),
                              labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              selected: selected,
                              onSelected: (_) => _selectCategory(category),
                              showCheckmark: false,
                              selectedColor: theme.colorScheme.primary.withOpacity(0.18),
                              backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_greetingByTime()}, $_userName 👋',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Here’s what we picked for you today.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.color
                                    ?.withOpacity(0.72),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    24,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: const _PromoBanner(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    24,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _PromoCarousel(products: featuredProducts.take(6).toList()),
                  ),
                ),
                if (featuredProducts.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16,
                      horizontalPadding,
                      24,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(
                            title: 'Featured',
                            leadingIcon: Icons.auto_awesome_rounded,
                            actionLabel: 'View all',
                            onActionTap: () {},
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 240,
                            child: PageView.builder(
                              controller: _featuredController,
                              itemCount: featuredProducts.length,
                              itemBuilder: (context, index) {
                                final product = featuredProducts[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: index == featuredProducts.length - 1 ? 0 : 12,
                                  ),
                                  child: FeaturedProductCard(
                                    product: product,
                                    onTap: () => _openProduct(context, product),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              featuredProducts.length,
                              (index) {
                                final isActive = _currentFeaturedPage == index;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  height: 6,
                                  width: isActive ? 20 : 6,
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.primary.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    16,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: SectionHeader(
                      title: filteredProducts.isEmpty && _searchQuery.isNotEmpty
                          ? 'No results'
                          : 'Popular products',
                      leadingIcon: filteredProducts.isEmpty && _searchQuery.isNotEmpty
                          ? Icons.search_off_outlined
                          : Icons.trending_up_rounded,
                      actionLabel: filteredProducts.isEmpty ? null : 'Refine',
                      onActionTap: filteredProducts.isEmpty ? null : () => _openFilters(context),
                    ),
                  ),
                ),
                if (filteredProducts.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: theme.colorScheme.primary.withOpacity(0.4),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No products match your filters.',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try a different search or category.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      24,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: gridMaxExtent,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: gridAspectRatio,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = filteredProducts[index];
                          return ProductCard(
                            product: product,
                            onTap: () => _openProduct(context, product),
                          );
                        },
                        childCount: filteredProducts.length,
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    24,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _RecommendedSection(
                      products: _recommendedForUser,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openProduct(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(product: product),
      ),
    );
  }

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CheckoutFlowPage(),
      ),
    );
  }

  void _openFilters(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hook this up to a filters bottom sheet.'),
      ),
    );
  }

  String _selectedSort = 'Popular';

  void _onSortChanged(String value) {
    if (value == _selectedSort) return;
    setState(() => _selectedSort = value);
  }

  IconData? _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.apps_rounded;
      case 'shoes':
        return Icons.directions_run;
      case 'accessories':
        return Icons.watch_rounded;
      case 'watches':
        return Icons.watch_outlined;
      case 'apparel':
        return Icons.checkroom_rounded;
      case 'bags':
        return Icons.shopping_bag_outlined;
      case 'tech':
        return Icons.devices_other_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  List<Product> get _recommendedForUser {
    // Placeholder logic: prioritize featured and high-rated items.
    final sorted = List<Product>.from(demoProducts)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(6).toList();
  }

  String _greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  _CategoryHeaderDelegate({
    required this.minExtent,
    required this.maxExtent,
    required this.builder,
  });

  @override
  final double minExtent;

  @override
  final double maxExtent;

  final Widget Function(BuildContext, double, bool) builder;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return builder(context, shrinkOffset, overlapsContent);
  }

  @override
  bool shouldRebuild(covariant _CategoryHeaderDelegate oldDelegate) {
    return true;
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool showImage = width >= 360;
        final double aspect = width >= 640
            ? 16 / 6
            : width >= 480
                ? 16 / 7
                : 16 / 8.5;

        return AspectRatio(
          aspectRatio: aspect,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.12),
                  colorScheme.primary.withOpacity(0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Row(
              children: [
                Flexible(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Weekend Special',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'New arrivals just in',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: Text(
                          'Save 25% on active essentials',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Limited-time offer ends Sunday. Members earn double points on every purchase.',
                        maxLines: showImage ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Shop now'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showImage) ...[
                  const SizedBox(width: 16),
                  Flexible(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(
                        Icons.shopping_bag_rounded,
                        size: (constraints.maxHeight.clamp(80.0, 140.0)),
                        color: colorScheme.primary.withOpacity(0.25),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PromoCarousel extends StatelessWidget {
  const _PromoCarousel({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = (constraints.maxWidth / 1.8).clamp(220.0, 320.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Trending picks',
              leadingIcon: Icons.trending_up_rounded,
              actionLabel: 'View all',
              onActionTap: () {},
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: cardWidth * 0.72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: cardWidth,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withOpacity(0.08),
                            colorScheme.primary.withOpacity(0.02),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned.fill(
                            child: Image.network(
                              product.images.first,
                              fit: BoxFit.cover,
                              color: Colors.black.withOpacity(0.15),
                              colorBlendMode: BlendMode.darken,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.6),
                                  Colors.black.withOpacity(0.2),
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    product.category,
                                    style: theme.textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton.tonal(
                                  onPressed: () {},
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(0.18),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text('Shop now'),
                                      SizedBox(width: 6),
                                      Icon(Icons.arrow_forward_rounded, size: 18),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedSort,
    required this.onSortChanged,
    required this.onOpenFilters,
  });

  final String selectedSort;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorts = const ['Popular', 'Newest', 'Price ↑', 'Price ↓'];
    return Row(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: theme.colorScheme.surfaceVariant.withOpacity(0.6),
            ),
            child: DropdownButtonHideUnderline(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButton<String>(
                  value: selectedSort,
                  icon: const Icon(Icons.expand_more_rounded),
                  style: theme.textTheme.bodyMedium,
                  onChanged: (value) {
                    if (value != null) onSortChanged(value);
                  },
                  items: sorts
                      .map(
                        (sort) => DropdownMenuItem<String>(
                          value: sort,
                          child: Text(sort),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: onOpenFilters,
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Filters'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ],
    );
  }
}

class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  _FilterBarDelegate({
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
  bool shouldRebuild(covariant _FilterBarDelegate oldDelegate) => true;
}

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recommended for you',
          leadingIcon: Icons.thumb_up_alt_outlined,
          actionLabel: 'See all',
          onActionTap: () {},
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 200,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 1,
                  child: InkWell(
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Image.network(
                            product.images.first,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
