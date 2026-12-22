import 'package:flutter/material.dart';

/// Sleek, compact WhatsApp action button with smooth hover, press, and tap
/// micro-interactions and subtle elevation aligned with the brand palette.
class CompactWhatsAppButton extends StatefulWidget {
  final String label;
  final Color baseColor;
  final Color hoverColor;
  final VoidCallback onPressed;

  const CompactWhatsAppButton({
    super.key,
    required this.label,
    this.baseColor = const Color(0xFF1FA855),
    this.hoverColor = const Color(0xFF25C263),
    required this.onPressed,
  });

  @override
  State<CompactWhatsAppButton> createState() => _CompactWhatsAppButtonState();
}

class _CompactWhatsAppButtonState extends State<CompactWhatsAppButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0);
    final Color bgColor = _isHovered ? widget.hoverColor : widget.baseColor;

    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(
          0.0,
          _isHovered && !_isPressed ? -1.5 : 0.0,
          0.0,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: Colors.white.withAlpha(_isHovered ? 130 : 75),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(
                _isPressed ? 20 : (_isHovered ? 48 : 30),
              ),
              blurRadius: _isPressed ? 4 : (_isHovered ? 12 : 7),
              offset: Offset(0, _isPressed ? 1 : (_isHovered ? 4 : 2.5)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            splashColor: Colors.white.withAlpha(45),
            highlightColor: Colors.white.withAlpha(25),
            onHover: (hovered) => setState(() => _isHovered = hovered),
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chat_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
