import 'package:flutter/material.dart';
import 'package:business/theme/colors.dart';

class customRadioButton extends StatefulWidget {
  final String promotion_type;
  final double fee;
  final int duration;
  const customRadioButton({
    super.key,
    required this.duration,
    required this.fee,
    required this.promotion_type,
  });
  @override
  State<customRadioButton> createState() => _customRadioButtonState(
    promotion_type: this.promotion_type,
    fee: this.fee,
    duration: this.duration,
  );
}

class _customRadioButtonState extends State<customRadioButton> {
  final String promotion_type;
  final double fee;
  final int duration;
  _customRadioButtonState({
    required this.duration,
    required this.fee,
    required this.promotion_type,
  });

  double? selected;

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 150,
          width: size.width * 0.4,
          decoration: BoxDecoration(
            color: selected == fee ? Colors.purple : Colors.deepPurple,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: AppColor.shadowColor.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 1,
                offset: Offset(1, 1), // changes position of shadow
              ),
            ],
          ),
          child: promotion_dd_type(promotion_type, fee, duration),
        ),
        //Positioned(top: 100, left: 0, right: 0, child: _buildAddButton())
      ],
    );
  }

  Widget promotion_dd_type(String promotion_type, double fee, int duration) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          selected = fee;
        });
      },
      child: Column(
        children: [
          const SizedBox(height: 25),
          Center(
            child: Text(
              "${duration} UNITS TOBE SOLD",
              style: TextStyle(
                color: AppColor.secondary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "GHS${fee}",
            style: TextStyle(
              color: AppColor.secondary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColor.secondary,
        shape: BoxShape.circle,
        border: Border.all(),
      ),
      child: Icon(Icons.add),
    );
  }
}
