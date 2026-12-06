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
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IssueTypePainter oldDelegate) =>
      oldDelegate.type != type;
}
