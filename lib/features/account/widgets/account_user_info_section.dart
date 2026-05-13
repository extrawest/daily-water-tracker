import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_cubit.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_logout_ui_freeze.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_profile_header.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_user_display.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:image_picker/image_picker.dart';

class AccountUserInfoSection extends StatelessWidget {
  const AccountUserInfoSection({
    super.key,
    required this.signingOut,
    required this.logoutFreeze,
  });

  final bool signingOut;
  final AccountLogoutUiFreeze? logoutFreeze;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: InjectorModule.locator<FirestoreService>().watchUserProfile(),
      builder: (context, snapshot) {
        final freeze = logoutFreeze;
        if (signingOut && freeze != null) {
          return _FrozenProfileHeader(freeze: freeze);
        }

        final authService = InjectorModule.locator<AuthService>();
        final authUser = authService.currentUser;
        if (authUser == null) {
          return const SizedBox.shrink();
        }
        final profile = snapshot.data;

        final email = (profile?.email ?? authUser.email ?? '').trim();
        final displayName =
            (profile?.userName ?? accountDisplayNameFromUser(authUser)).trim();
        final avatarUrl = ((profile?.photoUrl ?? authUser.photoURL) ?? '')
            .trim();
        final hasAnyPhoto = avatarUrl.isNotEmpty;
        final hasCustomPhoto = (profile?.photoId ?? '').trim().isNotEmpty;
        final isEditable = !hasAnyPhoto || hasCustomPhoto;

        return Builder(
          builder: (context) {
            context.watch<AccountCubit>();
            final isPhotoLoading = context
                .read<AccountCubit>()
                .displayAccount
                .isPhotoBusy;
            return AccountProfileHeader(
              displayName: displayName.isEmpty ? 'User' : displayName,
              email: email.isEmpty ? '-' : email,
              photoUrl: avatarUrl.isEmpty ? null : avatarUrl,
              isPhotoLoading: isPhotoLoading,
              isEditable: isEditable,
              onChooseFromGallery: () {
                context.read<AccountCubit>().pickAndUploadPhoto(
                  source: ImageSource.gallery,
                );
              },
              onTakePhoto: () {
                context.read<AccountCubit>().pickAndUploadPhoto(
                  source: ImageSource.camera,
                );
              },
              onRemovePhoto: hasCustomPhoto
                  ? () => context.read<AccountCubit>().removePhoto()
                  : null,
            );
          },
        );
      },
    );
  }
}

class _FrozenProfileHeader extends StatelessWidget {
  const _FrozenProfileHeader({required this.freeze});

  final AccountLogoutUiFreeze freeze;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AccountProfileHeader(
        displayName: freeze.displayName.isEmpty ? 'User' : freeze.displayName,
        email: freeze.email.isEmpty ? '-' : freeze.email,
        photoUrl: freeze.photoUrl,
        isPhotoLoading: false,
        isEditable: freeze.isEditable,
        onChooseFromGallery: () {},
        onTakePhoto: () {},
        onRemovePhoto: freeze.hasCustomPhoto ? () {} : null,
      ),
    );
  }
}
