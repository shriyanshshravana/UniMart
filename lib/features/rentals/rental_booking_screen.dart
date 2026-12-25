import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../data/models/rental_item.dart';
import '../../data/state/app_providers.dart';

/// Screen 22: Rental Booking screen with live local cost calculation.
class RentalBookingScreen extends ConsumerStatefulWidget {
  final String rentalId;

  const RentalBookingScreen({super.key, required this.rentalId});

  @override
  ConsumerState<RentalBookingScreen> createState() =>
      _RentalBookingScreenState();
}

class _RentalBookingScreenState extends ConsumerState<RentalBookingScreen> {
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  int _days = 3;
  bool _acceptedTerms = true;

  DateTime get _endDate => _startDate.add(Duration(days: _days));

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _confirm(RentalItem item, double total) {
    final booking = RentalBooking(
      id: 'rb_${DateTime.now().millisecondsSinceEpoch}',
      item: item,
      startDate: _startDate,
      endDate: _endDate,
      days: _days,
      totalAmount: total,
    );
    ref.read(rentalBookingsProvider.notifier).addBooking(booking);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Rental request sent for ${item.name} ($_days day${_days == 1 ? '' : 's'})!',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final rentals = ref.watch(rentalsProvider);
    final item = rentals.firstWhere(
      (r) => r.id == widget.rentalId,
      orElse: () => rentals.first,
    );
    final rentalFee = item.pricePerDay * _days;
    final totalPayable = rentalFee + item.securityDeposit;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Rental')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Row(
              children: [
                AppImage(
                  imageUrl: item.imageUrl,
                  width: 68,
                  height: 68,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.pricePerDay == 0
                            ? 'Free Borrow'
                            : '${Formatters.price(item.pricePerDay)}/day',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.accent(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('Select Duration', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [1, 2, 3, 5, 7, 14].map((d) {
              return ChoiceChip(
                label: Text('$d day${d == 1 ? '' : 's'}'),
                selected: _days == d,
                onSelected: (_) => setState(() => _days = d),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickStartDate,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Date', style: textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 15),
                            const SizedBox(width: 6),
                            Text(
                              Formatters.dayMonth(_startDate),
                              style: textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Return Date', style: textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.event_rounded, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            Formatters.dayMonth(_endDate),
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Calculation Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Price Breakdown', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                _RowLine(
                  'Rental (${Formatters.price(item.pricePerDay)} × $_days days)',
                  Formatters.price(rentalFee),
                ),
                const SizedBox(height: 8),
                _RowLine(
                  'Refundable Security Deposit',
                  Formatters.price(item.securityDeposit),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Amount', style: textTheme.titleMedium),
                    Text(
                      Formatters.price(totalPayable),
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.accent(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          CheckboxListTile(
            value: _acceptedTerms,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
            title: Text(
              'I agree to return the item in the same condition (${item.terms})',
              style: textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 20),

          PrimaryButton(
            label: 'Confirm Rental Request',
            icon: Icons.check_circle_outline_rounded,
            onPressed:
                _acceptedTerms ? () => _confirm(item, totalPayable) : null,
          ),
        ],
        ),
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  final String label;
  final String value;
  const _RowLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
