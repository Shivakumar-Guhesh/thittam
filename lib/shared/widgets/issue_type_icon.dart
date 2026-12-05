import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/app_colors.dart';

class IssueTypeIcon extends StatelessWidget {
  final IssueType type;
  final double size;

  const IssueTypeIcon({super.key, required this.type, this.size = 14.0});

  static Color accentColorFor(IssueType type) {
    switch (type) {
      case IssueType.epic:
        return AppColors.typeEpic;
      case IssueType.story:
        return AppColors.typeStory;
      case IssueType.task:
        return AppColors.typeTask;
      case IssueType.subTask:
        return AppColors.typeSubtask;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: type.label,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _IssueTypePainter(type)),
      ),
    );
  }
}

class _IssueTypePainter extends CustomPainter {
  final IssueType type;
  _IssueTypePainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 16.0;
    canvas.save();
    canvas.scale(s, s);

    switch (type) {
      case IssueType.epic:
        final paint = Paint()..color = AppColors.typeEpic;
        final path = Path()
          ..moveTo(9.4, 1.5)
          ..lineTo(3.8, 8.6)
          ..lineTo(7.7, 8.6)
          ..lineTo(6.6, 14.5)
          ..lineTo(12.2, 7.4)
          ..lineTo(8.3, 7.4)
          ..close();
        canvas.drawPath(path, paint);
        break;

      case IssueType.story:
        final paint = Paint()..color = AppColors.typeStory;
        final path = Path()
          ..moveTo(3.5, 2.5)
          ..arcToPoint(
            const Offset(5.0, 1.0),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(11.0, 1.0)
          ..arcToPoint(
            const Offset(12.5, 2.5),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(12.5, 14.6)
          ..lineTo(8.0, 12.1)
          ..lineTo(3.5, 14.6)
          ..close();
        canvas.drawPath(path, paint);
        break;

      case IssueType.task:
        final boxPaint = Paint()..color = AppColors.typeTask;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2, 2, 12, 12),
            const Radius.circular(2.2),
          ),
          boxPaint,
        );
        final checkPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final check = Path()
          ..moveTo(5.2, 8.2)
          ..lineTo(7.1, 10.1)
          ..lineTo(10.8, 6.0);
        canvas.drawPath(check, checkPaint);
        break;

      case IssueType.subTask:
        final strokePaint = Paint()
          ..color = AppColors.typeSubtask
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2.2, 2.2, 11.6, 11.6),
            const Radius.circular(2.0),
          ),
          strokePaint,
        );
        final fillPaint = Paint()..color = AppColors.typeSubtask;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5.4, 5.4, 5.2, 5.2),
            const Radius.circular(1.0),
          ),
          fillPaint,
        );
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IssueTypePainter oldDelegate) =>
      oldDelegate.type != type;
}
