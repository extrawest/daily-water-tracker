import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_sheet.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class AccountProfileHeader extends StatelessWidget {
  const AccountProfileHeader({
    super.key,
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.isPhotoLoading,
    required this.isEditable,
    required this.onChooseFromGallery,
    required this.onTakePhoto,
    required this.onRemovePhoto,
  });

  final String displayName;
  final String email;
  final String? photoUrl;
  final bool isPhotoLoading;
  final bool isEditable;

  final VoidCallback onChooseFromGallery;
  final VoidCallback onTakePhoto;
  final VoidCallback? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = (photoUrl ?? '').trim().isNotEmpty;
    final canInteract = isEditable && !isPhotoLoading;

    return _Card(
      child: Row(
        children: [
          _Avatar(
            photoUrl: photoUrl,
            isLoading: isPhotoLoading,
            isEditable: isEditable,
            onEditTap: canInteract
                ? () => _showAvatarActions(context, hasPhoto: hasPhoto)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAvatarActions(BuildContext context, {required bool hasPhoto}) {
    showAppBottomSheet<void>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppBottomSheetTitle('Profile photo'),
          AppBottomSheetAction(
            icon: Icons.photo_library_outlined,
            title: 'Choose from gallery',
            onTap: () {
              Navigator.of(context).pop();
              onChooseFromGallery();
            },
          ),
          AppBottomSheetAction(
            icon: Icons.photo_camera_outlined,
            title: 'Take a photo',
            onTap: () {
              Navigator.of(context).pop();
              onTakePhoto();
            },
          ),
          if (hasPhoto) ...[
            AppBottomSheetAction(
              icon: Icons.delete_outline,
              title: 'Remove photo',
              titleColor: Theme.of(context).colorScheme.error,
              onTap: () {
                Navigator.of(context).pop();
                if (onRemovePhoto != null) onRemovePhoto!();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.photoUrl,
    required this.isLoading,
    required this.isEditable,
    required this.onEditTap,
  });

  final String? photoUrl;
  final bool isLoading;
  final bool isEditable;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = (photoUrl ?? '').trim().isNotEmpty;

    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEditTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF68B5F4),
                      Color(0xFF028FE8),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: ClipOval(
                    child: ColoredBox(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          if (hasPhoto)
                            Positioned.fill(
                              child: Image.network(
                                photoUrl!,
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (_, __, ___) =>
                                    const _AvatarPlaceholder(),
                              ),
                            )
                          else
                            const Positioned.fill(child: _AvatarPlaceholder()),
                          if (isLoading)
                            Positioned.fill(
                              child: ColoredBox(
                                color: Colors.white.withValues(alpha: 0.60),
                                child: const SizedBox.shrink(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: isEditable
                ? Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 0,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onEditTap,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.08),
                          ),
                        ),
                        child: const Icon(
                          Icons.photo_camera_outlined,
                          size: 18,
                          color: brandBlue,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: appBackground,
      child: Icon(
        Icons.person_rounded,
        size: 36,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: child,
      ),
    );
  }
}
