import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_section_card.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_text_field.dart';

/// Personal details: full display name (maps to Firestore `user_name`) and email.
class ProfilePersonalDetailsSection extends StatelessWidget {
  const ProfilePersonalDetailsSection({
    super.key,
    required this.formKey,
    required this.autovalidateMode,
    required this.fullName,
    required this.email,
    required this.fullNameFocus,
    required this.onFullNameChanged,
    required this.onFullNameSubmitted,
  });

  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;
  final TextEditingController fullName;
  final TextEditingController email;
  final FocusNode fullNameFocus;
  final VoidCallback onFullNameChanged;
  final void Function(String) onFullNameSubmitted;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Personal details',
      child: Form(
        key: formKey,
        autovalidateMode: autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileTextField(
              controller: fullName,
              focusNode: fullNameFocus,
              label: 'Full name',
              textInputAction: TextInputAction.next,
              reserveBottomSlot: true,
              onChanged: (_) => onFullNameChanged(),
              onFieldSubmitted: onFullNameSubmitted,
              validator: (v) {
                if ((v ?? '').trim().isEmpty) return 'Required field';
                return null;
              },
            ),
            const SizedBox(height: 12),
            ProfileTextField(
              controller: email,
              label: 'Email',
              readOnly: true,
              enabled: false,
              prefixIcon: Icons.mail_outline,
            ),
          ],
        ),
      ),
    );
  }
}
