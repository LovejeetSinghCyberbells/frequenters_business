import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const CustomBackButton({
    super.key,
    this.onPressed,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      constraints: const BoxConstraints(), 
      padding: const EdgeInsets.all(8), 
      icon: Image.asset(
        'assets/images/back_arrow.png',
        width: size,
        height: size,
      ),
      onPressed: onPressed ?? () => Navigator.pop(context),
    );
  }
}