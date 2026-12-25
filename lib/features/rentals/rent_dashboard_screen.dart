import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/rental_item.dart';
import '../../data/state/app_providers.dart';

/// Screen 20: Rent & Borrow Dashboard.
class RentDashboardScreen extends ConsumerStatefulWidget {
  const RentDashboardScreen({super.key});

  @override
  ConsumerState<RentDashboardScreen> createState() =>
      _RentDashboardScreenState();
}

class _RentDashboardScreenState extends ConsumerState<RentDashboardScreen> {
  String _selectedCat = 'All';

  static const List<String> _cats = [
    'All',
    'Calculators',
    'Lab Equipment',
    'Books',
    'Electronics',
    'Sports Equipment',
  ];

  @override
  Widget build(BuildContext context) {
    final rentals = ref.watch(rentalsProvider);
    final filtered = _selectedCat == 'All'
        ? rentals
        : rentals.where((r) => r.categoryName == _selectedCat).toList();
    final rentOnly = filtered.where((r) => r.type == RentalType.rent).toList();
    final borrowOnly =
        filtered.where((r) => r.type == RentalType.borrow).toList();
    final recommended = filtered.where((r) => r.isRecommended).toList();
    final bookings = ref.watch(rentalBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rent & Borrow')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          // Categories filter chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = _cats[i];
                return ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCat == cat,
                  onSelected: (_) => setState(() => _selectedCat = cat),
                );
              },
            ),
          ),

          if (bookings.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionHeader(
              title: 'Rental Requests',
              subtitle: 'Manage active rental & borrow requests',
            ),
            const SizedBox(height: 10),
            ...bookings.map(
              (b) => Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            b.item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: switch (b.status) {
                              'Accepted' => AppColors.successBg(context),
                              'Rejected' => AppColors.errorBg(context),
                              'Returned' => AppColors.infoBg(context),
                              _ => AppColors.warningBg(context),
                            },
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            b.status,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: switch (b.status) {
                                'Accepted' => AppColors.success,
                                'Rejected' => AppColors.error,
                                'Returned' => AppColors.info,
                                _ => AppColors.warning,
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.dayMonth(b.startDate)} – ${Formatters.dayMonth(b.endDate)} (${b.days}d) · ${Formatters.price(b.totalAmount)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (b.status == 'Requested') ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => ref
                                .read(rentalBookingsProvider.notifier)
                                .updateStatus(b.id, 'Rejected'),
                            child: const Text(
                              'Reject',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(rentalBookingsProvider.notifier)
                                .updateStatus(b.id, 'Accepted'),
                            child: const Text(
                              'Accept',
                              style: TextStyle(color: AppColors.success),
                            ),
                          ),
                        ],
                      ),
                    ] else if (b.status == 'Accepted') ...[
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => ref
                            .read(rentalBookingsProvider.notifier)
                            .updateStatus(b.id, 'Returned'),
                        child: const Text('Mark Returned'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Recommended Rentals',
            subtitle: 'Exam-week & hackathon essentials',
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 244,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: recommended.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _RentalCard(
                item: recommended[i],
                width: 196,
              ),
            ),
          ),

          if (rentOnly.isNotEmpty) ...[
            const SizedBox(height: 22),
            const SectionHeader(title: 'Rent Products'),
            const SizedBox(height: 10),
            ...rentOnly.map(
              (r) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _RentalListTile(item: r),
              ),
            ),
          ],

          if (borrowOnly.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Borrow Products',
              subtitle: 'Free to borrow from seniors',
            ),
            const SizedBox(height: 10),
            ...borrowOnly.map(
              (r) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _RentalListTile(item: r),
              ),
            ),
          ],
        ],
        ),
      ),
    );
  }
}

class _RentalCard extends StatelessWidget {
  final RentalItem item;
  final double width;
  const _RentalCard({required this.item, required this.width});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.rentalDetails,
        arguments: item.id,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(
                    imageUrl: item.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: item.type == RentalType.borrow
                            ? AppColors.success
                            : AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.type.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.pricePerDay == 0
                        ? 'Free to borrow'
                        : '${Formatters.price(item.pricePerDay)}/day',
                    style: textTheme.labelLarge?.copyWith(
                      color: item.pricePerDay == 0
                          ? AppColors.success
                          : AppColors.accent(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.availableDuration} · ${item.ownerName.split(' ').first}',
                    style: textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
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

class _RentalListTile extends StatelessWidget {
  final RentalItem item;
  const _RentalListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.rentalDetails,
        arguments: item.id,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
              width: 78,
              height: 78,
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
                        ? 'Free Borrow (Deposit ${Formatters.price(item.securityDeposit)})'
                        : '${Formatters.price(item.pricePerDay)} / day · ${item.availableDuration}',
                    style: textTheme.labelMedium?.copyWith(
                      color: item.pricePerDay == 0
                          ? AppColors.success
                          : AppColors.accent(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Owner: ${item.ownerName} · ${item.categoryName}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
