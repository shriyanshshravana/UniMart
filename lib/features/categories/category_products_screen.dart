import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/category_item.dart';
import '../../data/models/filter_criteria.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/filter_bottom_sheet.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/search_bar_widget.dart';

/// Screen 5: Category Product Listing with search, sort, filter, and grid/list toggle.
class CategoryProductsScreen extends ConsumerStatefulWidget {
  final CategoryItem category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  ConsumerState<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends ConsumerState<CategoryProductsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  FilterCriteria _filter = const FilterCriteria();
  bool _isGrid = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet() async {
    final result = await FilterBottomSheet.show(
      context,
      initial: _filter,
      showCategory: false,
    );
    if (result != null) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final allProducts = ref.watch(productsProvider);
    final wishlist = ref.watch(wishlistProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    final categoryItems = allProducts.where((p) {
      if (p.categoryId != widget.category.id) return false;
      if (query.isNotEmpty &&
          !p.name.toLowerCase().contains(query) &&
          !p.description.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    final filtered = _filter.apply(categoryItems);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          IconButton(
            tooltip: _isGrid ? 'List View' : 'Grid View',
            onPressed: () => setState(() => _isGrid = !_isGrid),
            icon: Icon(
              _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchBarWidget(
              controller: _searchCtrl,
              hintText: 'Search in ${widget.category.name}...',
              onChanged: (_) => setState(() {}),
              onFilterTap: _openFilterSheet,
              activeFilterCount: _filter.activeFilterCount,
            ),
          ),
          // Sort chip bar
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SortOption.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final opt = SortOption.values[index];
                final selected = _filter.sortBy == opt;
                return ChoiceChip(
                  label: Text(opt.label),
                  selected: selected,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) =>
                      setState(() => _filter = _filter.copyWith(sortBy: opt)),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Text(
                  '${filtered.length} product${filtered.length == 1 ? '' : 's'} found',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary(context),
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const Spacer(),
                if (_filter.hasActiveFilters)
                  TextButton(
                    onPressed: () =>
                        setState(() => _filter = const FilterCriteria()),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                    ),
                    child: const Text('Clear Filters'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState.search(
                    onReset: () => setState(() {
                      _searchCtrl.clear();
                      _filter = const FilterCriteria();
                    }),
                  )
                : _isGrid
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: filtered.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 266,
                        ),
                        itemBuilder: (context, index) {
                          final p = filtered[index];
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
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final p = filtered[index];
                          return ProductCard(
                            product: p,
                            isListTile: true,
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
        ),
      ),
    );
  }
}
