// lib/widgets/expense_entry/member/member_selector.dart

import 'package:flutter/material.dart';
import '../../../features/members/models/member_model.dart';
import 'member_picker_sheet.dart';

class MemberSelector {
  static Future<void> show({
    required BuildContext context,
    required List<MemberModel> members,
    required String? selectedMemberId,
    required Function(String) onSelected,
    required GlobalKey anchorKey,
  }) async {
    final count = members.length;

    if (count == 0) {
      return;
    }

    // A single available member can still be explicitly selected when the
    // transaction currently has no Actor.
    if (count == 1) {
      final onlyMember = members.single;
      if (selectedMemberId != onlyMember.id) {
        onSelected(onlyMember.id);
      }
      return;
    }

    // With exactly two members, retain the quick toggle only when there is a
    // valid current selection. A NULL/stale selection must require an explicit
    // choice from the picker rather than silently selecting the first member.
    if (count == 2) {
      final currentIndex = members.indexWhere((m) => m.id == selectedMemberId);
      if (currentIndex >= 0) {
        final nextMember = members[currentIndex == 0 ? 1 : 0];
        onSelected(nextMember.id);
        return;
      }
    }

    // Three or more members, or no valid current selection → BottomSheet.
    await showMemberPickerSheet(
      context: context,
      members: members,
      selectedMemberId: selectedMemberId,
      onSelected: onSelected,
    );
  }
}
