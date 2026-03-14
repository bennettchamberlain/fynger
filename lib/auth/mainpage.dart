import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fynger/auth/auth_screen.dart';
import 'package:fynger/widgets/navigation.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  User? _currentUser;
  bool _isLoading = true;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 2;
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeAuth() async {
    try {
      // Get current user synchronously first
      _currentUser = FirebaseAuth.instance.currentUser;
      
      // Try to silently reload user if exists to refresh token
      if (_currentUser != null) {
        await _reconnectUser();
        
        // Check if user has a profile document in Firestore
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(_currentUser!.uid)
              .get();
          
          if (!userDoc.exists) {
            // User is authenticated but has no profile - they need to complete signup
            // Sign them out so they can complete signup
            if (kDebugMode) {
              debugPrint('User authenticated but profile not found. Signing out to allow signup completion.');
            }
            if (mounted) {
              // Sign out the user so they can complete signup
              await FirebaseAuth.instance.signOut();
              setState(() {
                _currentUser = null; // This will trigger AuthScreen
                _isLoading = false; // Stop loading so AuthScreen can show
              });
            }
            return;
          }
        } catch (e) {
          // If we can't check the profile, continue anyway
          if (kDebugMode) {
            debugPrint('Error checking user profile: $e');
          }
        }
      }
      
      // Listen to auth state changes
      _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
        (User? user) {
          if (mounted) {
            setState(() {
              _currentUser = user;
              _isLoading = false;
              _reconnectAttempts = 0; // Reset on successful auth state change
            });
          }
        },
        onError: (error) {
          if (mounted) {
            if (kDebugMode) {
              debugPrint('Auth state error: $error');
            }
            // Don't handle error here - let it be handled by reconnection logic
          }
        },
      );
      
      // Set loading to false after initial check
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        if (kDebugMode) {
          debugPrint('Error initializing auth: $e');
        }
        await _handleReconnectFailure();
      }
    }
  }

  Future<void> _reconnectUser() async {
    if (_currentUser == null || _reconnectAttempts >= _maxReconnectAttempts) {
      if (_reconnectAttempts >= _maxReconnectAttempts) {
        await _handleReconnectFailure();
      }
      return;
    }

    _reconnectAttempts++;

    try {
      // Silently reload user to refresh token and get latest user data
      await _currentUser!.reload();
      _currentUser = FirebaseAuth.instance.currentUser;
      
      if (kDebugMode) {
        debugPrint('User reconnected successfully');
      }
      
      // Reset attempts on success
      _reconnectAttempts = 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Reconnection attempt $_reconnectAttempts failed: $e');
      }
      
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
    await FirebaseAuth.instance.signOut();
    
    setState(() {
      _currentUser = null;
      _isLoading = false;
      _reconnectAttempts = 0;
    });

    // Show dismissible dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Session Expired'),
            content: const Text('You have been logged out. Please log in again.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Show auth screen if no user
    if (_currentUser == null) {
      return const AuthScreen();
    }

    // Show navigation screen if user is authenticated
    return const Navigations_Screen();
  }
}
