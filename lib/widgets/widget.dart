import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:travel_app/theme.dart';

// ───────────────────────── Text field ─────────────────────────

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputAction? textInputAction;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.maxLines = 1,
    this.textInputAction,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      textInputAction: widget.textInputAction,
      style: const TextStyle(
          color: AppTheme.ink, fontWeight: FontWeight.w600, fontSize: 16),
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}

// ───────────────────────── Buttons ─────────────────────────

/// Chunky button that physically "presses down" onto its shadow.
class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color color;
  final Color textColor;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.color = AppTheme.violet,
    this.textColor = Colors.white,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    return Padding(
      padding: const EdgeInsets.only(right: 3, bottom: 3),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: 56,
          transform: Matrix4.translationValues(_down ? 3 : 0, _down ? 3 : 0, 0),
          decoration: BoxDecoration(
            color: widget.isLoading
                ? widget.color
                : (enabled ? widget.color : widget.color.withAlpha(130)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.ink, width: 2.5),
            boxShadow: _down ? [] : AppTheme.hardShadow(3),
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: widget.textColor),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: widget.textColor, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: TextStyle(
                          color: widget.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Decorations ─────────────────────────

class Blob extends StatelessWidget {
  final double size;
  final Color color;
  final bool outlined;
  const Blob(
      {super.key,
      required this.size,
      required this.color,
      this.outlined = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: outlined ? Border.all(color: AppTheme.ink, width: 2.5) : null,
        ),
      );
}

/// Slightly tilted app "sticker" used as the logo.
class HeaderIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  const HeaderIcon(this.icon, {super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppTheme.yellow,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: AppTheme.ink, width: 2.5),
          boxShadow: AppTheme.hardShadow(4),
        ),
        child: Icon(icon, size: size * 0.5, color: AppTheme.ink),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double radius;
  const Avatar(
      {super.key, required this.name, this.photoUrl = '', this.radius = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.ink, width: 3),
        boxShadow: AppTheme.hardShadow(4),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.pink,
        backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
        child: photoUrl.isEmpty
            ? Text(
                name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: radius * 0.9,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.ink,
                ),
              )
            : null,
      ),
    );
  }
}

/// Info row with a coloured sticker background.
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.ink, width: 2),
        boxShadow: AppTheme.hardShadow(3),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.ink, width: 2),
            ),
            child: Icon(icon, color: AppTheme.ink, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BouncyDots extends StatefulWidget {
  const BouncyDots({super.key});
  @override
  State<BouncyDots> createState() => _BouncyDotsState();
}

class _BouncyDotsState extends State<BouncyDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final t = math.sin(2 * math.pi * (_c.value - i * 0.14));
          final lift = (t + 1) / 2;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.translate(
              offset: Offset(0, -8 * lift),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: i == 1 ? AppTheme.yellow : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.ink, width: 2),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ───────────────────────── Page shell ─────────────────────────

/// Violet header with floating blobs + a lilac sheet that holds the content.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final IconData icon;
  final Widget? hero;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.icon = Icons.lock_open_rounded,
    this.hero,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            const Positioned(
                top: 0, left: 0, right: 0, height: 340, child: _Backdrop()),
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: canPop
                              ? const _BackChip()
                              : const SizedBox(height: 44),
                        ),
                        const SizedBox(height: 4),
                        hero ?? HeaderIcon(icon),
                        const SizedBox(height: 18),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withAlpha(225),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 36),
                  decoration: const BoxDecoration(
                    color: AppTheme.bg,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(36)),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.ink,
                          offset: Offset(0, -4),
                          blurRadius: 0),
                    ],
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();
  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        color: AppTheme.violet,
        child: const Stack(
          children: [
            Positioned(top: -46, right: -34, child: Blob(size: 170, color: AppTheme.pink)),
            Positioned(top: 120, left: -40, child: Blob(size: 110, color: AppTheme.mint)),
            Positioned(top: 52, right: 56, child: Blob(size: 26, color: AppTheme.yellow, outlined: true)),
            Positioned(top: 230, right: -18, child: Blob(size: 64, color: AppTheme.yellow)),
          ],
        ),
      ),
    );
  }
}

class _BackChip extends StatelessWidget {
  const _BackChip();
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.maybePop(context),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.ink, width: 2.5),
          boxShadow: AppTheme.hardShadow(2),
        ),
        child: const Icon(Icons.arrow_back_rounded, color: AppTheme.ink),
      ),
    );
  }
}

// ───────────────────────── Snackbar helper ─────────────────────────

void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? AppTheme.danger : AppTheme.ink,
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: error ? Colors.white : AppTheme.mint,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}