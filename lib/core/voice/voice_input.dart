import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Turns speech into text on the phone. The microphone is used only while
/// the user has tapped to speak; nothing is recorded or uploaded by Chingu.
abstract class VoiceInput {
  /// Starts listening. Returns false when speech isn't available or the user
  /// said no to the microphone. [onText] gets the words so far; [onDone] is
  /// called once listening stops.
  Future<bool> start({
    required void Function(String text) onText,
    required VoidCallback onDone,
  });

  Future<void> stop();
}

class DeviceVoiceInput implements VoiceInput {
  final _speech = SpeechToText();
  VoidCallback? _onDone;
  bool? _ready;

  Future<bool> _init() async => _ready ??= await _speech.initialize(
    onStatus: (s) {
      if (s == SpeechToText.doneStatus ||
          s == SpeechToText.notListeningStatus) {
        _finish();
      }
    },
    onError: (e) {
      debugPrint('[Chingu] voice: ${e.errorMsg}');
      _finish();
    },
  );

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<bool> start({
    required void Function(String text) onText,
    required VoidCallback onDone,
  }) async {
    try {
      if (!await _init()) return false;
      _onDone = onDone;
      await _speech.listen(
        onResult: (r) => onText(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 3),
          listenFor: const Duration(seconds: 60),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('[Chingu] voice unavailable: $e');
      _onDone = null;
      return false;
    }
  }

  @override
  Future<void> stop() async {
    await _speech.stop();
    _finish();
  }
}
