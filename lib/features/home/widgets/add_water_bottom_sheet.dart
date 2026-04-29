import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_sheet.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';

class AddWaterBottomSheet extends StatefulWidget {
  const AddWaterBottomSheet({super.key});

  @override
  State<AddWaterBottomSheet> createState() => _AddWaterBottomSheetState();
}

class _AddWaterBottomSheetState extends State<AddWaterBottomSheet> {
  static const _volumes = <int>[200, 500, 1000];
  int _selected = _volumes.first;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppBottomSheetTitle('Add water'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final v in _volumes)
                  ChoiceChip(
                    label: Text('$v ml'),
                    selected: _selected == v,
                    onSelected: _isSaving ? null : (_) => setState(() => _selected = v),
                  ),
              ],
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

  Future<void> _onAddPressed(BuildContext context) async {
    setState(() => _isSaving = true);
    try {
      await context.read<HomeCubit>().addWaterRecord(_selected);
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

