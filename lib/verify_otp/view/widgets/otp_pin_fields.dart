import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../viewmodel/verify_otp_viewmodel.dart';

/// Responsive 6-box OTP input row with auto-advance, backspace, and paste support.
class OtpPinFields extends StatefulWidget {
  const OtpPinFields({
    super.key,
    required this.viewModel,
    this.onCompleted,
  });

  final VerifyOtpViewModel viewModel;
  final VoidCallback? onCompleted;

  @override
  State<OtpPinFields> createState() => _OtpPinFieldsState();
}

class _OtpPinFieldsState extends State<OtpPinFields> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  int get _length => widget.viewModel.screenData.otpLength;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (index) {
      return TextEditingController(text: widget.viewModel.state.digits[index]);
    });
    _focusNodes = List.generate(_length, (index) {
      return FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      );
    });
    widget.viewModel.addListener(_syncControllersFromViewModel);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncControllersFromViewModel);
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncControllersFromViewModel() {
    final digits = widget.viewModel.state.digits;
    for (var i = 0; i < _length; i++) {
      if (_controllers[i].text != digits[i]) {
        _controllers[i].value = TextEditingValue(
          text: digits[i],
          selection: TextSelection.collapsed(offset: digits[i].length),
        );
      }
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      widget.viewModel.updateDigit(index - 1, '');
      _focusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 1) {
      widget.viewModel.applyPastedOtp(digitsOnly, startIndex: index);
      final targetIndex = (index + digitsOnly.length).clamp(0, _length - 1);
      if (widget.viewModel.state.isComplete) {
        _focusNodes[targetIndex].unfocus();
        widget.onCompleted?.call();
      } else {
        _focusNodes[targetIndex].requestFocus();
      }
      return;
    }

    widget.viewModel.updateDigit(index, digitsOnly);
    if (digitsOnly.isNotEmpty) {
      if (index < _length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else if (widget.viewModel.state.isComplete) {
        _focusNodes[index].unfocus();
        widget.onCompleted?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.viewModel.state;
    final hasError = state.errorMessage != null;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gap = (screenWidth * 0.022).clamp(6.0, 12.0);
    final boxHeight = AppFont.sp(context, 54).clamp(46.0, 62.0);
    final fontSize = AppFont.sp(context, 22).clamp(18.0, 26.0);

    return Row(
      children: List.generate(_length * 2 - 1, (slot) {
        if (slot.isOdd) {
          return SizedBox(width: gap);
        }
        final index = slot ~/ 2;
        return Expanded(
          child: AnimatedBuilder(
            animation: _focusNodes[index],
            builder: (context, _) {
              final isFocused = _focusNodes[index].hasFocus;
              final borderColor = hasError
                  ? AppColor.danger
                  : (isFocused ? AppColor.primary : AppColor.line);
              final borderWidth = (isFocused || hasError) ? 1.8 : 1.2;

              return SizedBox(
                height: boxHeight,
                child: TextField(
                  key: Key('otp_box_$index'),
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  enabled: !state.isLocked && !state.isSubmitting,
                  textAlign: TextAlign.center,
                  textAlignVertical: TextAlignVertical.center,
                  keyboardType: TextInputType.number,
                  textInputAction: index == _length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  maxLength: _length,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppFont.title(
                    context,
                    color: AppColor.ink,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: fontSize),
                  onChanged: (value) => _onChanged(index, value),
                  onSubmitted: (_) {
                    if (index == _length - 1) {
                      widget.onCompleted?.call();
                    }
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: borderColor,
                        width: borderWidth,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: borderColor,
                        width: borderWidth,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColor.line),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
