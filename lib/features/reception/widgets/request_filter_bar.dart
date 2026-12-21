import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../utils/appointment_filters.dart';

/// "Request filters" card from Figma: a patient / booking ID search box, the
/// "Upcoming appointments  ↓" menu and the status tabs.
///
/// The Figma design shows three tabs (All, Pending, Confirmed). Completed and
/// Canceled tabs are added because appointments can end in those statuses.
class RequestFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final RequestDateFilter dateFilter;
  final ValueChanged<RequestDateFilter> onDateFilterChanged;

  final RequestStatusFilter statusFilter;
  final ValueChanged<RequestStatusFilter> onStatusFilterChanged;

  /// How many requests each status tab holds (for "Pending  3").
  final Map<RequestStatusFilter, int> counts;

  const RequestFilterBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.dateFilter,
    required this.onDateFilterChanged,
    required this.statusFilter,
    required this.onStatusFilterChanged,
    required this.counts,
  });

  Future<void> _openDateSheet(BuildContext context) async {
    final choice = await showModalBottomSheet<RequestDateFilter>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Show appointments',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final option in RequestDateFilter.values)
                  InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: option == dateFilter
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (option == dateFilter)
                            const Icon(
                              Icons.check,
                              size: 20,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (choice != null) onDateFilterChanged(choice);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient search
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.white,
              hintText: 'Search patient name or booking ID',
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // "Upcoming appointments  ↓"
          Material(
            color: AppColors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openDateSheet(context),
              child: Container(
                height: 48,
                width: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '${dateFilter.label}  ↓',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepCyan,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in RequestStatusFilter.values) ...[
                  _StatusTab(
                    label: filter == RequestStatusFilter.all
                        ? filter.label
                        : '${filter.label}  ${counts[filter] ?? 0}',
                    isSelected: filter == statusFilter,
                    onTap: () => onStatusFilterChanged(filter),
                  ),
                  if (filter != RequestStatusFilter.values.last)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.paleCyan,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.deepCyan,
            ),
          ),
        ),
      ),
    );
  }
}
