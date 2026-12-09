import 'package:flutter/material.dart';

/// Deprecated: the old hard-coded fake notification lists were
/// replaced by the real notifications center
/// (NotificationsViewBody, driven by NotificationsCubit).
/// Kept as an empty widget so nothing invented can render.
class NewNotificationsWidget extends StatelessWidget {
  const NewNotificationsWidget({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
