import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FyngerTitle extends StatelessWidget {
  const FyngerTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'fynger',
      style: TextStyle(
        fontSize: 24.sp,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w300,
        color: CupertinoColors.black,
        letterSpacing: 1.5,
      ),
    );
  }
}
