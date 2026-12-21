import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/dental_services.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../utils/appointment_formatters.dart';
import 'reception_button.dart';

/// Add / edit form for one dental service.
///
/// Pass [service] to edit it, or leave it null to add a new one.
/// [nextOrder] is the display order given to a new service (put it last).
class ServiceFormDialog extends StatefulWidget {
  final DentalService? service;
  final int nextOrder;

  const ServiceFormDialog({super.key, this.service, required this.nextOrder});

  /// Returns true when the service was saved.
  static Future<bool> show(
    BuildContext context, {
    DentalService? service,
    required int nextOrder,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.dialogOverlay,
      builder: (_) => ServiceFormDialog(service: service, nextOrder: nextOrder),
    );

    return result ?? false;
  }

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final ServiceRepository _repository = ServiceRepository();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _duration;
  late final TextEditingController _description;
  late bool _isActive;

  bool _isSaving = false;

  bool get _isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();
    final service = widget.service;
    _name = TextEditingController(text: service?.name ?? '');
    _duration = TextEditingController(text: service?.duration ?? '');
    _description = TextEditingController(text: service?.description ?? '');
    _isActive = service?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final navigator = Navigator.of(context);
    final alertContext = navigator.context;

    setState(() => _isSaving = true);

    try {
      final existing = widget.service;

      final service = DentalService(
        id: existing?.id ?? '',
        name: _name.text.trim(),
        description: _description.text.trim(),
        duration: _duration.text.trim(),
        displayOrder: existing?.displayOrder ?? widget.nextOrder,
        isActive: _isActive,
      );

      if (existing == null) {
        await _repository.addService(service);
      } else {
        await _repository.updateService(service);
      }

      if (!mounted) return;

      navigator.pop(true);

      if (alertContext.mounted) {
        AppAlert.success(
          alertContext,
          title: existing == null ? 'Service added' : 'Service updated',
          message: existing == null
              ? '${service.name} is now in the service list.'
              : 'Your changes to ${service.name} are saved.',
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      AppAlert.error(
        context,
        title: 'Could not save service',
        message: error is ArgumentError
            ? error.message.toString()
            : 'Something went wrong. Please check your connection and try '
                  'again.',
      );
    }
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 1.5),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 14,
      color: AppColors.textPrimary,
    );

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit service' : 'Add service',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Patients see this in the Services tab and when booking.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                _label('Service name'),
                TextFormField(
                  controller: _name,
                  enabled: !_isSaving,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  style: textStyle,
                  decoration: _decoration('e.g. Teeth cleaning'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Please enter the service name.'
                      : null,
                ),
                const SizedBox(height: 8),

                _label('Duration'),
                TextFormField(
                  controller: _duration,
                  enabled: !_isSaving,
                  maxLength: 30,
                  style: textStyle,
                  decoration: _decoration('e.g. 45 min or 1 hour 30 min'),
                  validator: (value) {
                    final text = (value ?? '').trim();

                    if (text.isEmpty) return 'Please enter the duration.';

                    final minutes = AppointmentFormatters.parseDurationMinutes(
                      text,
                    );

                    if (minutes == null || minutes <= 0) {
                      return 'Use a format like "45 min" or "1 hour".';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 8),

                _label('Description'),
                TextFormField(
                  controller: _description,
                  enabled: !_isSaving,
                  maxLines: 3,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  style: textStyle,
                  decoration: _decoration('What the patient can expect'),
                ),
                const SizedBox(height: 4),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Show to patients',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Switch(
                      value: _isActive,
                      activeColor: AppColors.primary,
                      onChanged: _isSaving
                          ? null
                          : (value) => setState(() => _isActive = value),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                ReceptionButton(
                  label: _isEditing ? 'Save changes' : 'Add service',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
                const SizedBox(height: 10),
                ReceptionButton(
                  label: 'Cancel',
                  variant: ReceptionButtonVariant.outlined,
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
