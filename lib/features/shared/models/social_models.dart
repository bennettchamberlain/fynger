import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class SocialUser extends Equatable {
  const SocialUser({
    required this.id,
    required this.username,
    required this.bio,
    required this.avatarUrl,
    required this.followers,
    required this.following,
    this.email = '',
  });

  final String id;
  final String username;
  final String bio;
  final String avatarUrl;
  final List<String> followers;
  final List<String> following;
  final String email;

  int get followersCount => followers.length;
  int get followingCount => following.length;

  bool isFollowedBy(String? viewerId) =>
      viewerId != null && followers.contains(viewerId);

  factory SocialUser.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};

    return SocialUser(
      id: snapshot.id,
      username: data['username'] as String? ?? 'creator',
      bio: data['bio'] as String? ?? 'No bio yet',
      avatarUrl: data['profile'] as String? ?? '',
      email: data['email'] as String? ?? '',
      followers: _stringList(data['followers']),
      following: _stringList(data['following']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    username,
    bio,
    avatarUrl,
    followers,
    following,
    email,
  ];
}

class SocialPost extends Equatable {
  const SocialPost({
    required this.id,
    required this.authorId,
    required this.username,
    required this.avatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.location,
    required this.likedBy,
    required this.likeCount,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String username;
  final String avatarUrl;
  final String imageUrl;
  final String caption;
  final String location;
  final List<String> likedBy;
  final int likeCount;
  final DateTime createdAt;

  bool isLikedBy(String? viewerId) =>
      viewerId != null && likedBy.contains(viewerId);

  SocialPost toggleLike(String viewerId) {
    final alreadyLiked = likedBy.contains(viewerId);
    final updatedLikedBy = alreadyLiked
        ? (likedBy.toList()..remove(viewerId))
        : (likedBy.toList()..add(viewerId));

    return copyWith(
      likedBy: updatedLikedBy,
      likeCount: alreadyLiked ? likeCount - 1 : likeCount + 1,
    );
  }

  SocialPost copyWith({List<String>? likedBy, int? likeCount}) {
    return SocialPost(
      id: id,
      authorId: authorId,
      username: username,
      avatarUrl: avatarUrl,
      imageUrl: imageUrl,
      caption: caption,
      location: location,
      likedBy: likedBy ?? this.likedBy,
      likeCount: likeCount ?? this.likeCount,
      createdAt: createdAt,
    );
  }

  factory SocialPost.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    final likedBy = _stringList(data['like']);

    return SocialPost(
      id: (data['postId'] as String?) ?? snapshot.id,
      authorId: data['uid'] as String? ?? '',
      username: data['username'] as String? ?? 'creator',
      avatarUrl: data['profileImage'] as String? ?? '',
      imageUrl: data['postImage'] as String? ?? '',
      caption: data['caption'] as String? ?? '',
      location: data['location'] as String? ?? '',
      likedBy: likedBy,
      likeCount: data['likeCount'] as int? ?? likedBy.length,
      createdAt: _readTimestamp(data['time']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    authorId,
    username,
    avatarUrl,
    imageUrl,
    caption,
    location,
    likedBy,
    likeCount,
    createdAt,
  ];
}

class SocialReel extends Equatable {
  const SocialReel({
    required this.id,
    required this.authorId,
    required this.username,
    required this.avatarUrl,
    required this.videoUrl,
    required this.caption,
    required this.likedBy,
    required this.likeCount,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String username;
  final String avatarUrl;
  final String videoUrl;
  final String caption;
  final List<String> likedBy;
  final int likeCount;
  final DateTime createdAt;

  bool isLikedBy(String? viewerId) =>
      viewerId != null && likedBy.contains(viewerId);

  SocialReel toggleLike(String viewerId) {
    final alreadyLiked = likedBy.contains(viewerId);
    final updatedLikedBy = alreadyLiked
        ? (likedBy.toList()..remove(viewerId))
        : (likedBy.toList()..add(viewerId));

    return copyWith(
      likedBy: updatedLikedBy,
      likeCount: alreadyLiked ? likeCount - 1 : likeCount + 1,
    );
  }

  SocialReel copyWith({List<String>? likedBy, int? likeCount}) {
    return SocialReel(
      id: id,
      authorId: authorId,
      username: username,
      avatarUrl: avatarUrl,
      videoUrl: videoUrl,
      caption: caption,
      likedBy: likedBy ?? this.likedBy,
      likeCount: likeCount ?? this.likeCount,
      createdAt: createdAt,
    );
  }

  factory SocialReel.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    final likedBy = _stringList(data['like']);

    return SocialReel(
      id: (data['postId'] as String?) ?? snapshot.id,
      authorId: data['uid'] as String? ?? '',
      username: data['username'] as String? ?? 'creator',
      avatarUrl: data['profileImage'] as String? ?? '',
      videoUrl: data['reelsvideo'] as String? ?? '',
      caption: data['caption'] as String? ?? '',
      likedBy: likedBy,
      likeCount: data['likeCount'] as int? ?? likedBy.length,
      createdAt: _readTimestamp(data['time']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    authorId,
    username,
    avatarUrl,
    videoUrl,
    caption,
    likedBy,
    likeCount,
    createdAt,
  ];
}

DateTime _readTimestamp(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }

  return DateTime.now();
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList(growable: false);
  }

  return const [];
}
