import 'package:flutter/material.dart';
import '../profile/profile_repository.dart';

class ClayAvatar extends StatelessWidget {
  const ClayAvatar({
    required this.profile,
    this.size = 250,
    this.bodyColor = const Color(0xFF278BE8),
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
  Widget build(BuildContext context) => SizedBox(
    width: size * .88,
    height: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: .96, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: CustomPaint(
          painter: _RoundCompanionPainter(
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

class _RoundCompanionPainter extends CustomPainter {
  const _RoundCompanionPainter({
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
    final scale = size.height / 300;
    final cx = size.width / 2;
    final floor = size.height * .91;
    final bodyWidth = 126 * widthFactor * scale;
    final bodyHeight = 142 * heightFactor * scale;
    final headRadius = 52 * scale;
    final headCenter = Offset(cx, floor - bodyHeight - headRadius * .76);
    final body = Rect.fromCenter(
      center: Offset(cx, floor - bodyHeight * .46),
      width: bodyWidth,
      height: bodyHeight,
    );
    final head = Rect.fromCircle(center: headCenter, radius: headRadius);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, floor + 5 * scale), width: 128 * scale, height: 16 * scale),
      Paint()
        ..color = const Color(0xFF477DA8).withValues(alpha: .17)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 * scale),
    );

    final gradient = RadialGradient(
      center: const Alignment(-.38, -.55),
      radius: 1.18,
      colors: [
        Color.lerp(bodyColor, Colors.white, .55)!,
        Color.lerp(bodyColor, Colors.white, .16)!,
        bodyColor,
        Color.lerp(bodyColor, Colors.black, .20)!,
      ],
      stops: const [0, .35, .76, 1],
    );

    final bodyPaint = Paint()..shader = gradient.createShader(body);
    final headPaint = Paint()..shader = gradient.createShader(head);

    // A connected-looking, plush silhouette: wide torso, oversized head, tiny feet.
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(58 * scale)),
      bodyPaint,
    );
    canvas.drawCircle(headCenter, headRadius, headPaint);

    final armPaint = Paint()
      ..shader = LinearGradient(
        colors: [Color.lerp(bodyColor, Colors.white, .22)!, bodyColor, Color.lerp(bodyColor, Colors.black, .12)!],
      ).createShader(Rect.fromLTWH(cx - bodyWidth, floor - bodyHeight, bodyWidth * 2, bodyHeight));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - bodyWidth * .48, floor - bodyHeight * .43), width: 32 * scale, height: 84 * scale),
        Radius.circular(18 * scale),
      ),
      armPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + bodyWidth * .48, floor - bodyHeight * .43), width: 32 * scale, height: 84 * scale),
        Radius.circular(18 * scale),
      ),
      armPaint,
    );

    final footPaint = Paint()..color = Color.lerp(bodyColor, Colors.black, .12)!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx - 27 * scale, floor - 1 * scale), width: 42 * scale, height: 24 * scale), Radius.circular(13 * scale)),
      footPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + 27 * scale, floor - 1 * scale), width: 42 * scale, height: 24 * scale), Radius.circular(13 * scale)),
      footPaint,
    );

    // Optional simple shorts, kept visually secondary to the blue character.
    final shorts = Rect.fromCenter(
      center: Offset(cx, floor - bodyHeight * .12),
      width: bodyWidth * .76,
      height: bodyHeight * .28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shorts, Radius.circular(22 * scale)),
      Paint()..color = outfitColor.withValues(alpha: .92),
    );

    final shine = Paint()
      ..color = Colors.white.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * scale;
    canvas.drawCircle(headCenter, headRadius - 1 * scale, shine);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body.deflate(1 * scale), Radius.circular(57 * scale)),
      shine,
    );

    final eyeY = headCenter.dy + 4 * scale;
    final eyeGap = 19 * scale;
    for (final dx in [-eyeGap, eyeGap]) {
      final eye = Offset(cx + dx, eyeY);
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: 19 * scale, height: 25 * scale),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        eye.translate(1 * scale, 1 * scale),
        (eyeStyle == 1 ? 5 : 7) * scale,
        Paint()..color = const Color(0xFF153A68),
      );
      canvas.drawCircle(
        eye.translate(-2.5 * scale, -3.5 * scale),
        2.7 * scale,
        Paint()..color = Colors.white,
      );
    }

    final smile = Path()
      ..moveTo(cx - 9 * scale, headCenter.dy + 28 * scale)
      ..quadraticBezierTo(cx, headCenter.dy + (eyeStyle == 2 ? 39 : 36) * scale, cx + 9 * scale, headCenter.dy + 28 * scale);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF164477)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * scale
        ..strokeCap = StrokeCap.round,
    );
    final cheeks = Paint()..color = const Color(0xFFFF9EA7).withValues(alpha: .38);
    canvas.drawCircle(Offset(cx - 34 * scale, headCenter.dy + 25 * scale), 7 * scale, cheeks);
    canvas.drawCircle(Offset(cx + 34 * scale, headCenter.dy + 25 * scale), 7 * scale, cheeks);
  }

  @override
  bool shouldRepaint(covariant _RoundCompanionPainter oldDelegate) =>
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.widthFactor != widthFactor ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.outfitColor != outfitColor ||
      oldDelegate.eyeStyle != eyeStyle;
}
