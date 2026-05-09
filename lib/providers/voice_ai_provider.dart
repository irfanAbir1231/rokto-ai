import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai/voice_ai_service.dart';

enum VoiceAiStatus { idle, listening, processing, responded, error }

class VoiceAiState {
  const VoiceAiState({
    this.status = VoiceAiStatus.idle,
    this.partialTranscript = '',
    this.finalTranscript = '',
    this.response = '',
    this.error,
  });

  final VoiceAiStatus status;
  final String partialTranscript;
  final String finalTranscript;
  final String response;
  final String? error;

  String get displayTranscript =>
      finalTranscript.isNotEmpty ? finalTranscript : partialTranscript;

  VoiceAiState copyWith({
    VoiceAiStatus? status,
    String? partialTranscript,
    String? finalTranscript,
    String? response,
    String? error,
  }) =>
      VoiceAiState(
        status: status ?? this.status,
        partialTranscript: partialTranscript ?? this.partialTranscript,
        finalTranscript: finalTranscript ?? this.finalTranscript,
        response: response ?? this.response,
        error: error ?? this.error,
      );
}

class VoiceAiNotifier extends Notifier<VoiceAiState> {
  late VoiceAiService _service;

  @override
  VoiceAiState build() {
    _service = ref.watch(voiceAiServiceProvider);
    return const VoiceAiState();
  }

  Future<void> startListening() async {
    state = const VoiceAiState(status: VoiceAiStatus.listening);
    try {
      await _service.startListening(
        onPartialResult: (partial) {
          state = state.copyWith(partialTranscript: partial);
        },
        onFinalResult: (final_) async {
          final text = final_.trim();
          if (text.isEmpty) {
            state = state.copyWith(status: VoiceAiStatus.idle);
            return;
          }
          if (state.status == VoiceAiStatus.processing &&
              state.finalTranscript.trim() == text) {
            return;
          }
          state = state.copyWith(
            finalTranscript: text,
            status: VoiceAiStatus.processing,
          );
          await _queryAi(text);
        },
      );
    } catch (e) {
      state = state.copyWith(
        status: VoiceAiStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<void> stopListening() async {
    await _service.stopListening();
    if (state.status == VoiceAiStatus.listening) {
      final text = state.partialTranscript.trim();
      if (text.isNotEmpty) {
        state = state.copyWith(
          finalTranscript: text,
          status: VoiceAiStatus.processing,
        );
        await _queryAi(text);
      } else {
        state = state.copyWith(status: VoiceAiStatus.idle);
      }
    }
  }

  Future<void> _queryAi(String text) async {
    if (text.trim().isEmpty) {
      state = state.copyWith(status: VoiceAiStatus.idle);
      return;
    }
    try {
      final response = await _service.sendToAi(text);
      state = state.copyWith(
        response: response,
        status: VoiceAiStatus.responded,
      );
    } catch (e) {
      state = state.copyWith(
        status: VoiceAiStatus.error,
        error: e.toString(),
      );
    }
  }

  void reset() => state = const VoiceAiState();

  /// Send text directly to the AI service without going through speech recognition.
  /// Used by suggestion chips in the Voice interface sheet.
  Future<void> sendText(String text) async {
    if (text.trim().isEmpty) return;
    state = state.copyWith(
      finalTranscript: text,
      partialTranscript: '',
      status: VoiceAiStatus.processing,
    );
    await _queryAi(text);
  }
}

final voiceAiServiceProvider = Provider<VoiceAiService>(
  (ref) => VoiceAiService(),
);

final voiceAiProvider = NotifierProvider<VoiceAiNotifier, VoiceAiState>(
  VoiceAiNotifier.new,
);
