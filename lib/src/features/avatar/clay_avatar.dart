import 'package:flutter/material.dart';
import '../profile/profile_repository.dart';

class ClayAvatar extends StatelessWidget {
  const ClayAvatar({
    required this.profile,
    this.size = 250,
    this.bodyColor = const Color(0xFF398DE0),
    this.outfitColor = const Color(0xFF173B66),
    this.eyeStyle = 0,
    super.key,
  });

  final VitalyxProfile profile;
  final double size;
  final Color bodyColor;
  final Color outfitColor;
  final int eyeStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * .82,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: .92, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutBack,
        builder: (context, value, child) => Transform.scale(
          scale: value,
          child: CustomPaint(
            painter: _CompanionPainter(
              heightFactor: profile.avatarHeightFactor,
              widthFactor: profile.avatarWidthFactor,
              bodyColor: bodyColor,
              outfitColor: outfitColor,
              eyeStyle: eyeStyle,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanionPainter extends CustomPainter {
  const _CompanionPainter({
    required this.heightFactor,
    required this.widthFactor,
    required this.bodyColor,
    required this.outfitColor,
    required this.eyeStyle,
  });

  final double heightFactor;
  final double widthFactor;
  final Color bodyColor;
  final Color outfitColor;
  final int eyeStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.height / 300;
    final cx = size.width / 2;
    final ground = size.height * .91;
    final bodyW = 88 * widthFactor * u;
    final bodyH = 148 * heightFactor * u;
    final headR = 43 * u;
    final head = Offset(cx, ground - bodyH - headR * .92);
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, ground - bodyH * .47),
      width: bodyW,
      height: bodyH,
    );

    final shadow = Paint()
      ..color = const Color(0xFF477DA8).withValues(alpha: .20)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 11 * u);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, ground + 4 * u), width: 118 * u, height: 17 * u),
      shadow,
    );

    final bodyGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(bodyColor, Colors.white, .48)!,
          bodyColor,
          Color.lerp(bodyColor, Colors.black, .22)!,
        ],
        stops: const [0, .52, 1],
      ).createShader(bodyRect);
    final body = RRect.fromRectAndRadius(bodyRect, Radius.circular(42 * u));
    canvas.drawRRect(body, bodyGradient);

    final headRect = Rect.fromCircle(center: head, radius: headR);
    final headPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.38, -.48),
        radius: .95,
        colors: [
          Color.lerp(bodyColor, Colors.white, .52)!,
          bodyColor,
          Color.lerp(bodyColor, Colors.black, .18)!,
        ],
      ).createShader(headRect);
    canvas.drawCircle(head, headR, headPaint);

    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: .20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u;
    canvas.drawRRect(body, highlight);
    canvas.drawCircle(head, headR, highlight);

    // Short rounded arms and feet give the companion its own silhouette.
    final armPaint = Paint()
      ..color = Color.lerp(bodyColor, Colors.black, .08)!
      ..strokeWidth = 20 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - bodyW * .39, ground - bodyH * .72),
      Offset(cx - bodyW * .67, ground - bodyH * .42),
      armPaint,
    );
    canvas.drawLine(
      Offset(cx + bodyW * .39, ground - bodyH * .72),
      Offset(cx + bodyW * .67, ground - bodyH * .42),
      armPaint,
    );

    final legPaint = Paint()
      ..color = Color.lerp(bodyColor, Colors.black, .16)!
      ..strokeWidth = 21 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 20 * u, ground - 13 * u), Offset(cx - 23 * u, ground + 1 * u), legPaint);
    canvas.drawLine(Offset(cx + 20 * u, ground - 13 * u), Offset(cx + 23 * u, ground + 1 * u), legPaint);

    final shoePaint = Paint()..color = outfitColor;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - 25 * u, ground + 1 * u), width: 34 * u, height: 14 * u), shoePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 25 * u, ground + 1 * u), width: 34 * u, height: 14 * u), shoePaint);

    // A small original chest panel makes outfit color independently selectable.
    final outfitRect = Rect.fromCenter(
      center: Offset(cx, ground - bodyH * .43),
      width: bodyW * .72,
      height: bodyH * .34,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outfitRect, Radius.circular(22 * u)),
      Paint()..color = outfitColor.withValues(alpha: .92),
    );
    canvas.drawCircle(
      Offset(cx, outfitRect.top + 13 * u),
      4.5 * u,
      Paint()..color = Colors.white.withValues(alpha: .9),
    );

    final eyeY = head.dy + 5 * u;
    final eyeGap = 14 * u;
    for (final dx in [-eyeGap, eyeGap]) {
      final eyeCenter = Offset(cx + dx, eyeY);
      canvas.drawCircle(eyeCenter, 10.5 * u, Paint()..color = Colors.white);
      canvas.drawCircle(
        eyeCenter.translate(1.2 * u, .8 * u),
        (eyeStyle == 1 ? 3.2 : 5.2) * u,
        Paint()..color = const Color(0xFF17324D),
      );
      canvas.drawCircle(
        eyeCenter.translate(-1.8 * u, -2.2 * u),
        2.1 * u,
        Paint()..color = Colors.white,
      );
    }

    final smile = Path()
      ..moveTo(cx - 8 * u, head.dy + 23 * u)
      ..quadraticBezierTo(cx, head.dy + (eyeStyle == 2 ? 29 : 31) * u, cx + 8 * u, head.dy + 23 * u);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF17324D).withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * u
        ..strokeCap = StrokeCap.round,
    );

    final cheek = Paint()..color = const Color(0xFFFFA7A7).withValues(alpha: .38);
    canvas.drawCircle(Offset(cx - 27 * u, head.dy + 19 * u), 5 * u, cheek);
    canvas.drawCircle(Offset(cx + 27 * u, head.dy + 19 * u), 5 * u, cheek);
  }

  @override
  bool shouldRepaint(covariant _CompanionPainter oldDelegate) =>
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.widthFactor != widthFactor ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.outfitColor != outfitColor ||
      oldDelegate.eyeStyle != eyeStyle;
}
