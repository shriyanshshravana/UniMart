import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/filter_criteria.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/search_bar_widget.dart';

/// Screen 10: Smart Search screen with recent, popular, categories, and live filtering.
class SmartSearchScreen extends ConsumerStatefulWidget {
  final FilterCriteria? initialFilter;

  const SmartSearchScreen({super.key, this.initialFilter});

  @override
  ConsumerState<SmartSearchScreen> createState() => _SmartSearchScreenState();
}

class _SmartSearchScreenState extends ConsumerState<SmartSearchScreen> {
  final TextEditingController _ctrl = TextEditingController();
  late FilterCriteria _filter;

  static const List<String> _popular = [
    'MacBook',
    'Engineering Maths',
    'Calculator',
    'Headphones',
    'Bicycle',
    'Table Lamp',
    'Backpack',
    'Notes',
  ];

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter ?? const FilterCriteria();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _applyQuery(String q) {
    _ctrl.text = q;
    _ctrl.selection = TextSelection.collapsed(offset: q.length);
    ref.read(recentSearchesProvider.notifier).add(q);
    setState(() {});
  }

  Future<void> _openAdvancedFilters() async {
    final res = await Navigator.of(context).pushNamed(
      AppRoutes.advancedFilters,
      arguments: _filter,
    );
    if (res is FilterCriteria) {
      setState(() => _filter = res);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final wishlist = ref.watch(wishlistProvider);
    final recent = ref.watch(recentSearchesProvider);
    final query = _ctrl.text.trim().toLowerCase();
    final showResults = query.isNotEmpty || _filter.hasActiveFilters;

    final matches = _filter.apply(
      products.where((p) {
        if (query.isEmpty) return true;
        return p.name.toLowerCase().contains(query) ||
            p.categoryName.toLowerCase().contains(query) ||
            p.description.toLowerCase().contains(query) ||
            p.sellerName.toLowerCase().contains(query);
      }).toList(),
    );

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchBarWidget(
              controller: _ctrl,
              autofocus: !showResults,
              hintText: 'Search products, brands, subjects...',
              activeFilterCount: _filter.activeFilterCount,
              onChanged: (_) => setState(() {}),
              onSubmitted: (v) =>
                  ref.read(recentSearchesProvider.notifier).add(v),
              onFilterTap: _openAdvancedFilters,
            ),
          ),
          Expanded(
            child: showResults
                ? matches.isEmpty
                    ? EmptyState.search(
                        onReset: () => setState(() {
                          _ctrl.clear();
                          _filter = const FilterCriteria();
                        }),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Row(
                              children: [
                                Text(
                                  '${matches.length} result${matches.length == 1 ? '' : 's'}',
                                  style: textTheme.labelMedium,
                                ),
                                const Spacer(),
                                if (_filter.hasActiveFilters)
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _filter = const FilterCriteria(),
                                    ),
                                    child: const Text('Clear Filters'),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: GridView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: matches.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 266,
                              ),
                              itemBuilder: (_, i) {
                                final p = matches[i];
                                return ProductCard(
                                  product: p,
                                  isWishlisted: wishlist.contains(p.id),
                                  onTap: () => Navigator.of(context).pushNamed(
                                    AppRoutes.productDetails,
                                    arguments: p.id,
                                  ),
                                  onWishlistToggle: () => ref
                                      .read(wishlistProvider.notifier)
                                      .toggle(p.id),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (recent.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Recent Searches', style: textTheme.titleMedium),
                            TextButton(
                              onPressed: () => ref
                                  .read(recentSearchesProvider.notifier)
                                  .clear(),
                              child: const Text('Clear All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: recent
                              .map(
                                (item) => InputChip(
                                  label: Text(item),
                                  avatar: const Icon(
                                    Icons.history_rounded,
                                    size: 16,
                                  ),
                                  onPressed: () => _applyQuery(item),
                                  onDeleted: () => ref
                                      .read(recentSearchesProvider.notifier)
                                      .remove(item),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 22),
                      ],
                      Text('Popular Searches', style: textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _popular
                            .map(
                              (term) => ActionChip(
                                label: Text(term),
                                avatar: Icon(
                                  Icons.trending_up_rounded,
                                  size: 16,
                                  color: AppColors.accent(context),
                                ),
                                onPressed: () => _applyQuery(term),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      Text('Suggested Categories', style: textTheme.titleMedium),
                      const SizedBox(height: 10),
                      ...CategoriesData.all.take(6).map(
                        (cat) => ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.isDark(context)
                                  ? cat.color.withValues(alpha: 0.2)
                                  : cat.softColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(cat.icon, color: cat.color, size: 21),
                          ),
                          title: Text(cat.name, style: textTheme.titleSmall),
                          subtitle: Text(
                            cat.description,
                            style: textTheme.bodySmall,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.categoryProducts,
                            arguments: cat,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
        ),
      ),
    );
  }
}
