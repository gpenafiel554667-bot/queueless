import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../ui/shared/connectivity_view_model.dart';
import '../theme/app_theme.dart';

/// Shows a banner at the top of the whole app when there is no internet.
class OfflineGate extends StatelessWidget {
  const OfflineGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().online;
    if (online) return child;
    return Column(children: [
      Material(
        color: AppColors.ink,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: const [
              Icon(Icons.cloud_off, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No internet. You can see saved data, but joining and queue actions need a connection.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ]),
          ),
        ),
      ),
      Expanded(
        child: MediaQuery.removePadding(
            context: context, removeTop: true, child: child),
      ),
    ]);
  }
}