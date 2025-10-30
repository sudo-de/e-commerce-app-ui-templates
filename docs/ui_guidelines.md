# eCommerce UI Recommendations

## Featured Products
- **Hero carousel or spotlight cards**: Use a `PageView` or horizontally scrolling `ListView` with 1–3 curated items, keep height around 220–260 px. Overlay concise messaging and CTA buttons.
- **Highlight badges**: Add chips such as `New`, `Hot`, or `Limited` using your chip theme; avoid more than two badges per product.
- **Use contrast**: Darken background images with a subtle gradient (e.g., `Container` with `LinearGradient`) so headline text stays legible.
- **Performance**: Prefetch hero images with `cached_network_image`, and keep the featured list short to reduce layout thrash.

## Product Grid UX
- **Responsive layout**: Use `SliverGridDelegateWithMaxCrossAxisExtent` with 220–260 px max width to scale gracefully across phones, tablets, and desktop.
- **Consistent card structure**: Image (square, rounded corners), name (1 line), price, ratings (optional), and CTA aligned vertically with 12 px spacing.
- **Hover/press states**: On desktop, apply slight elevation or scale; on mobile, keep ripple minimal.
- **Empty/loading states**: Show shimmering placeholders or skeleton cards (`shimmer` package) and friendly messaging when no results.
- **Sort/filter visibility**: Place filter chips or `DropdownButton` above the grid with sticky positioning using a `SliverPersistentHeader`.
- **Responsive foundations**: Use Flutter’s `LayoutBuilder`, `MediaQuery`, and `Flexible` to adapt layouts to breakpoints and orientation. Avoid hard-coded widths; derive paddings and heights from available constraints and test with multiple simulators (phone/tablet, portrait/landscape).

## Product Detail Layout
- **Above the fold**: Gallery + price + CTA must be visible without scrolling on phones; use `CustomScrollView` with a pinned AppBar.
- **Media gallery**: Carousel of images with thumbnails; allow pinch-to-zoom (`PhotoView` package). Include video as an optional slide.
- **Info hierarchy**: Title → price → ratings → key badges → CTA (primary) → secondary actions (wishlist, share).
- **Details tabs**: Use segmented controls or tabs for Description, Specs, Reviews, FAQs to keep content scannable.
- **Sticky CTA**: Keep `Add to cart` accessible with a bottom bar on phones (`BottomAppBar` or `SafeArea` + `Container`).

## Category Browsing
- **Fast filters**: Use horizontally scrollable filter chips with state stored via `Provider`/`Riverpod`. Debounce network calls when possible.
- **Sticky headers**: Implement `SliverPersistentHeader` for category headers so sorting stays in reach.
- **Lazy loading**: Fetch products in batches as the user scrolls (`ScrollController` + `NotificationListener`). Show progress indicators inline.
- **Breadcrumbs**: On larger screens, display text breadcrumbs (e.g., `Home > Men > Jackets`) for quick navigation.
- **Search within category**: Provide scoped search that filters only the current category to reduce user friction.

## Media Strategy (Images vs. Video)
- **Hero assets**: High-quality images first; include optional short videos (under 20s) for premium or complex products.
- **Performance impact**: Lazy-load videos; use static poster images until the user taps play. Avoid auto-play with sound.
- **CDN optimization**: Serve WebP/AVIF where supported; request different sizes via query params to minimize payload.

## User Reviews Integration
- **Summary first**: Show average rating, total reviews, and distribution bars (e.g., 5-star breakdown) near price/CTA.
- **Review cards**: Include username, star rating, timestamp, purchase badge, and expandable text for long comments.
- **Filters**: Allow sorting (recent, helpful) and filtering by rating or media. Show filter controls in a sticky header.
- **Media gallery**: Grid of customer photos/videos with lightbox viewer; limit thumbnails to keep layout clean.
- **Empty state**: Encourage first review with a friendly CTA and show FAQs when reviews are scarce.

---
- Use theme colors (`ColorScheme`) and typography defined in `main.dart` to keep the experience cohesive.
- Prefer `CustomScrollView` with slivers for mixed content sections, ensuring smooth scrolling and sticky headers.

