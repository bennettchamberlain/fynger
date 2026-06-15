import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/app/theme/fynger_theme.dart';
import 'package:fynger/features/auth/data/auth_repository.dart';
import 'package:fynger/features/auth/presentation/auth_cubits.dart';
import 'package:fynger/features/auth/presentation/auth_view.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shell/presentation/app_shell.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        if (!firebaseReady) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: FyngerTheme.light(),
            home: const FirebaseUnavailableScreen(),
          );
        }

        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider(create: (_) => AuthRepository()),
            RepositoryProvider(create: (_) => SocialRepository()),
          ],
          child: BlocProvider(
            create: (context) => SessionAuthCubit(
              authRepository: context.read<AuthRepository>(),
            ),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: FyngerTheme.light(),
              home: const AuthGate(),
            ),
          ),
        );
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionAuthCubit, SessionAuthState>(
      builder: (context, state) {
        switch (state.status) {
          case SessionAuthStatus.checking:
            return const FyngerSplashScreen();
          case SessionAuthStatus.authenticated:
            return const AppShell();
          case SessionAuthStatus.unauthenticated:
            return const InstagramAuthView();
        }
      },
    );
  }
}

class FyngerSplashScreen extends StatelessWidget {
  const FyngerSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F4FF), Colors.white],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84.w,
                height: 84.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28.r),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFEDA75),
                      Color(0xFFFA7E1E),
                      Color(0xFFD62976),
                      Color(0xFF962FBF),
                      Color(0xFF4F5BD5),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'fynger',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              SizedBox(height: 12.h),
              const CircularProgressIndicator.adaptive(),
            ],
          ),
        ),
      ),
    );
  }
}

class FirebaseUnavailableScreen extends StatelessWidget {
  const FirebaseUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92.w,
                height: 92.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F7FB),
                  borderRadius: BorderRadius.circular(32.r),
                ),
                child: const Icon(Icons.cloud_off_outlined, size: 42),
              ),
              SizedBox(height: 20.h),
              Text(
                'Connect Fynger to Firebase',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                'The new Instagram-style experience is ready, but Firebase did not initialize on this device. Fix the project Firebase setup and relaunch to unlock auth, feed, reels, and profile data.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6F7285),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
