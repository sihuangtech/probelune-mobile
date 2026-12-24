import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../localization.dart';
import '../models.dart';
import '../theme.dart';

/// 总览顶部的潮位：水位是健康监测的占比，数值同时以文字给出。
class TidePanel extends StatelessWidget {
  const TidePanel({
    super.key,
    required this.failing,
    required this.healthy,
    required this.total,
    required this.onlineNodes,
    required this.nodes,
    required this.onOpen,
  });
  final List<Json> failing;
  final int healthy, total, onlineNodes, nodes;
  final ValueChanged<Json> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = ProbeColors.of(context);
    final level = total == 0 ? .06 : .12 + healthy / total * .5;
    const ink = Color(0xfff1faf7);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: level),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) =>
            CustomPaint(painter: _TidePainter(value, colors), child: child),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 208),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: ink),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (failing.isEmpty)
                        Text(
                          message(context, 'noActiveIncidents'),
                          style: const TextStyle(fontSize: 22, height: 1.35),
                        ),
                      for (final m in failing.take(3))
                        InkWell(
                          onTap: () => onOpen(m),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m['name'] as String,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  statusText(context, m['status'] as String),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xffffd9a0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (failing.length > 3)
                        Text(
                          '+${failing.length - 3}',
                          style: const TextStyle(fontSize: 17),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _figure(
                        message(context, 'mHealthy1b83'),
                        '$healthy',
                        ' / $total',
                      ),
                      _figure(
                        message(context, 'mIssues5faa'),
                        '${failing.length}',
                      ),
                      _figure(
                        message(context, 'mOnlineNodes6438'),
                        '$onlineNodes',
                        ' / $nodes',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _figure(String label, String value, [String suffix = '']) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Text.rich(
          TextSpan(
            text: value,
            style: const TextStyle(
              fontSize: 32,
              height: 1.2,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: suffix,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 欢迎页底部的静态潮面，与总览的潮位使用同一画法。
class TideBackdrop extends StatelessWidget {
  const TideBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _TidePainter(.24, ProbeColors.of(context), fillSky: false),
    child: child,
  );
}

class _TidePainter extends CustomPainter {
  const _TidePainter(this.level, this.colors, {this.fillSky = true});
  final bool fillSky;
  final double level;
  final ProbeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (fillSky) {
      canvas.drawRect(Offset.zero & size, Paint()..color = colors.sky);
    }
    final top = size.height * (1 - level);
    void wave(double offset, double phase, Color color) {
      final path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 4; x += 4) {
        path.lineTo(
          x,
          top + offset + math.sin(x / size.width * math.pi * 2.4 + phase) * 7,
        );
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    wave(-6, 2.2, colors.tideBack);
    wave(4, 0, colors.tideFront);
  }

  @override
  bool shouldRepaint(_TidePainter old) =>
      old.level != level || old.colors != colors || old.fillSky != fillSky;
}
