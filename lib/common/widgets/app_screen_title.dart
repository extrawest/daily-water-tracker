import 'package:flutter/material.dart';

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
    return Theme.of(context).textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.05,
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
