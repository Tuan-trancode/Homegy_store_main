import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_section_title.dart';
import 'package:flutter_test_api/features/dashboard/constants/dashboard_strings.dart';
import 'package:flutter_test_api/features/dashboard/models/dealer_utility.dart';
import 'package:flutter_test_api/features/dashboard/widgets/utility_menu/dealer_utility_tile.dart';

class DealerUtilityMenu extends StatelessWidget {
  final ValueChanged<DealerUtility> onSelected;

  const DealerUtilityMenu({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const items = DealerUtility.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionTitle(DashboardStrings.utilitiesTitle),
        Material(
          color: AppColors.card(context),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.border(context)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                DealerUtilityTile(
                  item: items[i],
                  onTap: () => onSelected(items[i]),
                ),
                if (i < items.length - 1)
                  Divider(height: 1, color: AppColors.border(context)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
