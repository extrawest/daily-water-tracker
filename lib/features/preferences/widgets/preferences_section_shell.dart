import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Same look as [ProfileSectionCard] with an optional info action top-right.
class PreferencesSectionShell extends StatelessWidget {
  const PreferencesSectionShell({
    super.key,
    required this.title,
    required this.onInfoTap,
    required this.child,
  });

  final String title;
  final VoidCallback onInfoTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onInfoTap,
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 2, 4, 8),
                    child: SvgPicture.asset(
                      icInfoSvg,
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
