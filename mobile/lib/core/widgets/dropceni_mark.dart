import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DropCeniMark extends StatelessWidget {
  const DropCeniMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [AppColors.blueLight, AppColors.blue],
        ),
      ),
      alignment: Alignment.center,
      child: const Text(
        'D',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 26),
      ),
    );
  }
}
