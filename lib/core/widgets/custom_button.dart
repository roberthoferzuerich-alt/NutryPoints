import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DarkPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double height;
  final Color? backgroundColor;
  final Color? textColor;

  const DarkPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 46.0,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg =
        backgroundColor ??
        (isDark ? AppColors.darkPrimary : AppColors.darkButton);
    final resolvedFg =
        textColor ?? (isDark ? const Color(0xFF022C22) : Colors.white);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height < 44 ? 44 : height),
      child: SizedBox(
        height: height,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: resolvedBg,
            foregroundColor: resolvedFg,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(height / 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: resolvedFg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: resolvedFg,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CircularAddButton extends StatefulWidget {
  final VoidCallback onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;
  final String? tooltip;

  const CircularAddButton({
    super.key,
    required this.onPressed,
    this.size = 44.0,
    this.backgroundColor,
    this.iconColor,
    this.tooltip,
  });

  @override
  State<CircularAddButton> createState() => _CircularAddButtonState();
}

class _CircularAddButtonState extends State<CircularAddButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final baseBg =
        widget.backgroundColor ??
        (isDark ? AppColors.darkPrimaryContainer : AppColors.primaryLight);
    final hoverBg = isDark ? AppColors.primary : AppColors.primaryTint;
    final fg =
        widget.iconColor ?? (isDark ? AppColors.darkPrimary : AppColors.primary);

    final button = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: disableAnimations ? 1.0 : (_pressed ? 0.92 : (_hovered ? 1.06 : 1.0)),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.size < 44 ? 44 : widget.size,
          height: widget.size < 44 ? 44 : widget.size,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: _hovered ? hoverBg : baseBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: (isDark ? AppColors.darkPrimary : AppColors.primary)
                    .withValues(alpha: _hovered ? 0.45 : 0.18),
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: (v) => setState(() => _pressed = v),
                customBorder: const CircleBorder(),
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    color: _hovered && isDark ? Colors.white : fg,
                    size: widget.size * 0.52,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}

class CircularIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double size;
  final String? tooltip;

  const CircularIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 44.0,
    this.tooltip,
  });

  @override
  State<CircularIconButton> createState() => _CircularIconButtonState();
}

class _CircularIconButtonState extends State<CircularIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final borderColor = isDark ? AppColors.darkPrimary : AppColors.darkButton;
    final fg = isDark ? AppColors.darkPrimary : AppColors.darkButton;

    final btn = AnimatedScale(
      scale: disableAnimations ? 1.0 : (_pressed ? 0.92 : 1.0),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        width: widget.size < 44 ? 44 : widget.size,
        height: widget.size < 44 ? 44 : widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceSubtle,
          border: Border.all(color: borderColor, width: 2.0),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            customBorder: const CircleBorder(),
            child: Center(
              child: Icon(
                widget.icon,
                color: fg,
                size: widget.size * 0.52,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}
