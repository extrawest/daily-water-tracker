import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/profile/models/profile_gender.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_gender_field.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_section_card.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_text_field.dart';

class ProfilePhysicalSection extends StatelessWidget {
  const ProfilePhysicalSection({
    super.key,
    required this.weightController,
    required this.weightFocus,
    required this.gender,
    required this.onWeightChanged,
    required this.onGenderChanged,
  });

  final TextEditingController weightController;
  final FocusNode weightFocus;
  final ProfileGender? gender;
  final VoidCallback onWeightChanged;
  final ValueChanged<ProfileGender?> onGenderChanged;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Physical parameters',
      child: Column(
        children: [
          ProfileTextField(
            controller: weightController,
            focusNode: weightFocus,
            label: 'Weight (kg)',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.monitor_weight_outlined,
            reserveBottomSlot: true,
            onChanged: (_) => onWeightChanged(),
            validator: (v) {
              final value = (v ?? '').trim();
              if (value.isEmpty) return null;
              final parsed = int.tryParse(value);
              if (parsed == null) return 'Invalid';
              if (parsed <= 0) return '> 0';
              if (parsed > 600) return 'Too large';
              return null;
            },
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tip: later we can calculate daily goal as ~30 ml per 1 kg.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ProfileGenderField(
            value: gender,
            onChanged: onGenderChanged,
          ),
        ],
      ),
    );
  }
}
