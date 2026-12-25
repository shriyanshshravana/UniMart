import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 30: Edit Profile screen persisted locally with SharedPreferences.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _collegeCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _semCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    final u = ref.read(currentUserProvider);
    _nameCtrl = TextEditingController(text: u.name);
    _collegeCtrl = TextEditingController(text: u.college);
    _deptCtrl = TextEditingController(text: u.department);
    _semCtrl = TextEditingController(text: u.semester);
    _phoneCtrl = TextEditingController(text: u.phone);
    _bioCtrl = TextEditingController(text: u.bio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _collegeCtrl.dispose();
    _deptCtrl.dispose();
    _semCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(currentUserProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          college: _collegeCtrl.text.trim(),
          department: _deptCtrl.text.trim(),
          semester: _semCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          bio: _bioCtrl.text.trim(),
          avatarUrl: '',
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated locally!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            Center(
              child: Column(
                children: [
                  UserAvatar(
                    name: _nameCtrl.text,
                    radius: 44,
                    showBorder: true,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Avatar updates automatically from your name initial',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _collegeCtrl,
              decoration: const InputDecoration(labelText: 'College'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _deptCtrl,
              decoration: const InputDecoration(labelText: 'Department'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _semCtrl,
              decoration: const InputDecoration(labelText: 'Semester'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _bioCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Bio',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 26),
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
