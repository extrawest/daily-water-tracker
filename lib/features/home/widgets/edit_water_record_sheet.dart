import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_sheet_shared.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';
import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

const int _kVolumeStep = 50;
const int _kVolumeMin = 1;
const int _kVolumeMax = 15000;

/// Bottom sheet: change drink type and volume; persists to Firestore via [HomeCubit].
///
/// [HomeCubit] must be taken from the caller context (e.g. under [HomeScreen]) — modal routes
/// do not inherit providers from the tab below, so we inject the same instance with [BlocProvider.value].
Future<void> showEditWaterRecordSheet(
  BuildContext context, {
  required WaterRecordModel record,
}) {
  final homeCubit = context.read<HomeCubit>();
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) {
      final maxH = MediaQuery.sizeOf(ctx).height * 0.92;
      return Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(ctx).pop(),
            child: const SizedBox.expand(),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: BlocProvider.value(
                value: homeCubit,
                child: EditWaterRecordSheet(
                  record: record,
                  homeCubit: homeCubit,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class EditWaterRecordSheet extends StatefulWidget {
  const EditWaterRecordSheet({
    super.key,
    required this.record,
    required this.homeCubit,
  });

  final WaterRecordModel record;
  final HomeCubit homeCubit;

  @override
  State<EditWaterRecordSheet> createState() => _EditWaterRecordSheetState();
}

class _EditWaterRecordSheetState extends State<EditWaterRecordSheet> {
  late DrinkType _drink;
  late int _volume;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _drink = widget.record.drinkType;
    _volume = widget.record.volumeMl;
  }

  bool get _dirty =>
      _drink != widget.record.drinkType || _volume != widget.record.volumeMl;

  Future<void> _save() async {
    if (!_dirty || _busy) return;
    setState(() => _busy = true);
    try {
      await widget.homeCubit.updateWaterRecord(
        recordKey: widget.record.recordKey,
        volumeMl: _volume,
        drinkType: _drink,
        timestamp: widget.record.timestamp,
      );
      if (mounted) Navigator.of(context).pop();
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Could not save changes')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save changes')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete entry?',
          style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                color: WaterProgressIndicator.valueGraphite,
                fontWeight: FontWeight.w800,
              ),
        ),
        content: Text(
          'This drink will be removed from your log for this day.',
          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                color: WaterProgressIndicator.labelMuted,
                height: 1.4,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(
                color: Theme.of(ctx).colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.homeCubit.deleteWaterRecord(widget.record.recordKey);
      if (mounted) Navigator.of(context).pop();
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Could not delete')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _nudgeVolume(int delta) {
    setState(() {
      _volume = (_volume + delta).clamp(_kVolumeMin, _kVolumeMax);
    });
  }

  @override
  Widget build(BuildContext context) {
    const graphite = WaterProgressIndicator.valueGraphite;
    const muted = WaterProgressIndicator.labelMuted;

    final theme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: Material(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WaterSheetHandle(),
            AbsorbPointer(
              absorbing: _busy,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Edit drink',
                      textAlign: TextAlign.center,
                      style: theme.titleLarge?.copyWith(
                        color: graphite,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                      decoration: BoxDecoration(
                        color: kWaterSheetCardBg,
                        borderRadius: BorderRadius.circular(kWaterSheetCardRadius),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < DrinkType.values.length; i++) ...[
                            if (i != 0) const SizedBox(width: 8),
                            Expanded(
                              child: WaterDrinkChoiceChip(
                                type: DrinkType.values[i],
                                selected: DrinkType.values[i] == _drink,
                                onTap: () =>
                                    setState(() => _drink = DrinkType.values[i]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: kWaterSheetCardBg,
                        borderRadius: BorderRadius.circular(kWaterSheetCardRadius),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 3,
                            color: waterSheetHydrationLineColor(_drink),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    WaterSpringStepButton(
                                      icon: Icons.remove_rounded,
                                      enabled: _volume > _kVolumeMin && !_busy,
                                      onTap: () => _nudgeVolume(-_kVolumeStep),
                                    ),
                                    const SizedBox(width: 16),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$_volume',
                                          style: const TextStyle(
                                            fontSize: 52,
                                            height: 1.0,
                                            fontWeight: FontWeight.w200,
                                            letterSpacing: -1.2,
                                            color: graphite,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'ml',
                                          style: theme.titleSmall?.copyWith(
                                            color: muted,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 16),
                                    WaterSpringStepButton(
                                      icon: Icons.add_rounded,
                                      enabled: _volume < _kVolumeMax && !_busy,
                                      onTap: () => _nudgeVolume(_kVolumeStep),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [50, 100, 250].map((add) {
                                    return WaterCapsuleButton(
                                      label: '+$add',
                                      enabled: !_busy && _volume <= _kVolumeMax - add,
                                      onTap: () => _nudgeVolume(add),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    WaterGradientCtaButton(
                      enabled: _dirty,
                      busy: _busy,
                      onTap: _save,
                      label: 'Save changes',
                    ),
                    const SizedBox(height: 10),
                    _MinimalDeleteRow(
                      enabled: !_busy,
                      onTap: _confirmDelete,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MinimalDeleteRow extends StatelessWidget {
  const _MinimalDeleteRow({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = WaterProgressIndicator.labelMuted.withValues(alpha: 0.88);
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(8),
          splashColor: muted.withValues(alpha: 0.12),
          highlightColor: muted.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: enabled ? muted : muted.withValues(alpha: 0.4),
                ),
                const SizedBox(width: 8),
                Text(
                  'Delete entry',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: enabled ? muted : muted.withValues(alpha: 0.4),
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
