import 'package:flutter/material.dart';

import '../../core/di/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/voice/voice_input.dart';

/// "Message Chingu" input. Empty: crimson microphone (tap to speak; the words
/// fill the box for the user to check and send). Typed: send.
class Composer extends StatefulWidget {
  const Composer({super.key, this.onSend, this.enabled = true, this.onAttach});

  final ValueChanged<String>? onSend;
  final bool enabled;
  final VoidCallback? onAttach;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _hasText = false;
  bool _listening = false;
  String _before = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    if (_listening) getIt<VoiceInput>().stop();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend?.call(text);
    _controller.clear();
  }

  Future<void> _voice() async {
    final voice = getIt.isRegistered<VoiceInput>() ? getIt<VoiceInput>() : null;
    if (_listening) {
      await voice?.stop();
      return;
    }
    _before = _controller.text.trim();
    final ok =
        voice != null &&
        await voice.start(
          onText: (words) {
            if (!mounted) return;
            final text = [_before, words].where((s) => s.isNotEmpty).join(' ');
            _controller.value = TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
          },
          onDone: () {
            if (mounted) setState(() => _listening = false);
          },
        );
    if (!mounted) return;
    if (ok) {
      setState(() => _listening = true);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'I can’t hear you right now. Check that Chingu may use the microphone and speech recognition in your phone’s settings.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom > 0 ? bottom : 16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _RoundButton(
              semantics: 'Add an attachment',
              background: AppColors.ivory,
              onTap: widget.onAttach,
              child: const Icon(
                Icons.add,
                color: AppColors.primaryText,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  style: AppText.composer,
                  cursorColor: AppColors.crimson,
                  decoration: InputDecoration(
                    hintText: _listening ? 'Listening…' : 'Message Chingu',
                    hintStyle: AppText.composer.copyWith(
                      color: AppColors.secondaryText,
                    ),
                    border: InputBorder.none,
                    counterText: '',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _hasText && !_listening
                ? _RoundButton(
                    semantics: 'Send message',
                    background: AppColors.crimson,
                    onTap: widget.enabled ? _send : null,
                    child: const Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  )
                : _RoundButton(
                    semantics: _listening
                        ? 'Stop listening'
                        : 'Speak to Chingu',
                    background: AppColors.crimson,
                    onTap: _voice,
                    child: Icon(
                      _listening ? Icons.stop_rounded : Icons.mic_none_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.semantics,
    required this.background,
    required this.child,
    this.onTap,
  });

  final String semantics;
  final Color background;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(dimension: 44, child: Center(child: child)),
        ),
      ),
    );
  }
}
