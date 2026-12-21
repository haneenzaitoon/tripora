import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:travel_app/services/auth_logic.dart';
import 'package:travel_app/theme.dart';
import 'package:travel_app/widgets/widget.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppTheme.ink, width: 2.5),
        ),
        title: const Text('Log out?',
            style:
                TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w900)),
        content: const Text("You'll need to log in again to get back in."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.violet)),
      );
    }

    final since = user.createdAt;
    return AuthScaffold(
      title: user.name,
      subtitle: user.email,
      hero: Hero(
        tag: 'avatar',
        child: Avatar(name: user.name, photoUrl: user.photoUrl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoTile(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: user.phone.isEmpty ? 'Not set' : user.phone,
            color: AppTheme.mint,
          ),
          const SizedBox(height: 16),
          InfoTile(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Bio',
            value: user.bio.isEmpty ? 'Not set' : user.bio,
            color: AppTheme.pink,
          ),
          if (since != null) ...[
            const SizedBox(height: 16),
            InfoTile(
              icon: Icons.cake_outlined,
              label: 'Member since',
              value: '${_months[since.month - 1]} ${since.year}',
              color: AppTheme.yellow,
            ),
          ],
          const SizedBox(height: 28),
          PrimaryButton(
            text: 'Edit profile',
            icon: Icons.edit_rounded,
            onPressed: () => Navigator.pushNamed(context, '/edit-profile'),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            text: 'Log out',
            icon: Icons.logout_rounded,
            color: Colors.white,
            textColor: AppTheme.ink,
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name = TextEditingController(text: user?.name ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      name: _name.text,
      phone: _phone.text,
      bio: _bio.text,
    );
    if (!mounted) return;
    showAppSnack(context, ok ? 'Profile updated' : (auth.error ?? 'Update failed'),
        error: !ok);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return AuthScaffold(
      title: 'Edit profile',
      subtitle: 'Change how you appear in the app',
      hero: Hero(
        tag: 'avatar',
        child: Avatar(name: user?.name ?? '', photoUrl: user?.photoUrl ?? ''),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomTextField(
              controller: _name,
              label: 'Full name',
              icon: Icons.person_outline_rounded,
              validator: (v) => Validators.required(v, 'Name'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _phone,
              label: 'Phone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _bio,
              label: 'Bio',
              icon: Icons.chat_bubble_outline_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                text: 'Save changes',
                icon: Icons.check_rounded,
                onPressed: _save,
                isLoading: auth.isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}