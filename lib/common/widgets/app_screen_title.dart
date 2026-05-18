import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/theme/text_styles.dart';

class AppScreenTitle extends StatelessWidget {
  const AppScreenTitle({
    super.key,
    required this.title,
    this.centered = false,
  });

  final String title;
  final bool centered;

  /// Screen header typography (Account body title, pushed-route AppBar titles).
  static TextStyle? headerStyle(BuildContext context) {
    final theme = Theme.of(context);
    return AppTypography.screenHeader(
      theme.textTheme,
      theme.colorScheme.onSurface,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Align(
        alignment: centered ? Alignment.center : Alignment.centerLeft,
        child: Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: headerStyle(context),
        ),
      ),
    );
  }
}
