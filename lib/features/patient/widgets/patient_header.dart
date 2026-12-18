import 'package:material_ui/material_ui.dart';

class PatientHeader extends StatelessWidget {
  final VoidCallback? onProfilePressed;

  const PatientHeader({super.key, this.onProfilePressed});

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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: headerBorder, width: 1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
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
              IconButton(
                onPressed: onProfilePressed,
                tooltip: 'Profile',
                icon: const Icon(
                  Icons.person_outline,
                  color: primary,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
