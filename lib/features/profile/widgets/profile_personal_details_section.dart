import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_section_card.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_text_field.dart';

/// Personal details form: first & last name (one row), email.
class ProfilePersonalDetailsSection extends StatelessWidget {
  const ProfilePersonalDetailsSection({
    super.key,
    required this.formKey,
    required this.autovalidateMode,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.firstNameFocus,
    required this.lastNameFocus,
    required this.onNamesChanged,
    required this.onFirstSubmitted,
    required this.onLastSubmitted,
  });

  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;
  final TextEditingController firstName;
  final TextEditingController lastName;
  final TextEditingController email;
  final FocusNode firstNameFocus;
  final FocusNode lastNameFocus;
  final VoidCallback onNamesChanged;
  final void Function(String) onFirstSubmitted;
  final void Function(String) onLastSubmitted;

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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ProfileTextField(
                    controller: firstName,
                    focusNode: firstNameFocus,
                    label: 'First name',
                    textInputAction: TextInputAction.next,
                    reserveBottomSlot: true,
                    onChanged: (_) => onNamesChanged(),
                    onFieldSubmitted: onFirstSubmitted,
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) return 'Required field';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ProfileTextField(
                    controller: lastName,
                    focusNode: lastNameFocus,
                    label: 'Last name',
                    textInputAction: TextInputAction.next,
                    reserveBottomSlot: true,
                    onChanged: (_) => onNamesChanged(),
                    onFieldSubmitted: onLastSubmitted,
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) return 'Required field';
                      return null;
                    },
                  ),
                ),
              ],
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
