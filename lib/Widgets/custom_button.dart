import 'package:business/theme/palette.dart';
import 'package:flutter/material.dart';

/// Customized button to be used in whole app.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const CustomButton({Key? key, required this.text, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.deepPurple,
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Palette.bg),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: Colors.white)),
    );
  }
}
