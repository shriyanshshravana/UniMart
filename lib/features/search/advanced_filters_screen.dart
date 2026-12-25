import 'package:material_ui/material_ui.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/filter_criteria.dart';
import '../../data/models/product.dart';

/// Screen 11: Advanced Filters full screen.
class AdvancedFiltersScreen extends StatefulWidget {
  final FilterCriteria? initial;

  const AdvancedFiltersScreen({super.key, this.initial});

  @override
  State<AdvancedFiltersScreen> createState() => _AdvancedFiltersScreenState();
}

class _AdvancedFiltersScreenState extends State<AdvancedFiltersScreen> {
  late double _minPrice;
  late double _maxPrice;
  late Set<ProductCondition> _conditions;
  String? _categoryId;
  late SortOption _sortBy;
  late TextEditingController _minCtrl;
  late TextEditingController _maxCtrl;

  @override
  void initState() {
    super.initState();
    final f = widget.initial ?? const FilterCriteria();
    _minPrice = f.minPrice;
    _maxPrice = f.maxPrice;
    _conditions = Set<ProductCondition>.from(f.conditions);
    _categoryId = f.categoryId;
    _sortBy = f.sortBy;
    _minCtrl = TextEditingController(text: _minPrice.round().toString());
    _maxCtrl = TextEditingController(text: _maxPrice.round().toString());
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _minPrice = 0;
      _maxPrice = 65000;
      _conditions.clear();
      _categoryId = null;
      _sortBy = SortOption.newest;
      _minCtrl.text = '0';
      _maxCtrl.text = '65000';
    });
  }

  void _apply() {
    final criteria = FilterCriteria(
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      conditions: _conditions,
      categoryId: _categoryId,
      sortBy: _sortBy,
    );
    if (widget.initial != null) {
      Navigator.of(context).pop(criteria);
    } else {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.smartSearch,
        arguments: criteria,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Filters'),
        actions: [
          TextButton(onPressed: _reset, child: const Text('Reset')),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('Price Range', style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            '${Formatters.price(_minPrice)} – ${Formatters.price(_maxPrice)}',
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.accent(context),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Min Price (₹)',
                    prefixText: '₹ ',
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null && parsed >= 0 && parsed <= _maxPrice) {
                      setState(() => _minPrice = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max Price (₹)',
                    prefixText: '₹ ',
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null &&
                        parsed >= _minPrice &&
                        parsed <= 65000) {
                      setState(() => _maxPrice = parsed);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                _minCtrl.text = values.start.round().toString();
                _maxCtrl.text = values.end.round().toString();
              });
            },
          ),
          const SizedBox(height: 20),

          Text('Condition', style: textTheme.titleLarge),
          const SizedBox(height: 10),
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
          const SizedBox(height: 24),

          Text('Category', style: textTheme.titleLarge),
          const SizedBox(height: 10),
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
          const SizedBox(height: 24),

          Text('Sort By', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          ...SortOption.values.map(
            (opt) => RadioListTile<SortOption>(
              contentPadding: EdgeInsets.zero,
              title: Text(opt.label),
              value: opt,
              // ignore: deprecated_member_use
              groupValue: _sortBy,
              activeColor: AppColors.accent(context),
              // ignore: deprecated_member_use
              onChanged: (v) {
                if (v != null) setState(() => _sortBy = v);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border(top: BorderSide(color: AppColors.border(context))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: SecondaryButton(label: 'Reset', onPressed: _reset),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: PrimaryButton(
                  label: 'Apply Filters',
                  onPressed: _apply,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
