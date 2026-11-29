import 'package:flutter/material.dart';
import '../profile/profile_repository.dart';

class ClayAvatar extends StatelessWidget {
  const ClayAvatar({
    required this.profile,
    this.size = 250,
    super.key,
  });

  final VitalyxProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * .78,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: .94, end: 1),
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutBack,
        builder: (context, animation, child) => Transform.scale(
          scale: animation,
          child: CustomPaint(
            painter: _ClayAvatarPainter(
              heightFactor: profile.avatarHeightFactor,
              widthFactor: profile.avatarWidthFactor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ClayAvatarPainter extends CustomPainter {
  const _ClayAvatarPainter({
    required this.heightFactor,
    required this.widthFactor,
  });

  final double heightFactor;
  final double widthFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final base = size.height * .91;
    final unit = size.height / 300;
    final bodyWidth = 75 * widthFactor * unit;
    final bodyHeight = 112 * heightFactor * unit;
    final headRadius = 39 * unit;
    final headCenter = Offset(cx, base - bodyHeight - headRadius * 1.55);

    final shadow = Paint()
      ..color = const Color(0xFF7AA9CC).withValues(alpha: .20)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * unit);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, base + 5 * unit),
        width: 112 * unit,
        height: 17 * unit,
      ),
      shadow,
    );

    final limbPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD8C1), Color(0xFFEFAF91), Color(0xFFD98D78)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 18 * unit;
    final legPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF5C9FDF), Color(0xFF3477C4), Color(0xFF245C9D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 22 * unit;

    final shoulderY = base - bodyHeight + 22 * unit;
    final hipY = base - 35 * unit;
    canvas.drawLine(Offset(cx - 18 * unit, hipY), Offset(cx - 22 * unit, base - 3 * unit), legPaint);
    canvas.drawLine(Offset(cx + 18 * unit, hipY), Offset(cx + 22 * unit, base - 3 * unit), legPaint);
    canvas.drawLine(Offset(cx - bodyWidth * .40, shoulderY), Offset(cx - bodyWidth * .83, base - 80 * unit), limbPaint);
    canvas.drawLine(Offset(cx + bodyWidth * .40, shoulderY), Offset(cx + bodyWidth * .83, base - 80 * unit), limbPaint);

    final torsoRect = Rect.fromCenter(
      center: Offset(cx, base - bodyHeight * .47),
      width: bodyWidth,
      height: bodyHeight,
    );
    final torso = RRect.fromRectAndRadius(torsoRect, Radius.circular(35 * unit));
    final torsoPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD9C6), Color(0xFFF2B69D), Color(0xFFE39B85)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(torsoRect)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(torso, torsoPaint);
    canvas.drawRRect(
      torso,
      Paint()
        ..color = Colors.white.withValues(alpha: .22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit,
    );

    final neck = Paint()..color = const Color(0xFFEFAF91);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, headCenter.dy + headRadius * .72), width: 25 * unit, height: 28 * unit),
        Radius.circular(10 * unit),
      ),
      neck,
    );

    final headRect = Rect.fromCircle(center: headCenter, radius: headRadius);
    final headPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.35, -.45),
        radius: .95,
        colors: [Color(0xFFFFE2D2), Color(0xFFF4BDA5), Color(0xFFDD927D)],
        stops: [0, .58, 1],
      ).createShader(headRect);
    canvas.drawCircle(headCenter, headRadius, headPaint);
    canvas.drawCircle(
      headCenter,
      headRadius,
      Paint()
        ..color = Colors.white.withValues(alpha: .24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit,
    );

    final hair = Paint()..color = const Color(0xFF4A352F);
    final hairPath = Path()
      ..moveTo(headCenter.dx - headRadius * .92, headCenter.dy - headRadius * .05)
      ..quadraticBezierTo(headCenter.dx - headRadius * .85, headCenter.dy - headRadius * 1.22, headCenter.dx - headRadius * .10, headCenter.dy - headRadius * .98)
      ..quadraticBezierTo(headCenter.dx + headRadius * .72, headCenter.dy - headRadius * 1.20, headCenter.dx + headRadius * .94, headCenter.dy - headRadius * .18)
      ..quadraticBezierTo(headCenter.dx + headRadius * .48, headCenter.dy - headRadius * .56, headCenter.dx, headCenter.dy - headRadius * .50)
      ..quadraticBezierTo(headCenter.dx - headRadius * .42, headCenter.dy - headRadius * .30, headCenter.dx - headRadius * .92, headCenter.dy - headRadius * .05)
      ..close();
    canvas.drawPath(hairPath, hair);

    final eyePaint = Paint()..color = const Color(0xFF49342F);
    final eyeY = headCenter.dy + 2 * unit;
    canvas.drawCircle(Offset(headCenter.dx - 13 * unit, eyeY), 3.2 * unit, eyePaint);
    canvas.drawCircle(Offset(headCenter.dx + 13 * unit, eyeY), 3.2 * unit, eyePaint);
    final smile = Path()
      ..moveTo(headCenter.dx - 9 * unit, headCenter.dy + 16 * unit)
      ..quadraticBezierTo(headCenter.dx, headCenter.dy + 25 * unit, headCenter.dx + 9 * unit, headCenter.dy + 16 * unit);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF9B514B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * unit
        ..strokeCap = StrokeCap.round,
    );

    final shoePaint = Paint()..color = const Color(0xFF315C8B);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - 24 * unit, base + 1 * unit), width: 34 * unit, height: 15 * unit), shoePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 24 * unit, base + 1 * unit), width: 34 * unit, height: 15 * unit), shoePaint);
  }

  @override
  bool shouldRepaint(covariant _ClayAvatarPainter oldDelegate) =>
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.widthFactor != widthFactor;
}
