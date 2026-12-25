import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/state/app_providers.dart';

/// Demo Registration Screen (creates local profile & logs user in).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _collegeCtrl = TextEditingController(text: 'AKGEC');
  final _deptCtrl = TextEditingController(text: 'Computer Science & Engg.');
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _collegeCtrl.dispose();
    _deptCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(currentUserProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          college: _collegeCtrl.text.trim(),
          department: _deptCtrl.text.trim(),
        );
    ref.read(authProvider.notifier).loginAsDemo(_emailCtrl.text.trim());
    ref.read(bottomNavIndexProvider.notifier).setIndex(0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Demo account created for ${_nameCtrl.text.trim()}!'),
      ),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.mainShell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text('Join Your Campus', style: textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Demo registration saves everything locally on your device.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'College Email *',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) => (v == null || !v.contains('@'))
                  ? 'Enter a valid college email'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _collegeCtrl,
              decoration: const InputDecoration(
                labelText: 'College / University',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _deptCtrl,
              decoration: const InputDecoration(
                labelText: 'Department',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password *',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) => (v == null || v.trim().length < 6)
                  ? 'Minimum 6 characters'
                  : null,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Create Demo Account',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: _register,
            ),
          ],
          ),
        ),
      ),
    );
  }
}
