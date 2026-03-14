import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/widgets/fynger_title.dart';
import 'package:fynger/widgets/scrollable_text_field.dart';
import 'package:fynger/widgets/forgot_password_button.dart';
import 'package:fynger/widgets/login_button.dart';
import 'package:fynger/widgets/signup_link.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback show;
  const LoginScreen(this.show, {super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  FocusNode email_F = FocusNode();
  final password = TextEditingController();
  FocusNode password_F = FocusNode();

  @override
  void dispose() {
    super.dispose();
    email.dispose();
    password.dispose();
    email_F.dispose();
    password_F.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isSmallScreen = screenHeight < 700;
    final availableHeight = screenHeight - keyboardHeight;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.08,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: isSmallScreen
                              ? availableHeight * 0.08
                              : availableHeight * 0.12,
                        ),
                        const FyngerTitle(),
                        SizedBox(
                          height: isSmallScreen
                              ? availableHeight * 0.06
                              : availableHeight * 0.1,
                        ),
                        ScrollableTextField(
                          controller: email,
                          focusNode: email_F,
                          placeholder: 'Email',
                          icon: CupertinoIcons.mail,
                        ),
                        SizedBox(height: 20.h),
                        ScrollableTextField(
                          controller: password,
                          focusNode: password_F,
                          placeholder: 'Password',
                          icon: CupertinoIcons.lock,
                          obscureText: true,
                        ),
                        SizedBox(height: 12.h),
                        const ForgotPasswordButton(),
                        SizedBox(height: 24.h),
                        LoginButton(
                          emailController: email,
                          passwordController: password,
                        ),
                        SizedBox(height: 20.h),
                        SignUpLink(onTap: widget.show),
                        SizedBox(
                          height: keyboardHeight > 0
                              ? 20
                              : availableHeight * 0.05,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
