import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../theme/theme2.dart';
import 'customTextField.dart';

class PasswordTextField extends StatefulWidget {
  const PasswordTextField(
      {super.key, required this.controller, this.hint = 'Enter Password'});

  final ObscuringTextEditingController controller;
  final String hint;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool obscureText = true;

  @override
  void initState() {
    super.initState();
  }

  void _toggleObscureText() {
    setState(() {
      widget.controller.changeObscuringText();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      // enableInteractiveSelection: false,
      key: UniqueKey(),
      controller: widget.controller,
      iconPath: 'assets/icons/pwd.svg',
      hintText: widget.hint,
      enableSuggestions: false,
      autocorrect: false,
      suffixIcon: IconButton(
        icon: Icon(
          obscureText ? Icons.visibility : Icons.visibility_off,
          color: Provider.of<ThemeNotifier>(context)
              .currentTheme
              .textfieldHintColor,
          size: 16.minSp,
        ),
        onPressed: _toggleObscureText,
      ),
    );
  }
}

class ObscuringTextEditingController extends TextEditingController {
  bool isObscuring = true;

  void changeObscuringText() {
    isObscuring = !isObscuring;
    notifyListeners();
  }

  String getText() {
    return text;
  }

  @override
  TextSpan buildTextSpan(
      {required BuildContext context,
      TextStyle? style,
      required bool withComposing}) {
    var displayValue = isObscuring ? '•' * text.length : text;
    if (!value.composing.isValid || !withComposing) {
      return TextSpan(style: style, text: displayValue);
    }
    final TextStyle? composingStyle = style?.merge(
      const TextStyle(decoration: TextDecoration.underline),
    );
    return TextSpan(
      style: style,
      children: <TextSpan>[
        TextSpan(text: value.composing.textBefore(displayValue)),
        TextSpan(
          style: composingStyle,
          text: value.composing.textInside(displayValue),
        ),
        TextSpan(text: value.composing.textAfter(displayValue)),
      ],
    );
  }
}
