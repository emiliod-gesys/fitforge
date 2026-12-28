import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/subscription/plan_upgrade.dart';
import '../core/subscription/routine_limit_gate.dart';
import '../core/subscription/subscription_features.dart';
import '../core/theme/app_colors.dart';
import '../l10n/l10n_extensions.dart';
import '../models/routine.dart';
import '../models/routine_group.dart';
import '../providers/app_providers.dart';
import '../services/routine_service.dart';

Future<bool> ensureCanUseRoutineGroups(BuildContext context, WidgetRef ref) async {
  final profile = await ref.read(profileProvider.future);
  if (profile?.canUseRoutineGroups ?? false) return true;
  if (!context.mounted) return false;
  PlanUpgrade.showLimitSnackBar(
    context,
    message: context.l10n.routineGroupsRequirePlan,
    canUpgrade: PlanUpgrade.canOfferStoreUpgrade(profile),
  );
  return false;
}

Future<String?> promptRoutineGroupName(
  BuildContext context, {
  required String title,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RoutineGroupNameDialog(
      title: title,
      initial: initial,
    ),
  );
}

class _RoutineGroupNameDialog extends StatefulWidget {
  const _RoutineGroupNameDialog({
    required this.title,
    required this.initial,
  });

  final String title;
  final String initial;

  @override
  State<_RoutineGroupNameDialog> createState() => _RoutineGroupNameDialogState();
}

class _RoutineGroupNameDialogState extends State<_RoutineGroupNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.routineGroupName),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

void showRoutineGroupError(BuildContext context, Object error) {
  final l10n = context.l10n;
  final text = '$error';
  final message = text.contains('routine_group_limit')
      ? l10n.routineGroupLimit(RoutineService.maxRoutineGroups)
      : text.contains('routine_groups_require_plan')
          ? l10n.routineGroupsRequirePlan
          : text.contains('routine_groups_user_name_uidx') ||
                  text.contains('duplicate key')
              ? l10n.routineGroupDuplicateName
              : l10n.saveFailed(text);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: AppColors.error),
  );
}

Future<void> createRoutineGroupFlow(BuildContext context, WidgetRef ref) async {
  if (!await ensureCanUseRoutineGroups(context, ref)) return;
  if (!context.mounted) return;
  final name = await promptRoutineGroupName(
    context,
    title: context.l10n.newRoutineGroup,
  );
  if (name == null) return;
  if (name.trim().isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.routineGroupNameRequired)),
      );
    }
    return;
  }
  try {
    await ref.read(routineServiceProvider).createRoutineGroup(name);
    ref.invalidate(routineGroupsProvider);
  } catch (e) {
    if (context.mounted) showRoutineGroupError(context, e);
  }
}

Future<void> renameRoutineGroupFlow(
  BuildContext context,
  WidgetRef ref,
  RoutineGroup group,
) async {
  if (!await ensureCanUseRoutineGroups(context, ref)) return;
  if (!context.mounted) return;
  final name = await promptRoutineGroupName(
    context,
    title: context.l10n.routineGroupRename,
    initial: group.name,
  );
  if (name == null) return;
  if (name.trim().isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.routineGroupNameRequired)),
      );
    }
    return;
  }
  try {
    await ref.read(routineServiceProvider).renameRoutineGroup(group.id, name);
    ref.invalidate(routineGroupsProvider);
  } catch (e) {
    if (context.mounted) showRoutineGroupError(context, e);
  }
}

Future<void> deleteRoutineGroupFlow(
  BuildContext context,
  WidgetRef ref,
  RoutineGroup group,
) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.routineGroupDelete),
      content: Text(l10n.routineGroupDeleteConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await ref.read(routineServiceProvider).deleteRoutineGroup(group.id);
    ref.invalidate(routineGroupsProvider);
    ref.invalidate(routinesProvider);
    ref.invalidate(routineLimitStatusProvider);
  } catch (e) {
    if (context.mounted) showRoutineGroupError(context, e);
  }
}

Future<void> moveRoutineToGroupFlow(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) async {
  if (!await ensureCanUseRoutineGroups(context, ref)) return;
  final groups = await ref.read(routineGroupsProvider.future);
  if (!context.mounted) return;
  final selected = await showModalBottomSheet<String?>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(l10n.routineMoveToGroup),
              dense: true,
            ),
            ListTile(
              leading: Icon(
                routine.groupId == null
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              title: Text(l10n.routineGroupUngrouped),
              onTap: () => Navigator.pop(ctx, ''),
            ),
            for (final group in groups)
              ListTile(
                leading: Icon(
                  routine.groupId == group.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(group.name),
                onTap: () => Navigator.pop(ctx, group.id),
              ),
          ],
        ),
      );
    },
  );
  if (selected == null) return;
  final nextGroupId = selected.isEmpty ? null : selected;
  if (nextGroupId == routine.groupId) return;
  try {
    await ref.read(routineServiceProvider).setRoutineGroup(routine.id, nextGroupId);
    ref.invalidate(routinesProvider);
  } catch (e) {
    if (context.mounted) showRoutineGroupError(context, e);
  }
}
