import 'package:flutter/material.dart';

class StyledElevatedButton extends StatelessWidget {
  final Color gradientClr1;
  final Color gradientClr2;
  final String btnText;
  final VoidCallback onPressed;

  const StyledElevatedButton({
    super.key,
    required this.gradientClr1,
    required this.gradientClr2,
    required this.btnText,
    required this.onPressed
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        elevation: 2,
        backgroundColor: Colors.transparent, // make button bg transparent
        shadowColor: Colors.transparent,     // remove default shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30), // pill shape
        ),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              gradientClr1,
              // ,
              //
              gradientClr2
            ], // cyan → blue
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 50, minWidth: 200),
          child: Text(
            btnText,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}