import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/auth/data/auth_repository.dart';
import 'package:fynger/features/feed/presentation/feed_cubit.dart';
import 'package:fynger/features/feed/presentation/feed_screen.dart';
import 'package:fynger/features/create/presentation/create_screen.dart';
import 'package:fynger/features/explore/presentation/explore_cubit.dart';
import 'package:fynger/features/explore/presentation/explore_screen.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_screen.dart';
import 'package:fynger/features/reels/presentation/reels_cubit.dart';
import 'package:fynger/features/reels/presentation/reels_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shell/presentation/shell_cubit.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final socialRepository = context.read<SocialRepository>();
    final authRepository = context.read<AuthRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ShellCubit()),
        BlocProvider(create: (_) => FeedCubit(repository: socialRepository)),
        BlocProvider(create: (_) => ExploreCubit(repository: socialRepository)),
        BlocProvider(create: (_) => ReelsCubit(repository: socialRepository)),
        BlocProvider(
          create: (_) => ProfileCubit(
            repository: socialRepository,
            userId: authRepository.currentUserId,
          ),
        ),
      ],
      child: const _ShellScaffold(),
    );
  }
}

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold();

  @override
  Widget build(BuildContext context) {
    const screens = [
      FeedScreen(),
      ExploreScreen(),
      CreateScreen(),
      ReelsScreen(),
      InstagramProfileScreen(),
    ];

    return BlocBuilder<ShellCubit, int>(
      builder: (context, currentIndex) {
        return Scaffold(
          body: IndexedStack(index: currentIndex, children: screens),
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: context.read<ShellCubit>().goTo,
            destinations: const [
              NavigationDestination(
                icon: Icon(CupertinoIcons.house),
                selectedIcon: Icon(CupertinoIcons.house_fill),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.search),
                selectedIcon: Icon(CupertinoIcons.search_circle_fill),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.add_circled),
                selectedIcon: Icon(CupertinoIcons.add_circled_solid),
                label: 'Create',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.play_rectangle),
                selectedIcon: Icon(CupertinoIcons.play_rectangle_fill),
                label: 'Reels',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.person),
                selectedIcon: Icon(CupertinoIcons.person_fill),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
