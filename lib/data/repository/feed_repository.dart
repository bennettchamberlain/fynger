import 'package:cloud_firestore/cloud_firestore.dart';

enum FeedSortOption {
  chronological, // Order by time (newest first)
  alphabetical,  // Order by username A-Z
  likeCount,     // Order by like count (most liked first)
}

class FeedRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get posts stream with optional sorting
  Stream<QuerySnapshot> getPostsStream({
    FeedSortOption sortOption = FeedSortOption.chronological,
  }) {
    Query query = _firestore.collection('posts');

    switch (sortOption) {
      case FeedSortOption.chronological:
        query = query.orderBy('time', descending: true);
        break;
      case FeedSortOption.alphabetical:
        query = query.orderBy('username', descending: false);
        break;
      case FeedSortOption.likeCount:
        // Use likeCount field if available, otherwise fallback to chronological
        query = query.orderBy('likeCount', descending: true);
        break;
    }

    return query.snapshots();
  }

  /// Get posts with like count sorting
  /// Uses likeCount field if available, otherwise calculates from like array
  Future<List<QueryDocumentSnapshot>> getPostsSortedByLikes() async {
    try {
      // Try to use likeCount field first (more efficient)
      final snapshot = await _firestore
          .collection('posts')
          .orderBy('likeCount', descending: true)
          .get();
      return snapshot.docs;
    } catch (e) {
      // Fallback: fetch all and sort by like array length
      final snapshot = await _firestore
          .collection('posts')
          .orderBy('time', descending: true)
          .get();

      final posts = snapshot.docs.toList();
      
      // Sort by like count (descending)
      posts.sort((a, b) {
        // Try likeCount field first, then fallback to array length
        final aLikes = a.data()['likeCount'] as int? ?? 
                      (a.data()['like'] as List?)?.length ?? 0;
        final bLikes = b.data()['likeCount'] as int? ?? 
                      (b.data()['like'] as List?)?.length ?? 0;
        return bLikes.compareTo(aLikes);
      });

      return posts;
    }
  }

  /// Get posts stream with like count sorting
  /// Note: This creates a stream that fetches and sorts periodically
  Stream<List<QueryDocumentSnapshot>> getPostsStreamSortedByLikes() {
    return Stream.periodic(
      const Duration(seconds: 2),
      (_) => getPostsSortedByLikes(),
    ).asyncMap((future) => future);
  }

  /// Get posts as a list (for one-time fetch)
  Future<List<QueryDocumentSnapshot>> getPosts({
    FeedSortOption sortOption = FeedSortOption.chronological,
  }) async {
    switch (sortOption) {
      case FeedSortOption.chronological:
        final snapshot = await _firestore
            .collection('posts')
            .orderBy('time', descending: true)
            .get();
        return snapshot.docs;

      case FeedSortOption.alphabetical:
        final snapshot = await _firestore
            .collection('posts')
            .orderBy('username', descending: false)
            .get();
        return snapshot.docs;

      case FeedSortOption.likeCount:
        // Use likeCount field for efficient sorting
        try {
          final snapshot = await _firestore
              .collection('posts')
              .orderBy('likeCount', descending: true)
              .get();
          return snapshot.docs;
        } catch (e) {
          // Fallback to manual sorting if likeCount field doesn't exist
          return await getPostsSortedByLikes();
        }
    }
  }
}
