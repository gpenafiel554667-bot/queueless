import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'QueueLess logo',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(size * 0.27),
          ),
          child: Icon(Icons.confirmation_number,
              size: size * 0.55, color: Colors.white),
        ),
      );
}