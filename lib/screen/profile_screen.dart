import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fynger/auth/auth_screen.dart';
import 'package:fynger/auth/mainpage.dart';
import 'package:fynger/data/firebase_service/firestor.dart';
import 'package:fynger/data/model/usermodel.dart';
import 'package:fynger/screen/post_screen.dart';
import 'package:fynger/util/image_cached.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatefulWidget {
  final String Uid;
  const ProfileScreen({super.key, required this.Uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  int post_lenght = 0;
  bool yourse = false;
  List following = [];
  bool follow = false;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 2;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkIfOwnProfile();
    getdata();
  }

  void _checkIfOwnProfile() {
    final currentUser = _auth.currentUser;
    if (currentUser != null && widget.Uid == currentUser.uid) {
      setState(() {
        yourse = true;
      });
    }
  }

  Future<void> _reconnectUser() async {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      await _handleReconnectFailure();
      return;
    }

    _reconnectAttempts++;

    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        // Silently reload user to refresh token
        await currentUser.reload();
        // Get fresh user instance
        final refreshedUser = _auth.currentUser;
        if (refreshedUser == null) {
          throw Exception('User session expired');
        }
        // Reset attempts on success
        _reconnectAttempts = 0;
      } else {
        throw Exception('No user found');
      }
    } catch (e) {
      // Wait a bit before retrying
      await Future.delayed(const Duration(milliseconds: 500));

      // If we haven't exceeded max attempts, try again silently
      if (_reconnectAttempts < _maxReconnectAttempts) {
        await _reconnectUser();
      } else {
        // All retries failed
        await _handleReconnectFailure();
      }
    }
  }

  Future<void> _handleReconnectFailure() async {
    if (!mounted) return;

    // Sign out the user
    await _auth.signOut();

    // Show dismissible dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Session Expired'),
            content: const Text(
              'You have been logged out. Please log in again.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Navigate back to root (MainPage will show AuthScreen)
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const MainPage()),
                    (route) => false,
                  );
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> getdata() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      // Silently try to reconnect (limited attempts)
      await _reconnectUser();
      return;
    }

    try {
      DocumentSnapshot snap = await _firebaseFirestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (snap.exists && snap.data() != null) {
        final data = snap.data() as Map<String, dynamic>;
        following = data['following'] as List? ?? [];
        if (following.contains(widget.Uid)) {
          setState(() {
            follow = true;
          });
        }
      }
    } catch (e) {
      // Only try to reconnect if it's an auth error and we haven't exceeded attempts
      if ((e.toString().contains('permission') ||
              e.toString().contains('unauthenticated') ||
              e.toString().contains('auth')) &&
          _reconnectAttempts < _maxReconnectAttempts) {
        await _reconnectUser();
      } else {
        print('Error getting following data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: FutureBuilder(
                  future: Firebase_Firestor().getUser(UID: widget.Uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      final errorMessage = error.toString();

                      // Check if it's a "profile not found" error and user is viewing their own profile
                      if (errorMessage.contains('profile not found') ||
                          errorMessage.contains('User profile not found')) {
                        final currentUser = _auth.currentUser;
                        if (currentUser != null &&
                            widget.Uid == currentUser.uid) {
                          // User is viewing their own profile but it doesn't exist
                          // Redirect to signup to complete profile
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const AuthScreen(),
                              ),
                              (route) => false,
                            );
                            // Show dialog explaining they need to complete signup
                            showDialog(
                              context: context,
                              barrierDismissible: true,
                              builder: (dialogContext) {
                                return AlertDialog(
                                  title: const Text('Complete Your Profile'),
                                  content: const Text(
                                    'Your profile is incomplete. Please complete your signup to continue.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(dialogContext).pop();
                                      },
                                      child: const Text('OK'),
                                    ),
                                  ],
                                );
                              },
                            );
                          });
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('Setting up your profile...'),
                              ],
                            ),
                          );
                        }
                      }

                      // For other errors or viewing someone else's profile
                      // Silently try to reconnect on auth errors (limited attempts)
                      if ((errorMessage.contains('permission') ||
                              errorMessage.contains('unauthenticated') ||
                              errorMessage.contains('auth')) &&
                          _reconnectAttempts < _maxReconnectAttempts) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _reconnectUser();
                        });
                      }

                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              errorMessage.contains('profile not found')
                                  ? 'Profile not found'
                                  : 'Error loading profile',
                            ),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return Head(snapshot.data!);
                  },
                ),
              ),
              StreamBuilder(
                stream: _firebaseFirestore
                    .collection('posts')
                    .where('uid', isEqualTo: widget.Uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverToBoxAdapter(
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    // Silently try to reconnect on error (limited attempts)
                    if (_reconnectAttempts < _maxReconnectAttempts) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _reconnectUser();
                      });
                    }
                    return SliverToBoxAdapter(
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text('Error loading posts'),
                          ],
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return SliverToBoxAdapter(
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  post_lenght = snapshot.data!.docs.length;
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final snap = snapshot.data!.docs[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => PostScreen(snap.data()),
                            ),
                          );
                        },
                        child: CachedImage(snap['postImage']),
                      );
                    }, childCount: post_lenght),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: non_constant_identifier_names
  Widget Head(Usermodel user) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
                child: ClipOval(
                  child: SizedBox(
                    width: 80.w,
                    height: 80.h,
                    child: CachedImage(user.profile),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 35.w),
                      Text(
                        post_lenght.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(width: 53.w),
                      Text(
                        user.followers.length.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(width: 70.w),
                      Text(
                        user.following.length.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      SizedBox(width: 30.w),
                      Text('Posts', style: TextStyle(fontSize: 13.sp)),
                      SizedBox(width: 25.w),
                      Text('Followers', style: TextStyle(fontSize: 13.sp)),
                      SizedBox(width: 19.w),
                      Text('Following', style: TextStyle(fontSize: 13.sp)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  user.bio,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Visibility(
            visible: !follow,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: GestureDetector(
                onTap: () {
                  if (yourse == false) {
                    Firebase_Firestor().flollow(uid: widget.Uid);
                    setState(() {
                      follow = true;
                    });
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 30.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: yourse ? Colors.grey.shade200 : Colors.blue,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: yourse ? Colors.grey.shade400 : Colors.blue,
                    ),
                  ),
                  child: yourse
                      ? Text('Edit Your Profile')
                      : Text('Follow', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
          Visibility(
            visible: follow,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Firebase_Firestor().flollow(uid: widget.Uid);
                        setState(() {
                          follow = false;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        height: 30.h,
                        width: 100.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text('Unfollow'),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      height: 30.h,
                      width: 100.w,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        'Message',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.h),
          SizedBox(
            width: double.infinity,
            height: 30.h,
            child: const TabBar(
              unselectedLabelColor: Colors.grey,
              labelColor: Colors.black,
              indicatorColor: Colors.black,
              tabs: [
                const Icon(CupertinoIcons.square_grid_2x2, color: Colors.black),
                const Icon(CupertinoIcons.play_rectangle, color: Colors.black),
                const Icon(CupertinoIcons.person, color: Colors.black),
              ],
            ),
          ),
          SizedBox(height: 5.h),
        ],
      ),
    );
  }
}
