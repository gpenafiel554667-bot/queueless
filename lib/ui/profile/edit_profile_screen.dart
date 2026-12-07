import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../domain/photo_rules.dart';
import '../auth/auth_view_model.dart';
import 'profile_view_model.dart';

enum _PhotoAction { change, remove }

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final FocusNode _nameFocus;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _nameFocus = FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentName = context.read<AuthViewModel>().user?.displayName ?? '';
    if (!_nameFocus.hasFocus && _name.text != currentName) {
      _name.value = TextEditingValue(
        text: currentName,
        selection: TextSelection.collapsed(offset: currentName.length),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveName(AppUser user) async {
    final vm = context.read<ProfileViewModel>();
    await vm.saveNickname.execute((_name.text, user));
    if (!mounted) return;
    if (vm.saveNickname.result case Failure<void>(:final error)) {
      _showMessage(error.toString());
    } else if (vm.saveNickname.completed) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _editPhoto(AppUser user) async {
    final strings = AppStrings.of(context);
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(strings.text('Change profile photo')),
              onTap: () => Navigator.pop(context, _PhotoAction.change),
            ),
            if (user.profilePhotoUrl != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(strings.text('Remove profile photo')),
                onTap: () => Navigator.pop(context, _PhotoAction.remove),
              ),
            ListTile(
              leading: const Icon(Icons.close),
              title: Text(strings.text('Cancel')),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    final vm = context.read<ProfileViewModel>();
    if (action == _PhotoAction.change) {
      await vm.changePhoto.execute(user);
      if (!mounted) return;
      final result = vm.changePhoto.result;
      if (result is Failure<bool>) {
        _showMessage(result.error.toString());
      } else if (result is Ok<bool> && result.value) {
        _showMessage(strings.text('Profile photo updated.'));
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.text('Remove profile photo?')),
        content: Text(
          strings.text(
            'The photo will be removed from your profile. Its Cloudinary file will remain in your Cloudinary account.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.text('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('Remove photo')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await vm.removePhoto.execute(user);
    if (!mounted) return;
    if (vm.removePhoto.result case Failure<void>(:final error)) {
      _showMessage(error.toString());
    } else if (vm.removePhoto.completed) {
      _showMessage(strings.text('Profile photo removed.'));
    }
  }

  Widget _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = name.trim().isEmpty
        ? '?'
        : parts.take(2).map((part) => part[0].toUpperCase()).join();
    return Text(
      initials,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: context.queueLessColors.primaryDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final profile = context.watch<ProfileViewModel>();
    final strings = AppStrings.of(context);
    if (user == null) return const Scaffold();

    final photoUrl = user.profilePhotoUrl;
    final validPhoto = photoUrl != null && PhotoRules.isValidUrl(photoUrl);
    final busy =
        profile.saveNickname.running ||
        profile.changePhoto.running ||
        profile.removePhoto.running;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('Edit profile'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: context.queueLessColors.primarySoft,
                    child: validPhoto
                        ? ClipOval(
                            child: Image.network(
                              PhotoRules.optimize(photoUrl, width: 260),
                              width: 104,
                              height: 104,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _initials(user.displayName),
                            ),
                          )
                        : _initials(user.displayName),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _editPhoto(user),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(strings.text('Edit profile photo')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _name,
              focusNode: _nameFocus,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: busy ? null : (_) => _saveName(user),
              decoration: InputDecoration(
                labelText: strings.text('Name'),
                helperText: strings.text('This name appears on your profile.'),
              ),
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: profile.saveNickname,
              builder: (context, _) => FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: busy ? null : () => _saveName(user),
                child: profile.saveNickname.running
                    ? Text(strings.text('Saving...'))
                    : Text(strings.text('Save changes')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
