import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/dental_services.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../widgets/reception_button.dart';
import '../widgets/reception_service_card.dart';
import '../widgets/service_form_dialog.dart';
import '../widgets/staff_page_intro.dart';

/// "Services" tab: staff can add, edit, hide and delete the dental services
/// patients see. Changes show up for patients straight away.
class ReceptionServicesScreen extends StatefulWidget {
  const ReceptionServicesScreen({super.key});

  @override
  State<ReceptionServicesScreen> createState() =>
      _ReceptionServicesScreenState();
}

class _ReceptionServicesScreenState extends State<ReceptionServicesScreen> {
  final ServiceRepository _repository = ServiceRepository();

  late final Stream<List<DentalService>> _services;

  @override
  void initState() {
    super.initState();
    _services = _repository.watchAllServices();
  }

  int _nextOrder(List<DentalService> services) {
    if (services.isEmpty) return 1;

    final highest = services
        .map((service) => service.displayOrder)
        .reduce((a, b) => a > b ? a : b);

    return highest + 1;
  }

  Future<void> _confirmDelete(DentalService service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.dialogOverlay,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delete service',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Delete "${service.name}"? Patients will no longer be able to '
                'book it. Existing appointments keep their service name. '
                'If you only want to pause it, edit the service and turn off '
                '"Show to patients" instead.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              ReceptionButton(
                label: 'Delete service',
                variant: ReceptionButtonVariant.destructive,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 10),
              ReceptionButton(
                label: 'Keep service',
                variant: ReceptionButtonVariant.outlined,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _repository.deleteService(service.id);

      if (!mounted) return;

      AppAlert.success(
        context,
        title: 'Service deleted',
        message: '${service.name} was removed from the service list.',
      );
    } catch (_) {
      if (!mounted) return;

      AppAlert.error(
        context,
        title: 'Could not delete service',
        message:
            'Please check your connection and your staff permissions, then '
            'try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DentalService>>(
      stream: _services,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Could not load services. Please check your connection and '
                'your staff permissions.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final services = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          children: [
            const StaffPageIntro(
              eyebrow: 'STAFF WORKSPACE',
              title: 'Services',
              subtitle:
                  'Add, edit or remove the dental services patients can '
                  'book.',
              caption: 'Reception team',
            ),
            const SizedBox(height: 20),
            ReceptionButton(
              label: 'Add service',
              onPressed: () => ServiceFormDialog.show(
                context,
                nextOrder: _nextOrder(services),
              ),
            ),
            const SizedBox(height: 20),
            if (services.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'No services yet. Tap "Add service" to create the first one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              for (final service in services) ...[
                ReceptionServiceCard(
                  service: service,
                  onEdit: () => ServiceFormDialog.show(
                    context,
                    service: service,
                    nextOrder: _nextOrder(services),
                  ),
                  onDelete: () => _confirmDelete(service),
                ),
                const SizedBox(height: 16),
              ],
          ],
        );
      },
    );
  }
}
