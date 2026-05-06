import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/remote_config/models/issue_disclaimer.dart';

class IssueDisclaimerWidget extends StatelessWidget {
  const IssueDisclaimerWidget({
    super.key,
    required this.disclaimer,
    this.margin = const EdgeInsets.fromLTRB(6, 6, 6, 14),
  });

  final IssueDisclaimer disclaimer;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final title = disclaimer.title?.trim();
    final description = disclaimer.description?.trim();
    if ((title == null || title.isEmpty) &&
        (description == null || description.isEmpty)) {
      return const SizedBox.shrink();
    }

    final palette = _paletteFor(disclaimer.level);

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border, width: 1),
        color: palette.bg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              palette.icon,
              size: 20,
              color: palette.border,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title.isNotEmpty)
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: palette.text,
                        ),
                  ),
                if (description != null && description.isNotEmpty) ...[
                  if (title != null && title.isNotEmpty)
                    const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: palette.textMuted,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

({Color bg, Color border, Color text, Color textMuted, IconData icon})
    _paletteFor(IssueDisclaimerLevel level) {
  switch (level) {
    case IssueDisclaimerLevel.warning:
      return (
        bg: const Color(0xFFFFF3E0),
        border: const Color(0xFFF59E0B),
        text: const Color(0xFF3B2B10),
        textMuted: const Color(0xFF5A4420),
        icon: Icons.warning_amber_rounded,
      );
    case IssueDisclaimerLevel.error:
      return (
        bg: const Color(0xFFFFEBEE),
        border: const Color(0xFFEF4444),
        text: const Color(0xFF3C1111),
        textMuted: const Color(0xFF5C1E1E),
        icon: Icons.error_outline_rounded,
      );
    case IssueDisclaimerLevel.neutral:
      return (
        bg: const Color(0xFFEFF6FF),
        border: const Color(0xFF3B82F6),
        text: const Color(0xFF102A43),
        textMuted: const Color(0xFF243B53),
        icon: Icons.info_outline_rounded,
      );
  }
}

