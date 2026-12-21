import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// Top bar of the Reception area. It looks the same as the patient header:
/// a slim bar with the DentalCare logo in the center.
class ReceptionHeader extends StatelessWidget {
  const ReceptionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.headerBackground,
      child: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          height: 50,
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.headerBorder, width: 1),
            ),
          ),
          child: Center(
            child: Image.asset(
              'assets/images/dentalcarelogo.png',
              height: 60,
              width: 150,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Text(
                  'DentalCare',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
