import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DesignIconButton extends StatelessWidget {
  const DesignIconButton({
    super.key,
    required this.icon,
    required this.backgroundColor,
    this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip,
    this.iconColor,
  });

  const DesignIconButton.edit({
    super.key,
    required this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip = 'Edit',
  })  : icon = Icons.edit_outlined,
        backgroundColor = AppColors.tertiaryBlue,
        iconColor = null;

  const DesignIconButton.delete({
    super.key,
    required this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip = 'Delete',
  })  : icon = Icons.delete_outline,
        backgroundColor = AppColors.deleteRed,
        iconColor = null;

  const DesignIconButton.create({
    super.key,
    required this.onPressed,
    this.icon = Icons.add,
    this.size = 40,
    this.iconSize = 22,
    this.tooltip,
  })  : backgroundColor = AppColors.primaryTeal,
        iconColor = null;

  const DesignIconButton.secondary({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip,
  })  : backgroundColor = AppColors.gray100,
        iconColor = AppColors.textPrimary;

  final IconData icon;
  final Color backgroundColor;
  final Color? iconColor;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: iconColor ?? Colors.white,
        disabledBackgroundColor: backgroundColor.withValues(alpha: 0.5),
        disabledForegroundColor: (iconColor ?? Colors.white).withValues(alpha: 0.7),
        minimumSize: Size(size, size),
        fixedSize: Size(size, size),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size / 2),
        ),
      ),
      icon: Icon(icon, size: iconSize),
    );
  }
}

class DesignIconBadge extends StatelessWidget {
  const DesignIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}
