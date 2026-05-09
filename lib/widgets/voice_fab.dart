import 'dart:ui';

import 'package:flutter/material.dart';

import '../screens/shared/voice_interface_sheet.dart';
import '../theme/app_colors.dart';

class VoiceFab extends StatefulWidget {
  const VoiceFab({
    super.key,
    this.barrierColor,
    this.glassmorphism = false,
    this.size = 64,
  });

  final Color? barrierColor;
  final bool glassmorphism;
  final double size;

  @override
  State<VoiceFab> createState() => _VoiceFabState();
}

class _VoiceFabState extends State<VoiceFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_isPressed == value) {
      return;
    }
    setState(() => _isPressed = value);
  }

  void _openVoiceInterface() {
    _setPressed(false);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: widget.barrierColor,
      builder: (_) => const VoiceInterfaceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tappableFab = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: _openVoiceInterface,
      child: Semantics(
        button: true,
        label: 'Open voice assistant',
        child: SizedBox(
          width: widget.size + 24,
          height: widget.size + 24,
          child: Center(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return AnimatedScale(
                  scale: _isPressed ? 0.88 : 1.0,
                  duration: const Duration(milliseconds: 90),
                  curve: Curves.easeOut,
                  child: Transform.scale(
                    scale: _pulseAnimation.value,
                    child: child,
                  ),
                );
              },
              child: _FabSurface(
                size: widget.size,
                glassmorphism: widget.glassmorphism,
              ),
            ),
          ),
        ),
      ),
    );

    if (!widget.glassmorphism) {
      return tappableFab;
    }

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: tappableFab,
      ),
    );
  }
}

class _FabSurface extends StatelessWidget {
  const _FabSurface({required this.size, required this.glassmorphism});

  final double size;
  final bool glassmorphism;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.1,
          colors: [AppColors.primary, AppColors.primaryContainer],
        ),
        border: glassmorphism
            ? Border.all(color: Colors.white.withValues(alpha: 0.22))
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.30),
            blurRadius: 24,
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.mic, color: Colors.white, size: 28),
    );
  }
}
