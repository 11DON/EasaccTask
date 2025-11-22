import 'package:flutter/material.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    //// Logo on login Page
    double logoSize = MediaQuery.of(context).size.width * 0.5;
    double iconSize = logoSize * 0.75;
    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Icon(Icons.vpn_key_rounded, color: Colors.white, size: iconSize),
      ),
    );
  }
}
