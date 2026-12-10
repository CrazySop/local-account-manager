import 'package:flutter/widgets.dart';

/// User input from an IME may have no pointer or hardware key event. Only
/// signal the edit, never its contents or programmatic controller updates.
class EditingActivity extends Notification {
  const EditingActivity();
  static void report(BuildContext context) => const EditingActivity().dispatch(context);
}
