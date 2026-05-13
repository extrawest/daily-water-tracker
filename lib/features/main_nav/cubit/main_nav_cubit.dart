import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';

enum MainTab { statistics, home, account }

class MainNavState extends Equatable {
  const MainNavState({
    required this.tab,
    this.accountSigningOutMask = false,
  });

  final MainTab tab;
  final bool accountSigningOutMask;

  @override
  List<Object?> get props => [tab, accountSigningOutMask];
}

class MainNavCubit extends Cubit<MainNavState> {
  MainNavCubit({MainTab initialTab = MainTab.home})
    : super(MainNavState(tab: initialTab));

  void select(MainTab tab) {
    emit(MainNavState(tab: tab));
  }

  void setAccountSigningOutMask(bool value) {
    emit(MainNavState(tab: state.tab, accountSigningOutMask: value));
  }

  void showAddComingSoon(BuildContext context) {
    AppSnackBar.showInfo(
      context,
      title: 'Coming soon',
      message: 'Add drink',
    );
  }
}
