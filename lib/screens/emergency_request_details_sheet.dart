import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/emergency_request_model.dart';

class EmergencyRequestDetailsSheet extends StatelessWidget {
  const EmergencyRequestDetailsSheet({
    super.key,
    required this.request,
    this.showReadStatus = true,
  });

  final EmergencyRequestModel request;
  final bool showReadStatus;

  String _dateLabel(DateTime date) {
    final local = date.toLocal();
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year}  ${local.hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.crisis_alert_rounded, color: AppColors.coral),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${AppStrings.t('تفاصيل الاستغاثة')} — ${request.bloodType}',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (showReadStatus) ...[
                  const Icon(Icons.check_circle, color: AppColors.teal, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    AppStrings.t('مقروء'),
                    style: TextStyle(color: AppColors.teal, fontSize: 12),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _detailLine(Icons.bloodtype_outlined, '${AppStrings.t('الوحدات المطلوبة')}: ${request.units}'),
            _detailLine(Icons.local_hospital_outlined, AppStrings.t(request.hospitalName)),
            if (request.location.isNotEmpty)
              _detailLine(Icons.place_outlined, AppStrings.t(request.location)),
            if (request.notes?.trim().isNotEmpty == true)
              _detailLine(
                Icons.notes_outlined,
                '${AppStrings.t('ملاحظات')}: ${request.notes}',
              ),
            if (request.contactName?.isNotEmpty == true)
              _detailLine(Icons.person_outline, '${AppStrings.t('اسم مقدم النداء')}: ${request.contactName}'),
            if (request.contactPhone?.isNotEmpty == true)
              _detailLine(Icons.phone_outlined, '${AppStrings.t('رقم التواصل')}: ${request.contactPhone}'),
            if (request.createdAt != null)
              _detailLine(Icons.schedule_rounded, _dateLabel(request.createdAt!)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppStrings.t('إغلاق')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailLine(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.teal),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text, style: TextStyle(color: AppColors.ink, fontSize: 13)),
        ),
      ],
    ),
  );
}
