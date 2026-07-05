import 'package:flutter/material.dart';

class HeaderBackground extends StatelessWidget {
  const HeaderBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -110,
      left: -350,
      right: -350,
      bottom: 0,
      child: Image.asset(
        'assets/lectures_header.png',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
    );
  }
}
