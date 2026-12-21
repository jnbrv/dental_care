import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/dental_services.dart';
import 'reception_button.dart';

/// One service in the Reception "Services" list, with Edit and Delete.
class ReceptionServiceCard extends StatelessWidget {
  final DentalService service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReceptionServiceCard({
    super.key,
    required this.service,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = service.isActive;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  service.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.paleMint
                      : AppColors.pendingBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'Visible' : 'Hidden',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.green : AppColors.pendingText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            service.duration,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          if (service.description.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              service.description,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ReceptionButton(
                  label: 'Edit',
                  variant: ReceptionButtonVariant.outlined,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ReceptionButton(
                  label: 'Delete',
                  variant: ReceptionButtonVariant.destructive,
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
