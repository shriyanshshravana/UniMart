import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';

/// Screen 33: Simulated AI Tools demonstration (no external AI APIs).
class AiFeaturesScreen extends StatefulWidget {
  const AiFeaturesScreen({super.key});

  @override
  State<AiFeaturesScreen> createState() => _AiFeaturesScreenState();
}

class _AiFeaturesScreenState extends State<AiFeaturesScreen> {
  // Feature 1: Price Suggestion
  String _priceCat = CategoriesData.all.first.name;
  ProductCondition _priceCond = ProductCondition.likeNew;
  final _origPriceCtrl = TextEditingController(text: '2000');
  double? _suggestedPrice;
  bool _loadingPrice = false;

  // Feature 2: Description Generator
  final _prodNameCtrl = TextEditingController(text: 'Casio fx-991EX Calculator');
  String _descCat = 'Calculators';
  ProductCondition _descCond = ProductCondition.likeNew;
  String? _generatedDesc;
  bool _loadingDesc = false;

  // Feature 3: Image-based Categorisation
  String? _pickedImageName;
  String? _predictedCat;
  bool _loadingImage = false;

  @override
  void dispose() {
    _origPriceCtrl.dispose();
    _prodNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _computeSuggestedPrice() async {
    final orig = double.tryParse(_origPriceCtrl.text.trim()) ?? 0;
    if (orig <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid original price greater than 0.')),
      );
      return;
    }
    setState(() => _loadingPrice = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final multiplier = switch (_priceCond) {
      ProductCondition.brandNew => 0.85,
      ProductCondition.likeNew => 0.68,
      ProductCondition.used => 0.48,
      ProductCondition.heavilyUsed => 0.28,
    };
    setState(() {
      _loadingPrice = false;
      _suggestedPrice = (orig * multiplier / 10).round() * 10;
    });
  }

  Future<void> _generateDescription() async {
    final name = _prodNameCtrl.text.trim();
    if (name.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a product name first.')),
      );
      return;
    }
    setState(() => _loadingDesc = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _loadingDesc = false;
      _generatedDesc =
          'Well-maintained $name in ${_descCond.label.toLowerCase()} condition. '
          'Belongs to $_descCat category and works cleanly with zero functional issues. '
          'Ideal for college coursework and semester exams. Available for quick, safe inspection and pickup right on campus.';
    });
  }

  Future<void> _classifyImage() async {
    String name = 'student_item_photo.jpg';
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) name = picked.name;
    } catch (_) {}
    setState(() => _loadingImage = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final lower = name.toLowerCase();
    String cat = 'Electronics';
    if (lower.contains('book') || lower.contains('math')) {
      cat = 'Engineering Books';
    } else if (lower.contains('note')) {
      cat = 'Notes';
    } else if (lower.contains('calc')) {
      cat = 'Calculators';
    } else if (lower.contains('bike') || lower.contains('cycle')) {
      cat = 'Bicycles';
    }
    setState(() {
      _loadingImage = false;
      _pickedImageName = name;
      _predictedCat = cat;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('AI Smart Tools')),
      body: SafeArea(
        top: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentSoft(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded,
                    color: AppColors.accent(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'UI Demonstration: Simulated smart helpers running locally with no external AI APIs.',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Feature 1: AI Price Suggestion
          _AiCard(
            title: 'AI Price Suggestion',
            subtitle: 'Get a fair campus resale estimate',
            icon: Icons.currency_rupee_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _priceCat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: CategoriesData.all
                      .map((c) => DropdownMenuItem(
                            value: c.name,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _priceCat = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _origPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Original Price (₹)',
                    prefixText: '₹ ',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: ProductCondition.values
                      .map((c) => ChoiceChip(
                            label: Text(c.label),
                            selected: _priceCond == c,
                            onSelected: (_) => setState(() => _priceCond = c),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Suggest Fair Price',
                  height: 44,
                  isLoading: _loadingPrice,
                  onPressed: _computeSuggestedPrice,
                ),
                if (_suggestedPrice != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.successBg(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text('Recommended Campus Price',
                            style: textTheme.bodySmall),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.price(_suggestedPrice!),
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Feature 2: AI Description Generator
          _AiCard(
            title: 'AI Description Generator',
            subtitle: 'Draft a crisp listing blurb instantly',
            icon: Icons.notes_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _prodNameCtrl,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _descCat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: CategoriesData.all
                      .map((c) => DropdownMenuItem(
                            value: c.name,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _descCat = v);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: ProductCondition.values
                      .map((c) => ChoiceChip(
                            label: Text(c.label),
                            selected: _descCond == c,
                            onSelected: (_) => setState(() => _descCond = c),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Generate Description',
                  height: 44,
                  isLoading: _loadingDesc,
                  onPressed: _generateDescription,
                ),
                if (_generatedDesc != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_generatedDesc!, style: textTheme.bodyMedium),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Feature 3: Image-Based Categorisation
          _AiCard(
            title: 'Image-Based Categorisation',
            subtitle: 'Detect listing category from a photo',
            icon: Icons.image_search_rounded,
            child: Column(
              children: [
                SecondaryButton(
                  label: _loadingImage ? 'Analyzing...' : 'Select Photo to Analyze',
                  icon: Icons.upload_rounded,
                  height: 44,
                  onPressed: _loadingImage ? null : _classifyImage,
                ),
                if (_predictedCat != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Analyzed: $_pickedImageName',
                            style: textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          'Suggested Category: $_predictedCat (92% confidence demo)',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.accent(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _AiCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const _AiCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.accent(context)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
