import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/models/recurring_rule.dart';

part 'recurring_rules_state.freezed.dart';

@freezed
sealed class RecurringRulesState with _$RecurringRulesState {
  const factory loading() = RecurringRulesLoading;
  const factory empty() = RecurringRulesEmpty;
  const factory data({required List<RecurringRule> rules}) = RecurringRulesData;
  const factory error(Object error, StackTrace stack) = RecurringRulesError;
}

/// Result of [RecurringRulesController.pauseRule].
@freezed
sealed class PauseRecurringRuleOutcome with _$PauseRecurringRuleOutcome {
  /// Paused. The widget shows the "Paused" snackbar.
  const factory ok() = PauseRecurringRuleOk;

  /// Not paused. The widget shows the generic error snackbar.
  const factory failed() = PauseRecurringRuleFailed;
}

/// Result of [RecurringRulesController.resumeRule].
@freezed
sealed class ResumeRecurringRuleOutcome with _$ResumeRecurringRuleOutcome {
  /// Resumed. The widget shows the "Resumed" snackbar with [nextDueDate],
  /// which is null when the resumed rule could not be read back.
  const factory ok(DateTime? nextDueDate) = ResumeRecurringRuleOk;

  /// Not resumed. The widget shows the generic error snackbar.
  const factory failed() = ResumeRecurringRuleFailed;
}

/// Result of [RecurringRulesController.deleteRule].
@freezed
sealed class DeleteRecurringRuleOutcome with _$DeleteRecurringRuleOutcome {
  /// The row is hidden and its undo window is open. The widget shows the
  /// "Rule deleted" snackbar with Undo.
  const factory pending() = DeleteRecurringRulePending;

  /// An earlier pending delete failed to commit, or the screen closed
  /// while it was committing, so this row was not hidden. The widget
  /// shows the generic error snackbar and no Undo.
  const factory notStarted() = DeleteRecurringRuleNotStarted;
}
