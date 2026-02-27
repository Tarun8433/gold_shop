import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gold_admin/theme/app_colors.dart';

Widget buildIconButton(
  BuildContext context,
  IconData icon,
  VoidCallback onPressed, {
  Color? color,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Get.isDarkMode ? AppColors.darkAccent : Colors.white,
      borderRadius: BorderRadius.circular(100),
      boxShadow: [
        BoxShadow(
          color: color ?? AppColors.lightAccent.withValues(alpha: 0.3),
          blurRadius: 18,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: IconButton(
      icon: Icon(icon, color: AppColors.text(context)),
      onPressed: onPressed,
    ),
  );
}
