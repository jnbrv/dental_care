import 'package:material_ui/material_ui.dart';

class PatientHeader extends StatelessWidget {
  const PatientHeader({super.key});

  static const Color headerBackground = Color(0xFFEEF9FC);
  static const Color headerBorder = Color(0xFFC2E2EB);
  static const Color primary = Color(0xFF006D91);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: headerBackground,
      child: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          height: 50,
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: headerBorder, width: 1)),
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
                    color: primary,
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
