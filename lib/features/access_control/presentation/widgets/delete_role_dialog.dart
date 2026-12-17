import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';

/// "Delete Role?": true when the client confirms.
Future<bool> confirmDeleteRole(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 28,
                color: AppColors.red600,
              ),
              const SizedBox(height: 8),
              Text(
                'roles_delete_title'.tr(context: context),
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: QaderDesign.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'roles_delete_body'.tr(
                  context: context,
                  namedArgs: {'name': name},
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DefaultButton.compact(
                      height: 44,
                      isOutlined: true,
                      color: AppColors.neutral300,
                      textColor: QaderDesign.ink,
                      text: 'roles_keep'.tr(context: context),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DefaultButton.compact(
                      height: 44,
                      color: AppColors.red600,
                      text: 'roles_confirm_delete'.tr(context: context),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ??
    false;
