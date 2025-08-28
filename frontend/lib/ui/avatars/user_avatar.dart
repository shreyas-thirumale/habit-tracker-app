/// Circular user avatar with optional image and initials fallback.
import 'package:flutter/material.dart';

/// Displays a user avatar image or initials.
class UserAvatar extends StatelessWidget {
  /// Remote image URL, if available.
  final String? imageUrl;

  /// Display size in logical pixels.
  final double size;

  /// Fallback initials when image is not present.
  final String? initials;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.size = 40,
    this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(size);

    Widget child;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      child = ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(theme),
        ),
      );
    } else {
      child = _fallback(theme);
    }

    return Semantics(
      label: 'User avatar',
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _fallback(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(size),
      ),
      alignment: Alignment.center,
      child: Text(
        (initials ?? '').toUpperCase(),
        style: theme.textTheme.labelMedium,
      ),
    );
  }
}


