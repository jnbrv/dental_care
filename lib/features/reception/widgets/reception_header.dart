import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// Header from the Figma Reception frames: 80px high, centered DentalCare
/// logo and a 44px menu button on the right.
class ReceptionHeader extends StatelessWidget {
  final VoidCallback onMenuPressed;

  const ReceptionHeader({super.key, required this.onMenuPressed});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.headerBackground,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 80,
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.headerBorder, width: 1),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/images/dentalcarelogo.png',
                height: 76,
                width: 194,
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
              Positioned(
                right: 20,
                child: _MenuButton(onPressed: onMenuPressed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 44px square, 12px radius, three 20 x 2 lines (Figma "Menu button").
class _MenuButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _MenuButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open menu',
      child: Material(
        color: AppColors.menuButtonBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.menuButtonBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  return Container(
                    width: 20,
                    height: 2,
                    margin: EdgeInsets.only(top: index == 0 ? 0 : 5),
                    decoration: BoxDecoration(
                      color: AppColors.deepCyan,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
