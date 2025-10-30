# Flutter Project Structure Proposal

```
lib/
  app/
    app.dart               # MaterialApp and top-level providers
    router.dart            # GoRouter / Navigator 2.0 configuration
  features/
    catalog/
      data/
        models/           # Product, Review, Category entities
        sources/          # REST/GraphQL/mocked data sources
      domain/
        repositories/     # Interfaces for data access
        use_cases/        # Business logic (e.g., FetchFeaturedProducts)
      presentation/
        pages/            # HomePage, ProductDetailPage
        widgets/          # ProductCard, ReviewList
        controllers/      # Riverpod/Bloc/ChangeNotifier controllers
    cart/
      ...
    checkout/
      ...
  shared/
    theme/                 # ThemeData, color schemes, typography
    widgets/               # Buttons, chips, empty states used across features
    utils/                 # Formatters, extensions, constants
    services/              # API client, secure storage helpers
main.dart                  # Minimal entry point (calls runApp with App())
```

## Migration Steps
1. **Create `lib/app/app.dart`**
   - Move the theme setup (`ThemeData` definitions) into a dedicated `App` widget.
   - Expose `App` with required providers (e.g., `ProviderScope`, `MultiProvider`).
2. **Split `HomeScreen` into feature modules**
   - Move data models (`Product`, `Review`) to `features/catalog/data/models/`.
   - Relocate UI widgets (cards, section headers) to `features/catalog/presentation/widgets/`.
   - Keep pages (`HomePage`, `ProductDetailPage`) inside `features/catalog/presentation/pages/`.
3. **Introduce state management**
   - Decide on Riverpod/Bloc/Provider, and create controllers in `presentation/controllers/`.
   - Replace direct `setState` calls with reactive providers/streams.
4. **Centralize network/data logic**
   - Create repository interfaces in `domain/repositories/`.
   - Implement REST/MongoDB sources in `data/sources/`.
   - Inject repositories into controllers via constructor or provider overrides.
5. **Shared resources**
   - Move theme constants into `shared/theme/`.
   - Extract formatting helpers (prices, dates) into `shared/utils/formatters.dart`.
   - Reuse shared empty-state widgets, buttons, skeleton loaders in `shared/widgets/`.
6. **Routing**
   - Configure `GoRouter` or custom `RouterDelegate` in `app/router.dart`.
   - Define routes for catalog, cart, checkout, profile, settings.
7. **Testing**
   - Add unit tests for use cases and widgets in mirrored `test/` directories.
   - Keep integration tests (`integration_test/`) aligned with major flows (browse → detail → cart → checkout).

## Benefits
- **Separation of concerns**: UI, domain logic, and data access live in isolated layers.
- **Scalability**: New features (e.g., wishlist, profile) get their own module without touching unrelated code.
- **Testability**: Repositories and use cases can be mocked easily, UI widgets stay lean.
- **Reusability**: Shared widgets/theme reduce duplication and keep the brand consistent.
- **Maintainability**: Smaller files and clear boundaries make onboarding faster and reviews simpler.

Start by moving non-UI models/utilities out of `main.dart`, then progressively modularize UI widgets. Commit after each step to keep diffs manageable.
