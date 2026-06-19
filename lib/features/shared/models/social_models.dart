import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum PendingUploadStatus { uploading, failed }

class PendingPostUpload extends Equatable {
  const PendingPostUpload({
    required this.id,
    required this.localPreviewPath,
    required this.caption,
    required this.location,
    this.status = PendingUploadStatus.uploading,
    this.errorMessage,
  });

  final String id;
  final String localPreviewPath;
  final String caption;
  final String location;
  final PendingUploadStatus status;
  final String? errorMessage;

  PendingPostUpload copyWith({
    PendingUploadStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PendingPostUpload(
      id: id,
      localPreviewPath: localPreviewPath,
      caption: caption,
      location: location,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    id,
    localPreviewPath,
    caption,
    location,
    status,
    errorMessage,
  ];
}

class SocialUser extends Equatable {
  const SocialUser({
    required this.id,
    required this.username,
    required this.bio,
    required this.avatarUrl,
    required this.followers,
    required this.following,
    this.savedPostIds = const [],
    this.email = '',
  });

  final String id;
  final String username;
  final String bio;
  final String avatarUrl;
  final List<String> followers;
  final List<String> following;
  final List<String> savedPostIds;
  final String email;

  int get followersCount => followers.length;
  int get followingCount => following.length;

  bool isFollowedBy(String? viewerId) =>
      viewerId != null && followers.contains(viewerId);

  bool hasSavedPost(String postId) => savedPostIds.contains(postId);

  SocialUser copyWith({
    List<String>? followers,
    List<String>? following,
    List<String>? savedPostIds,
  }) {
    return SocialUser(
      id: id,
      username: username,
      bio: bio,
      avatarUrl: avatarUrl,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      savedPostIds: savedPostIds ?? this.savedPostIds,
      email: email,
    );
  }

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
      savedPostIds: _stringList(data['savedPosts']),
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
    savedPostIds,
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

class SocialStory extends Equatable {
  const SocialStory({
    required this.id,
    required this.authorId,
    required this.username,
    required this.avatarUrl,
    required this.mediaUrl,
    required this.caption,
    required this.createdAt,
    required this.expiresAt,
    required this.viewers,
  });

  final String id;
  final String authorId;
  final String username;
  final String avatarUrl;
  final String mediaUrl;
  final String caption;
  final DateTime createdAt;
  final DateTime expiresAt;
  final List<String> viewers;

  bool get isActive => expiresAt.isAfter(DateTime.now());

  bool isViewedBy(String? viewerId) =>
      viewerId != null && viewers.contains(viewerId);

  factory SocialStory.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return SocialStory(
      id: snapshot.id,
      authorId: data['authorId'] as String? ?? '',
      username: data['username'] as String? ?? 'creator',
      avatarUrl: data['avatarUrl'] as String? ?? '',
      mediaUrl: data['mediaUrl'] as String? ?? '',
      caption: data['caption'] as String? ?? '',
      createdAt: _readTimestamp(data['createdAt']),
      expiresAt: _readTimestamp(data['expiresAt']),
      viewers: _stringList(data['viewers']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    authorId,
    username,
    avatarUrl,
    mediaUrl,
    caption,
    createdAt,
    expiresAt,
    viewers,
  ];
}

class StoryTray extends Equatable {
  const StoryTray({
    required this.authorId,
    required this.username,
    required this.avatarUrl,
    required this.stories,
    required this.hasUnseen,
    required this.latestAt,
  });

  final String authorId;
  final String username;
  final String avatarUrl;
  final List<SocialStory> stories;
  final bool hasUnseen;
  final DateTime latestAt;

  @override
  List<Object?> get props => [
    authorId,
    username,
    avatarUrl,
    stories,
    hasUnseen,
    latestAt,
  ];
}

class ActivityEntry extends Equatable {
  const ActivityEntry({
    required this.id,
    required this.type,
    required this.actorId,
    required this.actorUsername,
    required this.actorAvatarUrl,
    required this.targetId,
    required this.targetType,
    required this.previewUrl,
    required this.previewText,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String actorId;
  final String actorUsername;
  final String actorAvatarUrl;
  final String targetId;
  final String targetType;
  final String previewUrl;
  final String previewText;
  final DateTime createdAt;

  factory ActivityEntry.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return ActivityEntry(
      id: snapshot.id,
      type: data['type'] as String? ?? 'activity',
      actorId: data['actorId'] as String? ?? '',
      actorUsername: data['actorUsername'] as String? ?? 'creator',
      actorAvatarUrl: data['actorAvatarUrl'] as String? ?? '',
      targetId: data['targetId'] as String? ?? '',
      targetType: data['targetType'] as String? ?? '',
      previewUrl: data['previewUrl'] as String? ?? '',
      previewText: data['previewText'] as String? ?? '',
      createdAt: _readTimestamp(data['createdAt']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    actorId,
    actorUsername,
    actorAvatarUrl,
    targetId,
    targetType,
    previewUrl,
    previewText,
    createdAt,
  ];
}

class InboxEntry extends Equatable {
  const InboxEntry({
    required this.id,
    required this.senderId,
    required this.senderUsername,
    required this.senderAvatarUrl,
    required this.contentType,
    required this.targetId,
    required this.previewUrl,
    required this.previewTitle,
    required this.previewBody,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderUsername;
  final String senderAvatarUrl;
  final String contentType;
  final String targetId;
  final String previewUrl;
  final String previewTitle;
  final String previewBody;
  final String message;
  final DateTime createdAt;

  factory InboxEntry.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return InboxEntry(
      id: snapshot.id,
      senderId: data['senderId'] as String? ?? '',
      senderUsername: data['senderUsername'] as String? ?? 'creator',
      senderAvatarUrl: data['senderAvatarUrl'] as String? ?? '',
      contentType: data['contentType'] as String? ?? 'post',
      targetId: data['targetId'] as String? ?? '',
      previewUrl: data['previewUrl'] as String? ?? '',
      previewTitle: data['previewTitle'] as String? ?? '',
      previewBody: data['previewBody'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: _readTimestamp(data['createdAt']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    senderId,
    senderUsername,
    senderAvatarUrl,
    contentType,
    targetId,
    previewUrl,
    previewTitle,
    previewBody,
    message,
    createdAt,
  ];
}

DateTime _readTimestamp(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }

  return DateTime.now();
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList(growable: false);
  }

  return const [];
}
