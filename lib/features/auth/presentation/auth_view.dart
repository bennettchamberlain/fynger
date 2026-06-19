import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/auth/data/auth_repository.dart';
import 'package:fynger/features/auth/presentation/auth_cubits.dart';
import 'package:fynger/widgets/fynger_title.dart';
import 'package:image_picker/image_picker.dart';

class InstagramAuthView extends StatelessWidget {
  const InstagramAuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AuthFormCubit(authRepository: context.read<AuthRepository>()),
      child: const _InstagramAuthForm(),
    );
  }
}

class _InstagramAuthForm extends StatefulWidget {
  const _InstagramAuthForm();

  @override
  State<_InstagramAuthForm> createState() => _InstagramAuthFormState();
}

class _InstagramAuthFormState extends State<_InstagramAuthForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _imagePicker = ImagePicker();
  XFile? _selectedProfile;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final selected = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _selectedProfile = selected;
    });
  }

  Future<void> _submit(AuthFormState state) async {
    final cubit = context.read<AuthFormCubit>();
    FocusScope.of(context).unfocus();

    if (state.mode == AuthMode.signIn) {
      await cubit.submitSignIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      return;
    }

    final profileAsset = _selectedProfile == null
        ? (kIsWeb ? null : File(''))
        : (kIsWeb ? _selectedProfile : File(_selectedProfile!.path));

    await cubit.submitSignUp(
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      username: _usernameController.text,
      bio: _bioController.text,
      profile: profileAsset,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFormCubit, AuthFormState>(
      builder: (context, state) {
        final isSignIn = state.mode == AuthMode.signIn;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: FyngerTitle()),
                  SizedBox(height: 28.h),
                  Row(
                    children: [
                      Expanded(
                        child: _ModeChip(
                          label: 'Log in',
                          selected: isSignIn,
                          onTap: isSignIn
                              ? null
                              : context.read<AuthFormCubit>().toggleMode,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _ModeChip(
                          label: 'Create account',
                          selected: !isSignIn,
                          onTap: isSignIn
                              ? context.read<AuthFormCubit>().toggleMode
                              : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isSignIn) ...[
                          SizedBox(height: 20.h),
                          GestureDetector(
                            onTap: _pickProfileImage,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30.r,
                                  backgroundColor: const Color(0xFFF4F5F9),
                                  backgroundImage: _selectedProfile == null
                                      ? null
                                      : kIsWeb
                                      ? NetworkImage(_selectedProfile!.path)
                                      : FileImage(File(_selectedProfile!.path))
                                            as ImageProvider,
                                  child: _selectedProfile == null
                                      ? const Icon(Icons.person_outline)
                                      : null,
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Add profile photo',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 20.h),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) =>
                              context.read<AuthFormCubit>().clearError(),
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        if (!isSignIn) ...[
                          SizedBox(height: 14.h),
                          TextField(
                            controller: _usernameController,
                            onChanged: (_) =>
                                context.read<AuthFormCubit>().clearError(),
                            decoration: const InputDecoration(
                              labelText: 'Username',
                            ),
                          ),
                          SizedBox(height: 14.h),
                          TextField(
                            controller: _bioController,
                            maxLines: 2,
                            onChanged: (_) =>
                                context.read<AuthFormCubit>().clearError(),
                            decoration: const InputDecoration(labelText: 'Bio'),
                          ),
                        ],
                        SizedBox(height: 14.h),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          onChanged: (_) =>
                              context.read<AuthFormCubit>().clearError(),
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                        ),
                        if (!isSignIn) ...[
                          SizedBox(height: 14.h),
                          TextField(
                            controller: _confirmPasswordController,
                            obscureText: true,
                            onChanged: (_) =>
                                context.read<AuthFormCubit>().clearError(),
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                            ),
                          ),
                        ],
                        if (state.errorMessage != null) ...[
                          SizedBox(height: 14.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF2F2),
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: Text(
                              state.errorMessage!,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: const Color(0xFF9E2A2B)),
                            ),
                          ),
                        ],
                        SizedBox(height: 20.h),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: state.isSubmitting
                                ? null
                                : () => _submit(state),
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              backgroundColor: Colors.black,
                            ),
                            child: state.isSubmitting
                                ? SizedBox(
                                    height: 20.h,
                                    width: 20.h,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(isSignIn ? 'Log in' : 'Create account'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: selected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
