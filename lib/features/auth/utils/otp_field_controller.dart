import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bộ điều khiển các ô nhập OTP 6 chữ số, được sở hữu và giải phóng bởi ViewModel
/// để widget [AppOtpInput] luôn là StatelessWidget thuần túy.
class OtpFieldController {
  static const int length = 6;

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final List<FocusNode> listenerFocusNodes;
  final ValueChanged<String> onCodeChanged;

  OtpFieldController({required this.onCodeChanged})
    : controllers = List.generate(length, (_) => TextEditingController()),
      focusNodes = List.generate(length, (_) => FocusNode()),
      listenerFocusNodes = List.generate(
        length,
        (_) => FocusNode(skipTraversal: true),
      );

  String get code => controllers.map((c) => c.text).join();

  void handleTextChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.length > 1) {
      for (int i = 0; i < length; i++) {
        controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length >= length ? length - 1 : digits.length;
      focusNodes[nextIndex].requestFocus();
      onCodeChanged(code);
      return;
    }

    controllers[index].text = digits;
    if (digits.isNotEmpty) {
      controllers[index].selection = const TextSelection.collapsed(offset: 1);
      if (index < length - 1) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    onCodeChanged(code);
  }

  void handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        controllers[index].text.isEmpty &&
        index > 0) {
      controllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();
      onCodeChanged(code);
    }
  }

  void clearBoxes() {
    for (final c in controllers) {
      c.clear();
    }
  }

  void clear() {
    clearBoxes();
    onCodeChanged('');
  }

  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    for (final f in listenerFocusNodes) {
      f.dispose();
    }
  }
}
