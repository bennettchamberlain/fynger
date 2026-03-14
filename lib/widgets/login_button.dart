import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/data/firebase_service/firebase_auth.dart';

class LoginButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const LoginButton({
    super.key,
    required this.emailController,
    required this.passwordController,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        color: CupertinoColors.black,
        borderRadius: BorderRadius.circular(12.r),
        onPressed: () async {
          await Authentication().Login(
            email: emailController.text,
            password: passwordController.text,
          );
        },
        child: Text(
          'Login',
          style: TextStyle(
            fontSize: 18.sp,
            color: CupertinoColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
