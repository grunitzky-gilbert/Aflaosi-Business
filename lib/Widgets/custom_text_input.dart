import 'package:flutter/material.dart';
import 'package:business/theme/palette.dart';

/// Custom user input
class CustomTextInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isRequired;
  final  Function onPress;

  const CustomTextInput(
      {Key? key, required this.label, this.isRequired = false,required this.onPress,required this.controller})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: TextFormField(
        obscureText: false,
        cursorColor: Palette.cursor,
        decoration: InputDecoration(
            filled: true,
            labelText: label,
            labelStyle: TextStyle(color: Palette.txtInput),
            enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
              color: Palette.txtInputBorder,
            )),
            focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
              color: Palette.cursor,
            ))),
        controller: controller,
        style: TextStyle(color: Palette.font),
      ),
    );
  }
}
