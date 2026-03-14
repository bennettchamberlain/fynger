import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ForgotPasswordButton extends StatelessWidget {
  const ForgotPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minSize: 0,
        onPressed: () {},
        child: Text(
          'Forgot password?',
          style: TextStyle(
            fontSize: 14.sp,
            color: CupertinoColors.activeBlue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
