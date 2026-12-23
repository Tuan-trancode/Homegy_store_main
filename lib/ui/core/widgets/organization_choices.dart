import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/choice_row.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:provider/provider.dart';

class OrganizationChoices extends StatelessWidget {
  const OrganizationChoices({super.key, required this.onSelected});

  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final currentId = session.workspace?.organization.id;
    final workspaces = session.profile?.workspaces ?? <Workspace>[];
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        for (final (index, workspace) in workspaces.indexed) ...[
          if (index > 0) const Divider(height: 1),
          ChoiceRow(
            title: workspace.organization.name,
            subtitle: workspace.organization.type.label,
            selected: workspace.organization.id == currentId,
            onTap: () {
              session.select.execute(workspace.organization.id);
              onSelected();
            },
          ),
        ],
      ],
    );
  }
}
