import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';
import '../../core/resources/app_colors.dart';

class DefaultFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscure;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final double? labelSpacing;
  final bool compact;
  final bool requiredIndicator;
  final bool borderless;

  const DefaultFormField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscure = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.inputFormatters,
    this.onTap,
    this.contentPadding,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.labelSpacing,
    this.compact = false,
    this.requiredIndicator = false,
    this.borderless = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              text: label!,
              children: [
                if (requiredIndicator)
                  const TextSpan(
                    text: '*',
                    style: TextStyle(color: Colors.red),
                  ),
              ],
            ),
            style:
                labelStyle ??
                (compact
                    ? const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 20 / 14,
                        color: AppColors.neutral700,
                      )
                    : getMediumStyle(
                        fontSize: 14.sp,
                        color: ColorManager.textColor,
                      )),
          ),
          SizedBox(height: labelSpacing ?? (compact ? 6 : 8.h)),
        ],
        TextFormField(
          controller: controller,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscure,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          readOnly: readOnly,
          enabled: enabled,
          maxLines: maxLines,
          maxLength: maxLength,
          focusNode: focusNode,
          inputFormatters: inputFormatters,
          onTap: onTap,
          style:
              textStyle ??
              (compact
                  ? const TextStyle(fontSize: 14, height: 20 / 14)
                  : getRegularStyle(
                      fontSize: 14.sp,
                      color: ColorManager.textColor,
                    )),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: hintStyle,
            border: borderless ? InputBorder.none : null,
            enabledBorder: borderless ? InputBorder.none : null,
            focusedBorder: borderless ? InputBorder.none : null,
            filled: compact || readOnly ? true : null,
            fillColor: compact || readOnly
                ? (readOnly && onTap == null
                      ? AppColors.neutral50
                      : Colors.white)
                : null,
            prefix: prefix,
            suffix: suffix,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            contentPadding: contentPadding,
          ),
        ),
      ],
    );
  }
}
