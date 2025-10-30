import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../data/models/product.dart';
import '../widgets/review_section.dart';
import '../../../../shared/widgets/bottom_cart_button.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final PageController _mediaController;
  int _currentMediaIndex = 0;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _mediaController = PageController();
    if (widget.product.videoUrl != null) {
      _videoController = VideoPlayerController.network(widget.product.videoUrl!)
        ..initialize().then((_) {
          setState(() => _isVideoInitialized = true);
        })
        ..setLooping(true);
    }
  }

  @override
  void dispose() {
    _mediaController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final orientation = media.orientation;
    final bool isWide = media.size.width >= 900;
    final double horizontalPadding = isWide ? 40 : (orientation == Orientation.portrait ? 20 : 28);
    final double galleryHeight = (media.size.height * (orientation == Orientation.portrait ? 0.52 : 0.68)).clamp(280.0, 540.0);
    final String? videoUrl = widget.product.videoUrl;
    final bool hasVideo = videoUrl != null;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              pinned: true,
              expandedHeight: galleryHeight,
              title: Text(product.name),
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.favorite_border),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _mediaController,
                      itemCount: product.images.length + (hasVideo ? 1 : 0),
                      onPageChanged: (index) {
                        setState(() {
                          _currentMediaIndex = index;
                          if (hasVideo && index != 0) {
                            _videoController?.pause();
                          }
                        });
                      },
                      itemBuilder: (context, index) {
                        if (hasVideo && index == 0) {
                          return Hero(
                            tag: 'product-${product.id}-video',
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (_isVideoInitialized)
                                  FittedBox(
                                    fit: BoxFit.cover,
                                    child: SizedBox(
                                      width: _videoController!.value.size.width,
                                      height: _videoController!.value.size.height,
                                      child: VideoPlayer(_videoController!),
                                    ),
                                  )
                                else
                                  Container(
                                    color: theme.colorScheme.primary.withOpacity(0.08),
                                    alignment: Alignment.center,
                                    child: const CircularProgressIndicator(),
                                  ),
                                Align(
                                  alignment: Alignment.center,
                                  child: Material(
                                    color: Colors.black.withOpacity(0.4),
                                    shape: const CircleBorder(),
                                    child: IconButton(
                                      iconSize: 48,
                                      color: Colors.white,
                                      icon: Icon(
                                        _videoController?.value.isPlaying == true
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                                      onPressed: () {
                                        if (!_isVideoInitialized) return;
                                        setState(() {
                                          if (_videoController!.value.isPlaying) {
                                            _videoController!.pause();
                                          } else {
                                            _videoController!.play();
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final imageIndex = hasVideo ? index - 1 : index;
                        final imageUrl = product.images[imageIndex];
                        final heroTag = imageIndex == 0
                            ? 'product-${product.id}-hero'
                            : 'product-${product.id}-media-$imageIndex';
                        return Hero(
                          tag: heroTag,
                          transitionOnUserGestures: true,
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: theme.colorScheme.primary.withOpacity(0.08),
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: theme.colorScheme.primary.withOpacity(0.08),
                              alignment: Alignment.center,
                              child: const Icon(Icons.image_not_supported_outlined),
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 24,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(product.images.length + (hasVideo ? 1 : 0), (index) {
                          final isActive = _currentMediaIndex == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: isActive ? 22 : 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontalPadding, 28, horizontalPadding, 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bool showSideBySide = constraints.maxWidth >= 720;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: showSideBySide ? 3 : 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(Icons.star, color: Colors.amber.shade400, size: 22),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${product.rating.toStringAsFixed(1)} · ${product.reviewsCount} reviews',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              flex: showSideBySide ? 2 : 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '\$${product.price.toStringAsFixed(2)}',
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text('Free shipping', style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: showSideBySide ? constraints.maxWidth * 0.5 : double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add_shopping_cart_rounded),
                            label: const Text('Add to cart'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                tabBar: TabBar(
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.textTheme.bodyMedium?.color,
                  indicatorColor: theme.colorScheme.primary,
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(text: 'Details'),
                    Tab(text: 'Reviews'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontalPadding, 24, horizontalPadding, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Description', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Text(product.description, style: theme.textTheme.bodyMedium),
                    if (product.features.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      Text('Highlights', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: product.features
                            .map((feature) => Chip(label: Text(feature)))
                            .toList(),
                      ),
                    ],
                    if (product.specs.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      Text('Specifications', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: product.specs.entries
                              .map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          entry.key,
                                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 4,
                                        child: Text(
                                          entry.value,
                                          style: theme.textTheme.bodyMedium,
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontalPadding, 24, horizontalPadding, 120),
                child: ReviewsSection(reviews: product.reviews),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomCartButton(
          label: 'Add to cart',
          onPressed: () {},
          secondaryAction: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
            label: const Text('Wishlist'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate({required this.tabBar, required this.padding});

  final TabBar tabBar;
  final EdgeInsets padding;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).colorScheme.background,
      padding: padding,
      child: Center(child: tabBar),
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar || oldDelegate.padding != padding;
  }
}
