import 'package:flutter/material.dart';

class SocialLoginWidget extends StatelessWidget {
  final String imageUrl;
  final VoidCallback onTap;

  const SocialLoginWidget({
    super.key,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          shape: BoxShape.circle,
        ),
        child: Image.asset(imageUrl, height: 30),
      ),
    );
  }
}
