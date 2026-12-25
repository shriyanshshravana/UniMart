import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/exchange_item.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';

/// Screen 18: Create Exchange Listing form.
class CreateExchangeScreen extends ConsumerStatefulWidget {
  const CreateExchangeScreen({super.key});

  @override
  ConsumerState<CreateExchangeScreen> createState() =>
      _CreateExchangeScreenState();
}

class _CreateExchangeScreenState extends ConsumerState<CreateExchangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _wantCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _categoryName = CategoriesData.all.first.name;
  ProductCondition _condition = ProductCondition.likeNew;
  String? _imageUrl;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _wantCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() => _imageUrl = picked.path);
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _imageUrl = AppConstants.sampleUploadImages[2]);
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    final item = ExchangeItem(
      id: 'ex_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      categoryName: _categoryName,
      condition: _condition,
      imageUrl: _imageUrl ?? AppConstants.sampleUploadImages[2],
      wantedInExchange: _wantCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      ownerId: user.id,
      ownerName: user.name,
      ownerAvatar: user.avatarUrl,
      college: user.college,
      postedAt: DateTime.now(),
      isRecommended: true,
    );
    ref.read(exchangesProvider.notifier).addExchange(item);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exchange listing published locally!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Exchange Listing')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(16),
              child: _imageUrl != null
                  ? AppImage(
                      imageUrl: _imageUrl!,
                      height: 150,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(16),
                    )
                  : Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft(context),
                        borderRadius: BorderRadius.circular(16),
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
                            size: 30,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Upload Product Image',
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.accent(context),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Product Name *',
                hintText: 'e.g. JBL Go 3 Speaker',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description *'),
              validator: (v) =>
                  (v == null || v.trim().length < 8) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _categoryName,
              decoration: const InputDecoration(labelText: 'Category'),
              items: CategoriesData.all
                  .map(
                    (c) => DropdownMenuItem(value: c.name, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryName = v);
              },
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            TextFormField(
              controller: _wantCtrl,
              decoration: const InputDecoration(
                labelText: 'What I Want in Exchange *',
                hintText: 'e.g. Running shoes, calculator, backpack...',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (Optional)',
              ),
            ),
            const SizedBox(height: 26),
            PrimaryButton(
              label: 'Publish Exchange Listing',
              icon: Icons.swap_horiz_rounded,
              onPressed: _publish,
            ),
          ],
          ),
        ),
      ),
    );
  }
}
