import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_sheet.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';

/// Minimal functional sheet: drink type, preset volumes, manual ml — persists structured day entries.
class AddWaterBottomSheet extends StatefulWidget {
  const AddWaterBottomSheet({super.key});

  static const List<int> _quickVolumes = <int>[200, 300, 500, 1000];

  @override
  State<AddWaterBottomSheet> createState() => _AddWaterBottomSheetState();
}

class _AddWaterBottomSheetState extends State<AddWaterBottomSheet> {
  final TextEditingController _volumeController = TextEditingController(text: '200');

  DrinkType _drinkType = DrinkType.water;
  bool _isSaving = false;

  @override
  void dispose() {
    _volumeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppBottomSheetTitle('Add drink'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Text(
              'Type (coef ${_drinkType.defaultCoefficient})',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in DrinkType.values)
                  ChoiceChip(
                    label: Text(t.displayLabel),
                    selected: _drinkType == t,
                    onSelected: _isSaving
                        ? null
                        : (selected) {
                            if (selected) setState(() => _drinkType = t);
                          },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Text(
              'Amount (ml)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final v in AddWaterBottomSheet._quickVolumes)
                  ChoiceChip(
                    label: Text('$v ml'),
                    selected: _volumeController.text == '$v',
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _volumeController.text = '$v'),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: TextField(
              controller: _volumeController,
              enabled: !_isSaving,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Custom amount (ml)',
                hintText: 'e.g. 125',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const AppBottomSheetDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : () => _onAddPressed(context),
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Add'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int? _parseVolumeMl() {
    final raw = _volumeController.text.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  Future<void> _onAddPressed(BuildContext context) async {
    final ml = _parseVolumeMl();
    if (ml == null || ml <= 0) {
      AppSnackBar.showError(context, 'Enter a valid amount in milliliters.');
      return;
    }
    if (ml > 20000) {
      AppSnackBar.showError(context, 'Amount too large (max 20000 ml).');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<HomeCubit>().addWaterRecord(
            volumeMl: ml,
            drinkType: _drinkType,
          );
      if (context.mounted) Navigator.of(context).pop();
    } on FirebaseException catch (e, st) {
      debugPrint('AddWaterBottomSheet: FirebaseException: ${e.code} ${e.message}');
      debugPrintStack(stackTrace: st);
      if (context.mounted) {
        AppSnackBar.showError(
          context,
          'Unable to add record: ${e.code}',
        );
      }
    } catch (e, st) {
      debugPrint('AddWaterBottomSheet: error: $e');
      debugPrintStack(stackTrace: st);
      if (context.mounted) {
        AppSnackBar.showError(context, 'Unable to add record. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
