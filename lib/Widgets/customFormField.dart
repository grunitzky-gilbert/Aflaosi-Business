import 'package:flutter/material.dart';

class CustomFormField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final  Function onPress;
  final Icons IconButton;

  CustomFormField({required this.label, this.isRequired = false,required this.onPress,required this.IconButton});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Handle tap to show options
        onPress();
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: isRequired ? Colors.red : Colors.grey,
            width: isRequired ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        width: (MediaQuery.of(context).size.width / 2) - 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            if (isRequired)
              Text(
                'This field is required',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}