import 'dart:io';

import 'package:flutter/material.dart';

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    required this.size,
    required this.fallbackIcon,
    this.imageUrl,
    this.imageFile,
    this.backgroundColor,
    this.foregroundColor,
    this.border,
  });

  final double size;
  final IconData fallbackIcon;
  final String? imageUrl;
  final File? imageFile;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = imageUrl?.trim();

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? scheme.primary.withValues(alpha: 0.12),
        border: border,
      ),
      child: imageFile != null
          ? Image.file(imageFile!, fit: BoxFit.cover)
          : url == null || url.isEmpty
              ? _FallbackIcon(
                  icon: fallbackIcon,
                  color: foregroundColor ?? scheme.primary,
                  size: size,
                )
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _FallbackIcon(
                    icon: fallbackIcon,
                    color: foregroundColor ?? scheme.primary,
                    size: size,
                  ),
                ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon({
    required this.icon,
    required this.color,
    required this.size,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(icon, color: color, size: size * 0.5);
  }
}
