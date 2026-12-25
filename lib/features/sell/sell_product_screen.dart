import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';

/// Screen 6: Sell Product form screen with local image picker and validation.
class SellProductScreen extends ConsumerStatefulWidget {
  final bool showBackButton;

  const SellProductScreen({super.key, this.showBackButton = false});

  @override
  ConsumerState<SellProductScreen> createState() => _SellProductScreenState();
}

class _SellProductScreenState extends ConsumerState<SellProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _origPriceCtrl = TextEditingController();

  String _categoryId = CategoriesData.all.first.id;
  ProductCondition _condition = ProductCondition.likeNew;
  ProductAvailability _availability = ProductAvailability.available;
  final List<String> _images = [];
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() => _images.add(picked.path));
        return;
      }
    } catch (_) {
      // Gracefully fall back to sample image placeholder on unsupported platforms
    }
    if (!mounted) return;
    final sample = AppConstants
        .sampleUploadImages[_images.length % AppConstants.sampleUploadImages.length];
    setState(() => _images.add(sample));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Added sample product image placeholder.'),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final user = ref.read(currentUserProvider);
    final category = CategoriesData.byId(_categoryId);
    final price = double.parse(_priceCtrl.text.trim());
    final origPrice = double.tryParse(_origPriceCtrl.text.trim()) ?? price;

    final newProduct = Product(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: price,
      originalPrice: origPrice >= price ? origPrice : price,
      categoryId: category.id,
      categoryName: category.name,
      condition: _condition,
      availability: _availability,
      imageUrls: _images.isNotEmpty
          ? List<String>.from(_images)
          : [AppConstants.sampleUploadImages.first],
      sellerId: user.id,
      sellerName: user.name,
      college: user.college,
      postedAt: DateTime.now(),
      views: 1,
      specs: {
        'Category': category.name,
        'Condition': _condition.label,
        'Campus Pickup': user.college,
      },
    );

    ref.read(productsProvider.notifier).addProduct(newProduct);

    _nameCtrl.clear();
    _descCtrl.clear();
    _priceCtrl.clear();
    _origPriceCtrl.clear();
    setState(() {
      _images.clear();
      _submitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing published to UniMart!')),
    );
    Navigator.of(context).pushNamed(AppRoutes.myListings);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: const Text('Sell an Item'),
        actions: [
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.aiFeatures),
            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
            label: const Text('AI Help'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: widget.showBackButton,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            Text('Product Photos', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.accent(context).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            color: AppColors.accent(context),
                            size: 26,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Add Photo',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.accent(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ..._images.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          AppImage(
                            imageUrl: entry.value,
                            width: 100,
                            height: 100,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _images.removeAt(entry.key)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'If cancelled, a clean sample placeholder image will be attached.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Product Name *',
                hintText: 'e.g. Casio fx-991EX Scientific Calculator',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Enter a valid name' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'Condition details, accessories included, pickup point...',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Add a brief description (min 10 chars)'
                  : null,
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Selling Price *',
                      prefixText: '₹ ',
                    ),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter price';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _origPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Original Price',
                      prefixText: '₹ ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: CategoriesData.all
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            const SizedBox(height: 18),

            Text('Condition', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ProductCondition.values.map((c) {
                return ChoiceChip(
                  label: Text(c.label),
                  selected: _condition == c,
                  onSelected: (_) => setState(() => _condition = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            Text('Availability', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ProductAvailability.values.map((a) {
                return ChoiceChip(
                  label: Text(a.label),
                  selected: _availability == a,
                  onSelected: (_) => setState(() => _availability = a),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            PrimaryButton(
              label: 'Post Listing',
              icon: Icons.rocket_launch_rounded,
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
          ),
        ),
      ),
    );
  }
}
