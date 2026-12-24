import 'package:material_ui/material_ui.dart';

import '../localization.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = switch (status) {
      'healthy' ||
      'success' => dark ? const Color(0xff72dbc0) : const Color(0xff06604d),
      'down' ||
      'failed' ||
      'failure' => dark ? const Color(0xffffaaa6) : const Color(0xffa93632),
      'partial' ||
      'pending' => dark ? const Color(0xffffd17b) : const Color(0xff7d5110),
      _ => dark ? const Color(0xffb7c9ce) : const Color(0xff4d6067),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? .16 : .1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        statusText(context, status),
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
