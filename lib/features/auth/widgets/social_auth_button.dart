import 'package:flutter/material.dart';

enum SocialBrand { google, facebook, apple }

class SocialAuthButton extends StatelessWidget {
  final SocialBrand brand;
  final VoidCallback? onPressed;

  const SocialAuthButton({
    super.key,
    required this.brand,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final spec = _specFor(brand);
    final scheme = Theme.of(context).colorScheme;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: spec.background ?? scheme.surface,
        foregroundColor: spec.foreground ?? scheme.onSurface,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ).copyWith(
        elevation: const WidgetStatePropertyAll(0),
        overlayColor: WidgetStatePropertyAll(
          (spec.foreground ?? scheme.onSurface).withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _BrandMark(brand: brand),
          const SizedBox(width: 10),
          Text(spec.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _BrandSpec {
  final String label;
  final Color? background;
  final Color? foreground;

  const _BrandSpec({
    required this.label,
    this.background,
    this.foreground,
  });
}

_BrandSpec _specFor(SocialBrand brand) {
  switch (brand) {
    case SocialBrand.google:
      return const _BrandSpec(
        label: 'Continue with Google',
        background: Colors.white,
        foreground: Color(0xFF1F1F1F),
      );
    case SocialBrand.facebook:
      return const _BrandSpec(
        label: 'Continue with Facebook',
        background: Color(0xFF1877F2),
        foreground: Colors.white,
      );
    case SocialBrand.apple:
      return const _BrandSpec(
        label: 'Continue with Apple',
        background: Colors.black,
        foreground: Colors.white,
      );
  }
}

class _BrandMark extends StatelessWidget {
  final SocialBrand brand;

  const _BrandMark({required this.brand});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = switch (brand) {
      SocialBrand.google => const Color(0xFFF1F3F6),
      SocialBrand.facebook => Colors.white.withValues(alpha: 0.18),
      SocialBrand.apple => Colors.white.withValues(alpha: 0.18),
    };
    final fg = switch (brand) {
      SocialBrand.google => scheme.onSurface,
      SocialBrand.facebook => Colors.white,
      SocialBrand.apple => Colors.white,
    };
    final text = switch (brand) {
      SocialBrand.google => 'G',
      SocialBrand.facebook => 'f',
      SocialBrand.apple => '',
    };

    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 16,
          height: 1,
        ),
      ),
    );
  }
}
