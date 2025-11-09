import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Widget customtextField({
  required TextEditingController controller,
  required String hintText,
  required Icon prefixIcon,
  required bool isObscureText,
  TextInputType keyboard = TextInputType.text,
  required String? Function(String?)? validator,
  TextStyle? hintStyle,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboard,
    obscureText: isObscureText,
    validator: validator,
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: hintStyle,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40.0),
        borderSide: const BorderSide(width: 0, style: BorderStyle.none),
      ),
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      fillColor: Colors.grey[300],
    ),
  );
}

Widget customTextFieldProduct({
  required String hintText,
  required Icon prefixIcon,
  required bool obscureText,
  TextInputType textInputType = TextInputType.text,
  int maxLines = 1,
  String initialValue = '',
  List<TextInputFormatter>? inputFormatters,
  required String? Function(String?)? validator,
  required Function(String?)? onSaved,
}) {
  return TextFormField(
    keyboardType: textInputType,
    inputFormatters:inputFormatters,
    maxLines: maxLines,
    autofocus: false,
    enableSuggestions: false,
    initialValue: initialValue,
    autocorrect: false,
    obscureText: obscureText,
    decoration: InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40),
        borderSide: const BorderSide(width: 0, style: BorderStyle.none),
      ),
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      fillColor: Colors.grey[300],
    ),
    validator: validator,
    onSaved: onSaved,
  );
}
