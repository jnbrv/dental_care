import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';
import '../widgets/admin_card.dart';
import '../widgets/admin_screen_intro.dart';

/// Temporary body for Admin pages that are built in a later phase
/// (Patients, Staff and Account details). Keeps the header and tabs usable.
class AdminComingSoonScreen extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const AdminComingSoonScreen({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminScreenIntro(eyebrow: eyebrow, title: title, subtitle: subtitle),
          const SizedBox(height: 16),
          const AdminCard(
            child: Text(
              'This screen is built in the next phase.',
              style: AdminText.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}
