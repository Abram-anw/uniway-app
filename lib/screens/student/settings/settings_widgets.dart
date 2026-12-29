import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';

class SettingsInfoBanner extends StatelessWidget {
  final String icon;
  final Color color;
  final Color bg;
  final String text;

  const SettingsInfoBanner({
    super.key,
    required this.icon,
    required this.color,
    required this.bg,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final adaptedBg = AppColors.isDarkMode ? AppColors.softBlue : bg;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: adaptedBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AppIcon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 11,
                height: 1.7,
                color: AppColors.textSub,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsSuccessMessage extends StatelessWidget {
  final String text;

  const SettingsSuccessMessage({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.isDarkMode
            ? AppColors.softSuccess
            : AppColors.successLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const AppIcon('checkCircle', size: 18, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 11,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final VoidCallback onToggleVisibility;
  final String? Function(String?) validator;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.obscureText,
    required this.onToggleVisibility,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textSub,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text),
          decoration: settingsInputDecoration(
            hint: '••••••••',
            icon: 'lock',
          ).copyWith(
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: AppIcon(
                obscureText ? 'eye' : 'eyeOff',
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

InputDecoration settingsInputDecoration({
  required String hint,
  required String icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.cairo(
      fontSize: 11,
      color: AppColors.textMuted,
    ),
    prefixIcon: Padding(
      padding: const EdgeInsets.all(12),
      child: AppIcon(icon, size: 18, color: AppColors.textMuted),
    ),
    filled: true,
    fillColor: AppColors.bg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
    ),
  );
}
