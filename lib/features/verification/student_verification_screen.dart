import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/badges.dart';
import '../../data/state/app_providers.dart';

/// Screen 31: Student Verification UI demonstration (local/simulated).
class StudentVerificationScreen extends ConsumerStatefulWidget {
  const StudentVerificationScreen({super.key});

  @override
  ConsumerState<StudentVerificationScreen> createState() =>
      _StudentVerificationScreenState();
}

class _StudentVerificationScreenState
    extends ConsumerState<StudentVerificationScreen> {
  late final TextEditingController _emailCtrl;
  String? _idFileName;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: ref.read(currentUserProvider).email);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _uploadId() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() => _idFileName = picked.name);
        return;
      }
    } catch (_) {}
    setState(() => _idFileName = 'college_id_demo.png');
  }

  Future<void> _submitVerification() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid college email.')),
      );
      return;
    }
    setState(() => _verifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    ref.read(currentUserProvider.notifier).setVerified(true);
    setState(() => _verifying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo verification complete! Student badge activated.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Verification')),
      body: SafeArea(
        top: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          // Status Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: user.isVerified
                  ? AppColors.successBg(context)
                  : AppColors.warningBg(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  user.isVerified
                      ? Icons.verified_user_rounded
                      : Icons.shield_outlined,
                  size: 36,
                  color: user.isVerified ? AppColors.success : AppColors.warning,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.isVerified
                                ? 'Verified Student'
                                : 'Verification Pending',
                            style: textTheme.titleMedium?.copyWith(
                              color: user.isVerified
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                          if (user.isVerified) ...[
                            const SizedBox(width: 6),
                            const VerifiedBadge(size: 16),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.isVerified
                            ? 'Your profile displays the trusted campus badge.'
                            : 'Complete this quick demo form to earn your verified badge.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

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
                Text('Why verify?', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                const _BulletRow('Build instant trust with campus buyers & sellers'),
                const _BulletRow('Get priority placement in Exchange & Borrow'),
                const _BulletRow('Unlock the green Verified Student badge'),
                const SizedBox(height: 6),
                Text(
                  'UI Demonstration: No real email verification or server upload is performed.',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.accent(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'College Email Address',
              hintText: 'name@college.edu',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
          ),
          const SizedBox(height: 16),

          InkWell(
            onTap: _uploadId,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.accent(context).withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _idFileName != null
                        ? Icons.check_circle_rounded
                        : Icons.badge_outlined,
                    size: 34,
                    color: _idFileName != null
                        ? AppColors.success
                        : AppColors.accent(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _idFileName ?? 'Upload College ID Card',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _idFileName != null
                        ? 'Tap to replace image'
                        : 'Select a photo from gallery (simulated locally)',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          PrimaryButton(
            label: user.isVerified ? 'Re-Verify (Demo)' : 'Verify Student ID',
            icon: Icons.verified_outlined,
            isLoading: _verifying,
            onPressed: _submitVerification,
          ),
        ],
        ),
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  final String text;
  const _BulletRow(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 16, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
