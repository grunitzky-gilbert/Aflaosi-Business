import 'package:flutter/material.dart';

class ColorPalette extends StatelessWidget {
  final List<Color> colors;
  final Function(Color) onColorSelected;
  final Function(Color) isSelected;

  ColorPalette({
    required this.colors,
    required this.onColorSelected,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      children: colors.map((color) {
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected(color) ? Colors.black : Colors.white,
                width: 2,
              ),
              color: color,
            ),
          ),
        );
      }).toList(),
    );
  }
}