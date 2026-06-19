import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fynger/data/firebase_service/storage.dart';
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

  Stream<List<StoryTray>> watchStoryTrays() {
    return _firestore
        .collection('stories')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final viewerId = currentUserId;
          final stories = snapshot.docs
              .map(SocialStory.fromDocument)
              .where((story) => story.mediaUrl.isNotEmpty && story.isActive)
              .toList(growable: false);

          final grouped = <String, List<SocialStory>>{};
          for (final story in stories) {
            grouped.putIfAbsent(story.authorId, () => []).add(story);
          }

          final trays =
              grouped.entries
                  .map((entry) {
                    final authorStories = entry.value
                      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
                    final latestStory = authorStories.last;
                    return StoryTray(
                      authorId: latestStory.authorId,
                      username: latestStory.username,
                      avatarUrl: latestStory.avatarUrl,
                      stories: authorStories,
                      hasUnseen: viewerId == null
                          ? false
                          : authorStories.any(
                              (story) => !story.isViewedBy(viewerId),
                            ),
                      latestAt: latestStory.createdAt,
                    );
                  })
                  .toList(growable: false)
                ..sort((a, b) => b.latestAt.compareTo(a.latestAt));

          return trays;
        });
  }

  Stream<List<SocialPost>> watchExplorePosts() => watchFeedPosts();

  Stream<List<SocialUser>> searchUsers(String query) {
    final normalized = query.trim().toLowerCase();

    return _firestore.collection('users').snapshots().map((snapshot) {
      final users = snapshot.docs
          .map(SocialUser.fromDocument)
          .where((user) => user.id != currentUserId)
          .toList(growable: false);

      if (normalized.isEmpty) {
        return users;
      }

      return users
          .where(
            (user) =>
                user.username.toLowerCase().contains(normalized) ||
                user.bio.toLowerCase().contains(normalized),
          )
          .toList(growable: false);
    });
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

  Stream<List<SocialPost>> watchSavedPosts() {
    final uid = currentUserId;
    if (uid == null) {
      return Stream.value(const []);
    }

    return _firestore.collection('users').doc(uid).snapshots().asyncMap((
      snapshot,
    ) async {
      if (!snapshot.exists) {
        return const <SocialPost>[];
      }

      final user = SocialUser.fromDocument(snapshot);
      return _loadPostsByIds(user.savedPostIds);
    });
  }

  Stream<List<ActivityEntry>> watchActivity() {
    final uid = currentUserId;
    if (uid == null) {
      return Stream.value(const []);
    }

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('activity')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ActivityEntry.fromDocument)
              .toList(growable: false),
        );
  }

  Stream<List<InboxEntry>> watchInbox() {
    final uid = currentUserId;
    if (uid == null) {
      return Stream.value(const []);
    }

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('inbox')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(InboxEntry.fromDocument)
              .toList(growable: false),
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

    final actor = await _requireCurrentUserProfile();
    final isLiked = post.isLikedBy(viewerId);
    await _firestore.collection('posts').doc(post.id).update({
      'like': isLiked
          ? FieldValue.arrayRemove([viewerId])
          : FieldValue.arrayUnion([viewerId]),
      'likeCount': FieldValue.increment(isLiked ? -1 : 1),
    });

    if (!isLiked && post.authorId != viewerId) {
      await _publishActivity(
        recipientId: post.authorId,
        type: 'like',
        actor: actor,
        targetId: post.id,
        targetType: 'post',
        previewUrl: post.imageUrl,
        previewText: '${actor.username} liked your post',
      );
    }
  }

  Future<void> toggleReelLike(SocialReel reel) async {
    final viewerId = currentUserId;
    if (viewerId == null) {
      throw StateError('A signed-in user is required to like a reel.');
    }

    final actor = await _requireCurrentUserProfile();
    final isLiked = reel.isLikedBy(viewerId);
    await _firestore.collection('reels').doc(reel.id).update({
      'like': isLiked
          ? FieldValue.arrayRemove([viewerId])
          : FieldValue.arrayUnion([viewerId]),
      'likeCount': FieldValue.increment(isLiked ? -1 : 1),
    });

    if (!isLiked && reel.authorId != viewerId) {
      await _publishActivity(
        recipientId: reel.authorId,
        type: 'reel_like',
        actor: actor,
        targetId: reel.id,
        targetType: 'reel',
        previewUrl: reel.avatarUrl,
        previewText: '${actor.username} liked your reel',
      );
    }
  }

  Future<void> toggleSavedPost(String postId) async {
    final uid = currentUserId;
    if (uid == null) {
      throw StateError('A signed-in user is required to save a post.');
    }

    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (!snapshot.exists) {
      throw StateError('Your profile could not be loaded.');
    }

    final user = SocialUser.fromDocument(snapshot);
    final isSaved = user.savedPostIds.contains(postId);
    await _firestore.collection('users').doc(uid).update({
      'savedPosts': isSaved
          ? FieldValue.arrayRemove([postId])
          : FieldValue.arrayUnion([postId]),
    });
  }

  Future<void> toggleFollow(String targetUserId) async {
    final viewerId = currentUserId;
    if (viewerId == null) {
      throw StateError('A signed-in user is required to follow profiles.');
    }

    final viewer = await _requireCurrentUserProfile();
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

    if (!isFollowing && targetUserId != viewerId) {
      await _publishActivity(
        recipientId: targetUserId,
        type: 'follow',
        actor: viewer,
        targetId: targetUserId,
        targetType: 'profile',
        previewUrl: viewer.avatarUrl,
        previewText: '${viewer.username} started following you',
      );
    }
  }

  Future<StoryTray> createStory({
    required dynamic imageFile,
    required String caption,
  }) async {
    final actor = await _requireCurrentUserProfile();
    final mediaUrl = await StorageMethod().uploadImageToStorage(
      'Stories',
      imageFile,
    );
    final storyRef = _firestore.collection('stories').doc();
    final now = DateTime.now();

    await storyRef.set({
      'authorId': actor.id,
      'username': actor.username,
      'avatarUrl': actor.avatarUrl,
      'mediaUrl': mediaUrl,
      'caption': caption.trim(),
      'createdAt': now,
      'expiresAt': now.add(const Duration(hours: 24)),
      'viewers': <String>[actor.id],
    });

    final snapshot = await _firestore
        .collection('stories')
        .where('authorId', isEqualTo: actor.id)
        .orderBy('createdAt')
        .get();

    final stories = snapshot.docs
        .map(SocialStory.fromDocument)
        .where((story) => story.mediaUrl.isNotEmpty && story.isActive)
        .toList(growable: false);

    final authorStories = stories.isEmpty
        ? [
            SocialStory(
              id: storyRef.id,
              authorId: actor.id,
              username: actor.username,
              avatarUrl: actor.avatarUrl,
              mediaUrl: mediaUrl,
              caption: caption.trim(),
              createdAt: now,
              expiresAt: now.add(const Duration(hours: 24)),
              viewers: [actor.id],
            ),
          ]
        : stories;
    final latestStory = authorStories.last;

    return StoryTray(
      authorId: actor.id,
      username: actor.username,
      avatarUrl: actor.avatarUrl,
      stories: authorStories,
      hasUnseen: false,
      latestAt: latestStory.createdAt,
    );
  }

  Future<String> createPost({
    required dynamic imageFile,
    required String caption,
    required String location,
  }) async {
    final actor = await _requireCurrentUserProfile();
    final postUrl = await StorageMethod().uploadImageToStorage('post', imageFile);
    final postRef = _firestore.collection('posts').doc();
    final now = DateTime.now();

    await postRef.set({
      'postImage': postUrl,
      'username': actor.username,
      'profileImage': actor.avatarUrl,
      'caption': caption.trim(),
      'location': location.trim(),
      'uid': actor.id,
      'postId': postRef.id,
      'like': <String>[],
      'likeCount': 0,
      'time': now,
    });

    return postRef.id;
  }

  Future<void> markStoryViewed({
    required String storyId,
    required String authorId,
  }) async {
    final viewerId = currentUserId;
    if (viewerId == null || viewerId == authorId) {
      return;
    }

    await _firestore.collection('stories').doc(storyId).update({
      'viewers': FieldValue.arrayUnion([viewerId]),
    });
  }

  Future<void> sharePost({
    required SocialPost post,
    required String recipientId,
    String message = '',
  }) async {
    final actor = await _requireCurrentUserProfile();
    await _writeShare(
      recipientId: recipientId,
      contentType: 'post',
      targetId: post.id,
      previewUrl: post.imageUrl,
      previewTitle: post.username,
      previewBody: post.caption,
      message: message,
      actor: actor,
    );
  }

  Future<void> shareReel({
    required SocialReel reel,
    required String recipientId,
    String message = '',
  }) async {
    final actor = await _requireCurrentUserProfile();
    await _writeShare(
      recipientId: recipientId,
      contentType: 'reel',
      targetId: reel.id,
      previewUrl: reel.avatarUrl,
      previewTitle: reel.username,
      previewBody: reel.caption,
      message: message,
      actor: actor,
    );
  }

  Future<void> _writeShare({
    required String recipientId,
    required String contentType,
    required String targetId,
    required String previewUrl,
    required String previewTitle,
    required String previewBody,
    required String message,
    required SocialUser actor,
  }) async {
    if (recipientId == actor.id) {
      throw StateError('You cannot share content to yourself.');
    }

    final shareRef = _firestore
        .collection('users')
        .doc(recipientId)
        .collection('inbox')
        .doc();
    final now = DateTime.now();

    await shareRef.set({
      'senderId': actor.id,
      'senderUsername': actor.username,
      'senderAvatarUrl': actor.avatarUrl,
      'contentType': contentType,
      'targetId': targetId,
      'previewUrl': previewUrl,
      'previewTitle': previewTitle,
      'previewBody': previewBody,
      'message': message.trim(),
      'createdAt': now,
    });

    await _publishActivity(
      recipientId: recipientId,
      type: 'share',
      actor: actor,
      targetId: targetId,
      targetType: contentType,
      previewUrl: previewUrl,
      previewText: message.trim().isEmpty
          ? '${actor.username} shared a $contentType with you'
          : '${actor.username}: ${message.trim()}',
    );
  }

  Future<SocialUser> _requireCurrentUserProfile() async {
    final uid = currentUserId;
    if (uid == null) {
      throw StateError('Your session has expired. Please sign in again.');
    }

    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (!snapshot.exists) {
      throw StateError('Your profile could not be loaded.');
    }

    return SocialUser.fromDocument(snapshot);
  }

  Future<List<SocialPost>> _loadPostsByIds(List<String> postIds) async {
    if (postIds.isEmpty) {
      return const [];
    }

    final results = <SocialPost>[];
    for (final chunk in _chunk(postIds, 10)) {
      final snapshot = await _firestore
          .collection('posts')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      results.addAll(
        snapshot.docs
            .map(SocialPost.fromDocument)
            .where((post) => post.imageUrl.isNotEmpty),
      );
    }

    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  Future<void> _publishActivity({
    required String recipientId,
    required String type,
    required SocialUser actor,
    required String targetId,
    required String targetType,
    required String previewUrl,
    required String previewText,
  }) async {
    final activityRef = _firestore
        .collection('users')
        .doc(recipientId)
        .collection('activity')
        .doc();

    await activityRef.set({
      'type': type,
      'actorId': actor.id,
      'actorUsername': actor.username,
      'actorAvatarUrl': actor.avatarUrl,
      'targetId': targetId,
      'targetType': targetType,
      'previewUrl': previewUrl,
      'previewText': previewText,
      'createdAt': DateTime.now(),
    });
  }
}

Iterable<List<String>> _chunk(List<String> items, int size) sync* {
  for (var index = 0; index < items.length; index += size) {
    final end = (index + size < items.length) ? index + size : items.length;
    yield items.sublist(index, end);
  }
}
