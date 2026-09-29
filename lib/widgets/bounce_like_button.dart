import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tombol Love dengan animasi bounce scale (0.8 -> 1.3 -> 1.0) dan transisi warna
class BounceLikeButton extends StatefulWidget {
  final bool isLiked;
  final int likeCount;
  final VoidCallback onToggle;
  final double iconSize;
  final double fontSize;
  final bool showZeroCount;
  final Color activeColor;
  final Color inactiveColor;

  const BounceLikeButton({
    super.key,
    required this.isLiked,
    required this.likeCount,
    required this.onToggle,
    this.iconSize = 20,
    this.fontSize = 13,
    this.showZeroCount = true,
    this.activeColor = AppTheme.likeActiveColor,
    this.inactiveColor = AppTheme.textSecondary,
  });

  @override
  State<BounceLikeButton> createState() => _BounceLikeButtonState();
}

class _BounceLikeButtonState extends State<BounceLikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Animasi scale bounce 0.8 -> 1.3 -> 1.0 (±300ms)
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.8)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.8, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
    ]).animate(_controller);

    _colorAnimation = ColorTween(
      begin: widget.inactiveColor,
      end: widget.activeColor,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isLiked) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant BounceLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLiked != oldWidget.isLiked) {
      if (widget.isLiked) {
        _controller.forward(from: 0.0);
      } else {
        _controller.reverse(from: 1.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLiked = widget.isLiked;
    final bool showCount = widget.showZeroCount || widget.likeCount > 0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: _handleTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 6.0,
          vertical: 4.0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final currentColor = _colorAnimation.value ??
                    (isLiked ? widget.activeColor : widget.inactiveColor);
                return Transform.scale(
                  scale: _controller.isAnimating ? _scaleAnimation.value : 1.0,
                  child: Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: widget.iconSize,
                    color: currentColor,
                  ),
                );
              },
            ),
            if (showCount) ...[
              const SizedBox(width: 5),
              Text(
                '${widget.likeCount}',
                style: TextStyle(
                  color: isLiked ? widget.activeColor : widget.inactiveColor,
                  fontWeight: isLiked ? FontWeight.bold : FontWeight.w500,
                  fontSize: widget.fontSize,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
