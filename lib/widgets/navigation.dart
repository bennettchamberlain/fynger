import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fynger/screen/add_screen.dart';
import 'package:fynger/screen/explore.dart';
import 'package:fynger/screen/home.dart';
import 'package:fynger/screen/profile_screen.dart';
import 'package:fynger/screen/reelsScreen.dart';

class Navigations_Screen extends StatefulWidget {
  const Navigations_Screen({super.key});

  @override
  State<Navigations_Screen> createState() => _Navigations_ScreenState();
}

int _currentIndex = 0;

class _Navigations_ScreenState extends State<Navigations_Screen> {
  late PageController pageController;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    pageController = PageController();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    pageController.dispose();
  }

  void onPageChanged(int page) {
    setState(() {
      _currentIndex = page;
    });
  }

  void navigationTapped(int page) {
    pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const maxContentWidth = 600.0;
    const responsiveThreshold = 700.0;
    
    final useSpacers = screenWidth > responsiveThreshold;
    final contentWidth = useSpacers 
        ? maxContentWidth 
        : screenWidth;
    final sidePadding = useSpacers 
        ? (screenWidth - maxContentWidth) / 2 
        : 0.0;

    return StreamBuilder<User?>(
      stream: _auth.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final currentUser = snapshot.data;
        if (currentUser == null) {
          // User signed out, MainPage will handle navigation to AuthScreen
          // Just show loading - don't trigger any actions here
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // Handle auth errors - just show error, MainPage will handle reconnection
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Authentication error'),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          bottomNavigationBar: Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 4),
            color: Colors.white,
            child: Container(
              height: kBottomNavigationBarHeight + 16,
              child: Row(
                children: [
                  if (useSpacers) SizedBox(width: sidePadding),
                  Container(
                    width: contentWidth,
                    height: kBottomNavigationBarHeight + 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildNavItem(
                          context,
                          index: 0,
                          icon: CupertinoIcons.house,
                          tooltip: 'Home',
                        ),
                        _buildNavItem(
                          context,
                          index: 1,
                          icon: CupertinoIcons.search,
                          tooltip: 'Search',
                        ),
                        _buildNavItem(
                          context,
                          index: 2,
                          icon: CupertinoIcons.camera_circle,
                          tooltip: 'Camera',
                        ),
                        _buildNavItem(
                          context,
                          index: 3,
                          icon: CupertinoIcons.pencil_circle,
                          tooltip: 'Reels',
                        ),
                        _buildNavItem(
                          context,
                          index: 4,
                          icon: CupertinoIcons.person,
                          tooltip: 'Profile',
                        ),
                      ],
                    ),
                  ),
                  if (useSpacers) SizedBox(width: sidePadding),
                ],
              ),
            ),
          ),
          body: PageView(
            controller: pageController,
            onPageChanged: onPageChanged,
            children: [
              HomeScreen(),
              ExploreScreen(),
              AddScreen(),
              ReelScreen(),
              ProfileScreen(
                Uid: currentUser.uid,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String tooltip,
  }) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => navigationTapped(index),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              height: kBottomNavigationBarHeight + 16,
              alignment: Alignment.center,
              child: SizedBox(
                width: 24,
                height: 24,
                child: Icon(
                  icon,
                  color: isSelected ? Colors.black : Colors.grey,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
