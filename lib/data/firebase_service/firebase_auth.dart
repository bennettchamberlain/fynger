import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:fynger/data/firebase_service/firestor.dart';
import 'package:fynger/data/firebase_service/storage.dart';
import 'package:fynger/util/exeption.dart';
import 'package:image_picker/image_picker.dart';

class Authentication {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> Login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      // Ensure user is not null
      if (credential.user == null) {
        throw exceptions('Failed to sign in. Please try again.');
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email.';
          break;
        case 'wrong-password':
          errorMessage = 'Wrong password provided.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many requests. Please try again later.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled.';
          break;
        default:
          errorMessage = e.message ?? 'An error occurred during sign in.';
      }
      throw exceptions(errorMessage);
    } catch (e) {
      if (e is exceptions) {
        rethrow;
      }
      throw exceptions('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> Signup({
    required String email,
    required String password,
    required String passwordConfirme,
    required String username,
    required String bio,
    required dynamic profile, // Changed to dynamic to support both File and XFile
  }) async {
    // Validate inputs
    if (email.isEmpty || password.isEmpty || username.isEmpty || bio.isEmpty) {
      throw exceptions('Please enter all fields');
    }

    if (password != passwordConfirme) {
      throw exceptions('Password and confirm password do not match');
    }

    if (password.length < 6) {
      throw exceptions('Password must be at least 6 characters');
    }

    try {
      // Create user with email and password
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Ensure user is not null
      if (credential.user == null) {
        throw exceptions('Failed to create user. Please try again.');
      }

      // Upload profile image to storage
      String url = '';
      bool hasProfileImage = false;
      
      if (kIsWeb) {
        // On web, check if profile is XFile
        if (profile != null && profile is XFile) {
          hasProfileImage = true;
        }
      } else {
        // On mobile, check if profile is File and not empty
        if (profile != null && 
            profile is File && 
            profile.path.isNotEmpty && 
            profile != File('')) {
          hasProfileImage = true;
        }
      }
      
      if (hasProfileImage) {
        try {
          url = await StorageMethod().uploadImageToStorage('Profile', profile);
        } catch (e) {
          // If image upload fails, continue with default image
          url = '';
        }
      }

      // Create user document in Firestore
      await Firebase_Firestor().CreateUser(
        email: email.trim(),
        username: username.trim(),
        bio: bio.trim(),
        profile: url.isEmpty
            ? 'https://firebasestorage.googleapis.com/v0/b/instagram-8a227.appspot.com/o/person.png?alt=media&token=c6fcbe9d-f502-4aa1-8b4b-ec37339e78ab'
            : url,
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists with this email.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled.';
          break;
        default:
          errorMessage = e.message ?? 'An error occurred during sign up.';
      }
      throw exceptions(errorMessage);
    } catch (e) {
      if (e is exceptions) {
        rethrow;
      }
      throw exceptions('An unexpected error occurred: ${e.toString()}');
    }
  }
}
