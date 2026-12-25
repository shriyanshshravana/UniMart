import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';

/// Screen 7: Edit Product form updating local state.
class EditProductScreen extends ConsumerStatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _origPriceCtrl;
  late String _categoryId;
  late ProductCondition _condition;
  late ProductAvailability _availability;
  late List<String> _images;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p.name);
    _descCtrl = TextEditingController(text: p.description);
    _priceCtrl = TextEditingController(text: p.price.round().toString());
    _origPriceCtrl =
        TextEditingController(text: p.originalPrice.round().toString());
    _categoryId = p.categoryId;
    _condition = p.condition;
    _availability = p.availability;
    _images = List<String>.from(p.imageUrls);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _addImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() => _images.add(picked.path));
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _images.add(
        AppConstants.sampleUploadImages[
            _images.length % AppConstants.sampleUploadImages.length],
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final category = CategoriesData.byId(_categoryId);
    final price = double.parse(_priceCtrl.text.trim());
    final orig = double.tryParse(_origPriceCtrl.text.trim()) ?? price;

    final updated = widget.product.copyWith(
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: price,
      originalPrice: orig >= price ? orig : price,
      categoryId: category.id,
      categoryName: category.name,
      condition: _condition,
      availability: _availability,
      imageUrls: _images.isNotEmpty ? _images : widget.product.imageUrls,
    );
    ref.read(productsProvider.notifier).updateProduct(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Changes saved!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Listing')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            Text('Images', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  InkWell(
                    onTap: _addImage,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.accent(context).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColors.accent(context),
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ..._images.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          AppImage(
                            imageUrl: e.value,
                            width: 96,
                            height: 96,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _images.removeAt(e.key)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 13,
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
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Product Name'),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) =>
                  (v == null || v.trim().length < 6) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Selling Price',
                      prefixText: '₹ ',
                    ),
                    validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0
                        ? 'Invalid'
                        : null,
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
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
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
              children: ProductCondition.values
                  .map(
                    (c) => ChoiceChip(
                      label: Text(c.label),
                      selected: _condition == c,
                      onSelected: (_) => setState(() => _condition = c),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            Text('Availability', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ProductAvailability.values
                  .map(
                    (a) => ChoiceChip(
                      label: Text(a.label),
                      selected: _availability == a,
                      onSelected: (_) => setState(() => _availability = a),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Save Changes',
              icon: Icons.check_rounded,
              onPressed: _save,
            ),
          ],
          ),
        ),
      ),
    );
  }
}
