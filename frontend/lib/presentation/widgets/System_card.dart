import 'package:flutter/material.dart';
import 'package:frontend/core/theme/system_colors.dart';

class SystemCard extends StatelessWidget {
  final Widget? child;

  const SystemCard({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: SystemColors.panelBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: SystemColors.neonCyan,
          width: 1
        ),
        boxShadow: [
          BoxShadow(
            color: SystemColors.neonCyanDim,
            blurRadius: 8,
            spreadRadius: 0,
          )
        ],
      ),

      child: child,
    );
    throw UnimplementedError();
  }


}