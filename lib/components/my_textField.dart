import 'package:flutter/material.dart';

//// Custom TextField
class MyTextfield extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final double? width;
  final double? height;
  const MyTextfield({
    required this.hintText,
    this.controller,
    this.width,
    this.height,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue),
      ),
      child: TextField(
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 10),
          hintText: hintText,
        ),
        controller: controller,
      ),
    );
  }
}
