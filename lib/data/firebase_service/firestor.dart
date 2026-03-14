
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fynger/data/model/usermodel.dart';
import 'package:fynger/util/exeption.dart';
import 'package:uuid/uuid.dart';

class Firebase_Firestor {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool> CreateUser({
    required String email,
    required String username,
    required String bio,
    required String profile,
  }) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        throw exceptions('User not authenticated. Cannot create user profile.');
      }
      
      await _firebaseFirestore
          .collection('users')
          .doc(currentUserId)
          .set({
        'email': email,
        'username': username,
        'bio': bio,
        'profile': profile,
        'followers': [],
        'following': [],
      });
      
      // Verify the document was created
      final createdDoc = await _firebaseFirestore
          .collection('users')
          .doc(currentUserId)
          .get();
      
      if (!createdDoc.exists) {
        throw exceptions('Failed to create user profile. Please try again.');
      }
      
      return true;
    } on exceptions catch (e) {
      print('CreateUser exception: ${e.message}');
      rethrow;
    } on FirebaseException catch (e) {
      print('CreateUser FirebaseException: ${e.code} - ${e.message}');
      throw exceptions('Firebase error creating user: ${e.message ?? e.code}');
    } catch (e) {
      print('CreateUser unexpected error: $e');
      throw exceptions('Failed to create user profile: $e');
    }
  }

  Future<Usermodel> getUser({String? UID}) async {
    try {
      final userId = UID ?? _auth.currentUser?.uid;
      if (userId == null) {
        throw exceptions('User not authenticated. Please log in again.');
      }
      
      final user = await _firebaseFirestore
          .collection('users')
          .doc(userId)
          .get();
      
      if (!user.exists) {
        print('User document does not exist for UID: $userId');
        throw exceptions('User profile not found. Please complete your profile setup.');
      }
      
      if (user.data() == null) {
        print('User document exists but has no data for UID: $userId');
        throw exceptions('User profile data is incomplete. Please update your profile.');
      }
      
      final snapuser = user.data()!;
      return Usermodel(
          snapuser['bio'] ?? '',
          snapuser['email'] ?? '',
          snapuser['followers'] ?? [],
          snapuser['following'] ?? [],
          snapuser['profile'] ?? '',
          snapuser['username'] ?? '');
    } on exceptions catch (e) {
      print('getUser exception: ${e.message}');
      rethrow;
    } on FirebaseException catch (e) {
      print('getUser FirebaseException: ${e.code} - ${e.message}');
      throw exceptions('Firebase error: ${e.message ?? e.code}');
    } catch (e) {
      print('getUser unexpected error: $e');
      throw exceptions('Failed to get user: $e');
    }
  }

  Future<bool> CreatePost({
    required String postImage,
    required String caption,
    required String location,
  }) async {
    try {
      var uid = Uuid().v4();
      DateTime data = DateTime.now();
      
      // Check if user document exists before proceeding
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        throw exceptions('User not authenticated. Please log in again.');
      }
      
      Usermodel user;
      try {
        user = await getUser();
      } catch (e) {
        print('Error getting user: $e');
        throw exceptions('User profile not found. Please complete your profile setup first.');
      }
      
      await _firebaseFirestore.collection('posts').doc(uid).set({
        'postImage': postImage,
        'username': user.username,
        'profileImage': user.profile,
        'caption': caption,
        'location': location,
        'uid': currentUserId,
        'postId': uid,
        'like': [],
        'likeCount': 0, // Add likeCount field for better sorting performance
        'time': data
      });
      return true;
    } on exceptions catch (e) {
      print('CreatePost exception: ${e.message}');
      rethrow;
    } on FirebaseException catch (e) {
      print('CreatePost FirebaseException: ${e.message}');
      throw exceptions('Firebase error: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      print('CreatePost unexpected error: $e');
      throw exceptions('Failed to create post: $e');
    }
  }

  Future<bool> CreatReels({
    required String video,
    required String caption,
  }) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        throw exceptions('User not authenticated. Please log in again.');
      }

      var uid = Uuid().v4();
      DateTime data = DateTime.now();
      Usermodel user = await getUser();
      await _firebaseFirestore.collection('reels').doc(uid).set({
        'reelsvideo': video,
        'username': user.username,
        'profileImage': user.profile,
        'caption': caption,
        'uid': currentUserId,
        'postId': uid,
        'like': [],
        'time': data
      });
      return true;
    } on exceptions catch (e) {
      print('CreatReels exception: ${e.message}');
      rethrow;
    } on FirebaseException catch (e) {
      print('CreatReels FirebaseException: ${e.code} - ${e.message}');
      throw exceptions('Firebase error creating reel: ${e.message ?? e.code}');
    } catch (e) {
      print('CreatReels unexpected error: $e');
      throw exceptions('Failed to create reel: $e');
    }
  }

  Future<bool> Comments({
    required String comment,
    required String type,
    required String uidd,
  }) async {
    var uid = Uuid().v4();
    Usermodel user = await getUser();
    await _firebaseFirestore
        .collection(type)
        .doc(uidd)
        .collection('comments')
        .doc(uid)
        .set({
      'comment': comment,
      'username': user.username,
      'profileImage': user.profile,
      'CommentUid': uid,
    });
    return true;
  }

  Future<String> like({
    required List like,
    required String type,
    required String uid,
    required String postId,
  }) async {
    String res = 'some error';
    try {
      if (like.contains(uid)) {
        await _firebaseFirestore.collection(type).doc(postId).update({
          'like': FieldValue.arrayRemove([uid]),
          'likeCount': FieldValue.increment(-1), // Update likeCount
        });
      } else {
        await _firebaseFirestore.collection(type).doc(postId).update({
          'like': FieldValue.arrayUnion([uid]),
          'likeCount': FieldValue.increment(1), // Update likeCount
        });
      }
      res = 'seccess';
    } on Exception catch (e) {
      res = e.toString();
    }
    return res;
  }

  Future<void> flollow({
    required String uid,
  }) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        throw exceptions('User not authenticated. Please log in again.');
      }

      DocumentSnapshot snap = await _firebaseFirestore
          .collection('users')
          .doc(currentUserId)
          .get();
      
      if (!snap.exists || snap.data() == null) {
        throw exceptions('User profile not found. Please complete your profile setup.');
      }

      final data = snap.data() as Map<String, dynamic>;
      List following = data['following'] as List? ?? [];
      
      if (following.contains(uid)) {
        await _firebaseFirestore
            .collection('users')
            .doc(currentUserId)
            .update({
          'following': FieldValue.arrayRemove([uid])
        });
        await _firebaseFirestore.collection('users').doc(uid).update({
          'followers': FieldValue.arrayRemove([currentUserId])
        });
      } else {
        await _firebaseFirestore
            .collection('users')
            .doc(currentUserId)
            .update({
          'following': FieldValue.arrayUnion([uid])
        });
        await _firebaseFirestore.collection('users').doc(uid).update({
          'followers': FieldValue.arrayUnion([currentUserId])
        });
      }
    } on exceptions catch (e) {
      print('flollow exception: ${e.message}');
      rethrow;
    } on FirebaseException catch (e) {
      print('flollow FirebaseException: ${e.code} - ${e.message}');
      throw exceptions('Firebase error: ${e.message ?? e.code}');
    } catch (e) {
      print('flollow unexpected error: $e');
      throw exceptions('Failed to update follow status: $e');
    }
  }
}
