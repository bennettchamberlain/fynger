import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/widgets/fynger_title.dart';
import 'package:fynger/widgets/scrollable_text_field.dart';
import 'package:fynger/widgets/profile_image_picker.dart';
import 'package:fynger/widgets/signup_button.dart';
import 'package:fynger/widgets/login_link.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback show;
  const SignupScreen(this.show, {super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final email = TextEditingController();
  FocusNode email_F = FocusNode();
  final password = TextEditingController();
  FocusNode password_F = FocusNode();
  final passwordConfirme = TextEditingController();
  FocusNode passwordConfirme_F = FocusNode();
  final username = TextEditingController();
  FocusNode username_F = FocusNode();
  final bio = TextEditingController();
  FocusNode bio_F = FocusNode();
  dynamic _imageFile; // Changed to dynamic to support both File and XFile

  @override
  void dispose() {
    super.dispose();
    email.dispose();
    password.dispose();
    passwordConfirme.dispose();
    username.dispose();
    bio.dispose();
    email_F.dispose();
    password_F.dispose();
    passwordConfirme_F.dispose();
    username_F.dispose();
    bio_F.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isSmallScreen = screenHeight < 700;
    // Ensure availableHeight is never negative
    final availableHeight = (screenHeight - keyboardHeight).clamp(0.0, double.infinity);
    final safeAreaHeight = MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.08,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (safeAreaHeight - keyboardHeight).clamp(0.0, double.infinity),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: keyboardHeight > 0 ? 20 : 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: isSmallScreen
                        ? (availableHeight * 0.04).clamp(20.0, 40.0)
                        : (availableHeight * 0.06).clamp(30.0, 60.0),
                  ),
                  const FyngerTitle(),
                  SizedBox(
                    height: isSmallScreen
                        ? (availableHeight * 0.04).clamp(20.0, 40.0)
                        : (availableHeight * 0.06).clamp(30.0, 60.0),
                  ),
                  ProfileImagePicker(
                    imageFile: _imageFile,
                    onImageSelected: (file) {
                      setState(() {
                        _imageFile = file;
                      });
                    },
                  ),
                  SizedBox(height: 30.h),
                  ScrollableTextField(
                    controller: email,
                    focusNode: email_F,
                    placeholder: 'Email',
                    icon: CupertinoIcons.mail,
                  ),
                  SizedBox(height: 16.h),
                  ScrollableTextField(
                    controller: username,
                    focusNode: username_F,
                    placeholder: 'Username',
                    icon: CupertinoIcons.person,
                  ),
                  SizedBox(height: 16.h),
                  ScrollableTextField(
                    controller: bio,
                    focusNode: bio_F,
                    placeholder: 'Bio',
                    icon: CupertinoIcons.text_quote,
                  ),
                  SizedBox(height: 16.h),
                  ScrollableTextField(
                    controller: password,
                    focusNode: password_F,
                    placeholder: 'Password',
                    icon: CupertinoIcons.lock,
                    obscureText: true,
                  ),
                  SizedBox(height: 16.h),
                  ScrollableTextField(
                    controller: passwordConfirme,
                    focusNode: passwordConfirme_F,
                    placeholder: 'Confirm Password',
                    icon: CupertinoIcons.lock,
                    obscureText: true,
                  ),
                  SizedBox(height: 24.h),
                  SignUpButton(
                    emailController: email,
                    passwordController: password,
                    passwordConfirmeController: passwordConfirme,
                    usernameController: username,
                    bioController: bio,
                    imageFile: _imageFile,
                  ),
                  SizedBox(height: 20.h),
                  LoginLink(onTap: widget.show),
                  SizedBox(
                    height: keyboardHeight > 0
                        ? 20
                        : (availableHeight * 0.05).clamp(20.0, 50.0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
