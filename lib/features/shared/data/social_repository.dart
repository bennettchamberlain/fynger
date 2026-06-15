import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fynger/features/shared/models/social_models.dart';

class SocialRepository {
  SocialRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get currentUserId => _auth.currentUser?.uid;

  Stream<List<SocialPost>> watchFeedPosts() {
    return _firestore
        .collection('posts')
        .orderBy('time', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(SocialPost.fromDocument)
              .where((post) => post.imageUrl.isNotEmpty)
              .toList(growable: false),
        );
  }

  Stream<List<SocialUser>> watchStoryUsers() {
    return _firestore
        .collection('users')
        .limit(12)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(SocialUser.fromDocument)
              .toList(growable: false),
        );
  }

  Stream<List<SocialPost>> watchExplorePosts() => watchFeedPosts();

  Stream<List<SocialUser>> searchUsers(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return Stream.value(const []);
    }

    return _firestore
        .collection('users')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(SocialUser.fromDocument)
              .where(
                (user) =>
                    user.username.toLowerCase().contains(normalized) ||
                    user.bio.toLowerCase().contains(normalized),
              )
              .toList(growable: false),
        );
  }

  Stream<List<SocialReel>> watchReels() {
    return _firestore
        .collection('reels')
        .orderBy('time', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(SocialReel.fromDocument)
              .where((reel) => reel.videoUrl.isNotEmpty)
              .toList(growable: false),
        );
  }

  Stream<SocialUser?> watchCurrentUser() {
    final uid = currentUserId;
    if (uid == null) {
      return Stream.value(null);
    }

    return watchUser(uid);
  }

  Stream<SocialUser?> watchUser(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.exists ? SocialUser.fromDocument(snapshot) : null,
        );
  }

  Stream<List<SocialPost>> watchPostsByUser(String userId) {
    return _firestore
        .collection('posts')
        .where('uid', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map(SocialPost.fromDocument)
              .where((post) => post.imageUrl.isNotEmpty)
              .toList();
          posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return posts;
        });
  }

  Future<void> togglePostLike(SocialPost post) async {
    final viewerId = currentUserId;
    if (viewerId == null) {
      throw StateError('A signed-in user is required to like a post.');
    }

    final isLiked = post.isLikedBy(viewerId);
    await _firestore.collection('posts').doc(post.id).update({
      'like': isLiked
          ? FieldValue.arrayRemove([viewerId])
          : FieldValue.arrayUnion([viewerId]),
      'likeCount': FieldValue.increment(isLiked ? -1 : 1),
    });
  }

  Future<void> toggleReelLike(SocialReel reel) async {
    final viewerId = currentUserId;
    if (viewerId == null) {
      throw StateError('A signed-in user is required to like a reel.');
    }

    final isLiked = reel.isLikedBy(viewerId);
    await _firestore.collection('reels').doc(reel.id).update({
      'like': isLiked
          ? FieldValue.arrayRemove([viewerId])
          : FieldValue.arrayUnion([viewerId]),
      'likeCount': FieldValue.increment(isLiked ? -1 : 1),
    });
  }

  Future<void> toggleFollow(String targetUserId) async {
    final viewerId = currentUserId;
    if (viewerId == null) {
      throw StateError('A signed-in user is required to follow profiles.');
    }

    final viewerSnapshot = await _firestore
        .collection('users')
        .doc(viewerId)
        .get();
    if (!viewerSnapshot.exists) {
      throw StateError('Your profile could not be loaded.');
    }

    final viewer = SocialUser.fromDocument(viewerSnapshot);
    final isFollowing = viewer.following.contains(targetUserId);
    final batch = _firestore.batch();

    batch.update(_firestore.collection('users').doc(viewerId), {
      'following': isFollowing
          ? FieldValue.arrayRemove([targetUserId])
          : FieldValue.arrayUnion([targetUserId]),
    });
    batch.update(_firestore.collection('users').doc(targetUserId), {
      'followers': isFollowing
          ? FieldValue.arrayRemove([viewerId])
          : FieldValue.arrayUnion([viewerId]),
    });

    await batch.commit();
  }
}
