import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              AppLogo(),
              SizedBox(height: 16),
              Text('QueueLess',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('Skip the line, not the service.',
                  style: TextStyle(color: AppColors.muted)),
              SizedBox(height: 24),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ],
          ),
        ),
      );
}