import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';

/// بطاقة قسم منظمة موحّدة لنماذج الطلبات الثلاثة.
class RequestFormSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String icon;
  final List<Widget> children;

  const RequestFormSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: AppIcon(icon, size: 16, color: AppColors.blue),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// حقل إدخال نصي/رقمي موحّد مع تسمية وعلامة إلزامي ورسالة خطأ.
class RequestTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool requiredField;
  final bool readOnly;
  final int maxLines;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextDirection? textDirection;

  const RequestTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.requiredField = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.errorText,
    this.onChanged,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: label, requiredField: requiredField, readOnly: readOnly),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            readOnly: readOnly,
            maxLines: maxLines,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            textDirection: textDirection,
            textAlign: TextAlign.right,
            style: GoogleFonts.cairo(
              fontSize: 12.5,
              color: readOnly ? AppColors.textSub : AppColors.text,
              fontWeight: readOnly ? FontWeight.w600 : FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              hintStyle: GoogleFonts.cairo(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
              errorStyle: GoogleFonts.cairo(
                fontSize: 10.5,
                color: AppColors.danger,
              ),
              filled: true,
              fillColor: readOnly
                  ? AppColors.border.withValues(alpha: 0.25)
                  : AppColors.bg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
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
                borderSide: BorderSide(
                  color: readOnly ? AppColors.border : AppColors.blue,
                  width: readOnly ? 1 : 1.4,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.danger, width: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// قائمة منسدلة موحّدة لنماذج الطلبات.
class RequestDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final bool requiredField;
  final String? hint;

  const RequestDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.requiredField = false,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: label, requiredField: requiredField),
          const SizedBox(height: 5),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            dropdownColor: AppColors.card,
            hint: hint == null
                ? null
                : Text(
                    hint!,
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
            style: GoogleFonts.cairo(
              fontSize: 12.5,
              color: AppColors.text,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.bg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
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
            ),
            items: items
                .map(
                  (item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      itemLabel(item),
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// حقل اختيار التاريخ موحّد لنماذج الطلبات.
class RequestDatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final bool requiredField;
  final String? errorText;

  const RequestDatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.requiredField = false,
    this.errorText,
  });

  String _format(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: label, requiredField: requiredField),
          const SizedBox(height: 5),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: errorText != null ? AppColors.danger : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null ? 'اختر التاريخ' : _format(value!),
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        color:
                            value == null ? AppColors.textMuted : AppColors.text,
                      ),
                    ),
                  ),
                  AppIcon('calendar', size: 16, color: AppColors.blue),
                ],
              ),
            ),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 12),
              child: Text(
                errorText!,
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  color: AppColors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool requiredField;
  final bool readOnly;

  const _FieldLabel({
    required this.label,
    required this.requiredField,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        if (requiredField)
          Text(
            ' *',
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.danger,
            ),
          ),
        if (readOnly) ...[
          const SizedBox(width: 6),
          Text(
            '(تلقائي)',
            style: GoogleFonts.cairo(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}
