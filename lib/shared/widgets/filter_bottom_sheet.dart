import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/filter_criteria.dart';
import '../../data/models/product.dart';

class FilterBottomSheet extends StatefulWidget {
  final FilterCriteria initial;
  final bool showCategory;

  const FilterBottomSheet({
    super.key,
    required this.initial,
    this.showCategory = true,
  });

  static Future<FilterCriteria?> show(
    BuildContext context, {
    required FilterCriteria initial,
    bool showCategory = true,
  }) {
    return showModalBottomSheet<FilterCriteria>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterBottomSheet(
        initial: initial,
        showCategory: showCategory,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late double _minPrice;
  late double _maxPrice;
  late Set<ProductCondition> _conditions;
  String? _categoryId;
  late SortOption _sortBy;

  @override
  void initState() {
    super.initState();
    _minPrice = widget.initial.minPrice;
    _maxPrice = widget.initial.maxPrice;
    _conditions = Set<ProductCondition>.from(widget.initial.conditions);
    _categoryId = widget.initial.categoryId;
    _sortBy = widget.initial.sortBy;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter & Sort', style: textTheme.headlineSmall),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _minPrice = 0;
                        _maxPrice = 65000;
                        _conditions.clear();
                        _categoryId = null;
                        _sortBy = SortOption.newest;
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Sort By', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SortOption.values.map((option) {
                  final selected = _sortBy == option;
                  return ChoiceChip(
                    label: Text(option.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _sortBy = option),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Price Range', style: textTheme.titleSmall),
                  Text(
                    '${Formatters.price(_minPrice)} – ${Formatters.price(_maxPrice)}',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accent(context),
                    ),
                  ),
                ],
              ),
              RangeSlider(
                values: RangeValues(_minPrice, _maxPrice),
                min: 0,
                max: 65000,
                divisions: 65,
                activeColor: AppColors.accent(context),
                onChanged: (values) {
                  setState(() {
                    _minPrice = values.start;
                    _maxPrice = values.end;
                  });
                },
              ),
              const SizedBox(height: 12),
              Text('Condition', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ProductCondition.values.map((cond) {
                  final selected = _conditions.contains(cond);
                  return FilterChip(
                    label: Text(cond.label),
                    selected: selected,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _conditions.add(cond);
                        } else {
                          _conditions.remove(cond);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              if (widget.showCategory) ...[
                const SizedBox(height: 18),
                Text('Category', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CategoriesData.all.map((cat) {
                    final selected = _categoryId == cat.id;
                    return ChoiceChip(
                      label: Text(cat.name),
                      selected: selected,
                      onSelected: (v) =>
                          setState(() => _categoryId = v ? cat.id : null),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Apply Filters',
                onPressed: () {
                  Navigator.of(context).pop(
                    FilterCriteria(
                      minPrice: _minPrice,
                      maxPrice: _maxPrice,
                      conditions: _conditions,
                      categoryId: _categoryId,
                      sortBy: _sortBy,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
