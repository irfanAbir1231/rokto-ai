import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class VoiceInterfaceSheet extends StatefulWidget {
  const VoiceInterfaceSheet({super.key});

  @override
  State<VoiceInterfaceSheet> createState() => _VoiceInterfaceSheetState();
}

class _VoiceInterfaceSheetState extends State<VoiceInterfaceSheet> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.only(top: 12, bottom: 40, left: 20, right: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            width: 48,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 40),
          
          // Animation Area
          SizedBox(
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple Rings
                _buildRipple(1.0),
                _buildRipple(1.3),
                _buildRipple(1.6),
                
                // Central Mic Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mic,
                    color: AppColors.onPrimary,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Transcription Text
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppColors.onSurface, AppColors.primary, AppColors.onSurface],
              stops: [0.0, 0.5, 1.0],
            ).createShader(bounds),
            child: Text(
              '"Find donors near me..."',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white, // Required for ShaderMask
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              Text(
                'Rokto AI is listening',
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Suggestion Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChip('"I need O+ blood urgently"'),
                const SizedBox(width: 12),
                _buildChip('"Check my donation history"'),
                const SizedBox(width: 12),
                _buildChip('"Where is the nearest center?"'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Close Button
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfaceContainerHigh,
              foregroundColor: AppColors.onSurface,
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRipple(double scale) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final currentScale = 1.0 + (_pulseAnimation.value - 1.0) * scale;
        final opacity = (1.5 - _pulseAnimation.value).clamp(0.0, 1.0);
        return Container(
          width: 64 * currentScale,
          height: 64 * currentScale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryContainer.withOpacity(0.1 * opacity),
            border: Border.all(
              color: AppColors.primaryContainer.withOpacity(0.2 * opacity),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceContainerHighest),
      ),
      child: Text(
        text,
        style: GoogleFonts.lexend(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
