import 'package:material_ui/material_ui.dart';

import '../../../app/theme/admin_theme.dart';

/// Eyebrow + title + subtitle block at the top of each Admin screen
/// ("ACCOUNT MANAGEMENT / Patient accounts / Find patient accounts...").
class AdminScreenIntro extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const AdminScreenIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: AdminText.eyebrow),
        const SizedBox(height: 8),
        Text(title, style: AdminText.title),
        const SizedBox(height: 8),
        Text(subtitle, style: AdminText.subtitle),
      ],
    );
  }
}
