import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/category_card.dart';

/// Screen 4: All Categories grid showing live product counts.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Categories'),
      ),
      body: SafeArea(
        top: false,
        child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: CategoriesData.all.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 138,
        ),
        itemBuilder: (context, index) {
          final cat = CategoriesData.all[index];
          final count = products.where((p) => p.categoryId == cat.id).length;
          return CategoryGridCard(
            category: cat,
            productCount: count,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.categoryProducts,
              arguments: cat,
            ),
          );
        },
        ),
      ),
    );
  }
}
