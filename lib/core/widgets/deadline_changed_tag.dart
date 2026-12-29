import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_format.dart';
import 'package:ahead/core/widgets/ahead_icons.dart';
import 'package:ahead/core/widgets/ahead_pill.dart';

/// "מועד ההגשה השתנה: 12.12 ← 15.12" (US-6 edge), shown on an assignment
/// whose deadline moved. Used by My Day (D1) and Assignments (D2).
class AheadDeadlineChangedTag extends StatelessWidget {
  const AheadDeadlineChangedTag({
    required this.from,
    required this.to,
    super.key,
  });

  /// The earlier deadline.
  final DateTime from;

  /// The current deadline.
  final DateTime to;

  @override
  Widget build(BuildContext context) {
    return AheadPill(
      label: AppLocalizations.of(context).deadlineChangedTag(
        ltrIsolate(formatShortDate(from)),
        ltrIsolate(formatShortDate(to)),
      ),
      icon: AheadIcons.deadlineMoved,
      tone: AheadTone.butter,
    );
  }
}
