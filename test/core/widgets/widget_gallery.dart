import 'package:flutter/material.dart';

import 'package:ahead/core/widgets/widgets.dart';

/// Fixed time for the offline banner so tests and goldens are deterministic.
final DateTime kSampleLastUpdated = DateTime(2026, 12, 11, 14, 5);

/// Every core design-system widget in one column, with Hebrew sample text.
/// Used by the accessibility, text-scale and golden tests.
class CoreWidgetGallery extends StatelessWidget {
  const CoreWidgetGallery({this.includeDisabled = false, super.key});

  /// Disabled buttons are exempt from contrast rules (WCAG 1.4.3), so the
  /// contrast test leaves them out; goldens include them.
  final bool includeDisabled;

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadOfflineBanner(lastUpdated: kSampleLastUpdated),
        AheadSectionHeader(
          title: 'ההרצאה הבאה',
          actionLabel: 'הכול',
          onAction: noop,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: AheadCard(
            onTap: noop,
            semanticLabel: 'מבני נתונים, היום בשעה 10:00',
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('מבני נתונים'), Text('היום · 10:00 · חדר 204')],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AiGeneratedLabel(),
          ),
        ),
        AheadListTile(
          leadingIcon: Icons.assignment_outlined,
          title: 'תרגיל 3 · אלגוריתמים',
          subtitle: 'להגשה בעוד 3 ימים',
          onTap: noop,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AheadPrimaryButton(label: 'לסיכום', onPressed: noop),
              AheadSecondaryButton(
                label: 'פתיחה ב-Moodle',
                icon: Icons.open_in_new,
                onPressed: noop,
              ),
              if (includeDisabled) ...[
                const AheadPrimaryButton(label: 'לא זמין', onPressed: null),
                const AheadSecondaryButton(label: 'לא זמין', onPressed: null),
              ],
            ],
          ),
        ),
        const AheadLoadingState(),
        const AheadEmptyState(message: 'אין היום הרצאות.'),
        AheadErrorState(onRetry: noop),
      ],
    );
  }
}
