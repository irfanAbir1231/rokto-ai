import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/voice_ai_provider.dart';
import '../../theme/app_colors.dart';

class VoiceInterfaceSheet extends ConsumerStatefulWidget {
  const VoiceInterfaceSheet({super.key});

  @override
  ConsumerState<VoiceInterfaceSheet> createState() =>
      _VoiceInterfaceSheetState();
}

class _VoiceInterfaceSheetState extends ConsumerState<VoiceInterfaceSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onStatusChanged(VoiceAiStatus prev, VoiceAiStatus next) {
    if (next == VoiceAiStatus.listening) {
      _pulseController.repeat();
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceAiProvider);
    final notifier = ref.read(voiceAiProvider.notifier);

    ref.listen<VoiceAiState>(voiceAiProvider, (prev, next) {
      _onStatusChanged(
        prev?.status ?? VoiceAiStatus.idle,
        next.status,
      );
    });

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
          Container(
            width: 48,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (voiceState.status == VoiceAiStatus.listening) ...[
                  _buildRipple(1.0),
                  _buildRipple(1.3),
                  _buildRipple(1.6),
                ],
                _buildMicButton(voiceState, notifier),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildStatusText(voiceState),
          const SizedBox(height: 16),

          if (voiceState.status == VoiceAiStatus.responded &&
              voiceState.response.isNotEmpty)
            _buildResponseCard(voiceState.response),

          if (voiceState.status == VoiceAiStatus.error)
            _buildErrorCard(voiceState.error ?? 'Unknown error'),

          if (voiceState.status == VoiceAiStatus.idle) ...[
            const SizedBox(height: 16),
            _buildSuggestionChips(notifier),
          ],

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (voiceState.status != VoiceAiStatus.idle)
                TextButton.icon(
                  onPressed: () {
                    notifier.reset();
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reset'),
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  notifier.reset();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainerHigh,
                  foregroundColor: AppColors.onSurface,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMicButton(VoiceAiState state, VoiceAiNotifier notifier) {
    final isListening = state.status == VoiceAiStatus.listening;
    final isProcessing = state.status == VoiceAiStatus.processing;

    return GestureDetector(
      onTap: isProcessing
          ? null
          : isListening
              ? notifier.stopListening
              : notifier.startListening,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: isListening
              ? AppColors.primaryContainer
              : isProcessing
                  ? AppColors.surfaceContainerHigh
                  : AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isProcessing
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : Icon(
                isListening ? Icons.stop : Icons.mic,
                color: AppColors.onPrimary,
                size: 32,
              ),
      ),
    );
  }

  Widget _buildStatusText(VoiceAiState state) {
    final (text, subtitle) = switch (state.status) {
      VoiceAiStatus.idle => ('Tap mic to speak', 'Rokto AI is ready'),
      VoiceAiStatus.listening => (
          state.displayTranscript.isNotEmpty
              ? '"${state.displayTranscript}"'
              : 'Listening...',
          'Rokto AI is listening',
        ),
      VoiceAiStatus.processing => (
          '"${state.finalTranscript}"',
          'Processing...',
        ),
      VoiceAiStatus.responded => (
          '"${state.finalTranscript}"',
          'Rokto AI responded',
        ),
      VoiceAiStatus.error => ('Could not understand', 'Try again'),
    };

    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.onSurface, AppColors.primary, AppColors.onSurface],
            stops: [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
            const SizedBox(width: 8),
            Text(
              subtitle,
              style: GoogleFonts.lexend(
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResponseCard(String response) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              response,
              style: GoogleFonts.lexend(
                fontSize: 14,
                color: AppColors.onSurface,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _friendlyErrorMessage(error),
              style: GoogleFonts.lexend(
                fontSize: 13,
                color: AppColors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChips(VoiceAiNotifier notifier) {
    const chips = [
      'Find O+ donors near me',
      'Check my donation history',
      'Where is the nearest blood bank?',
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips
            .map(
              (text) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () async {
                    // Send chip text directly to Gemini — no mic needed
                    await notifier.sendText(text);
                  },
                  child: _buildChip('"$text"'),
                ),
              ),
            )
            .toList(),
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
          width: 72 * currentScale,
          height: 72 * currentScale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryContainer.withValues(alpha: 0.1 * opacity),
            border: Border.all(
              color: AppColors.primaryContainer.withValues(alpha: 0.2 * opacity),
            ),
          ),
        );
      },
    );
  }

  String _friendlyErrorMessage(String error) {
    if (error.contains('GEMINI_API_KEY')) {
      return 'AI not configured. Add a Gemini API key.';
    }
    if (error.contains('GROQ_API_KEY')) {
      return 'AI not configured. Add a Groq API key.';
    }
    if (error.contains('quota exhausted') ||
        error.contains('rate limit reached')) {
      return error;
    }
    if (error.contains('model not available') ||
        error.contains('model unavailable')) {
      return 'AI model unavailable. Check app configuration.';
    }
    if (error.contains('API key is invalid')) {
      return 'AI key is invalid or not allowed.';
    }
    return 'Could not process request. Try again.';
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
