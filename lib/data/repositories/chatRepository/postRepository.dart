// data/repositories/post_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../features/personalization/models/newsFeedModels/commentModel.dart';
import '../../../features/personalization/models/newsFeedModels/postModel.dart';

class PostRepository extends GetxController {
  static PostRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Create a new post
  Future<void> createPost(PostModel post) async {
    try {
      await _db
          .collection('Users')
          .doc(post.userId)
          .collection('newsFeed')
          .doc(post.id)
          .set(post.toJson());
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  // Get posts for a specific user
  Stream<List<PostModel>> getUserPosts(String userId) {
    return _db
        .collection('Users')
        .doc(userId)
        .collection('newsFeed')
        .where('isDraft', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromSnapshot(doc))
        .toList());
  }

  // Get all public posts (for Global audience)
  // Alternative: Use a simpler query that might not need an index

  // SIMPLEST WORKING VERSION - No filters, no ordering in Firestore
  Stream<List<PostModel>> getGlobalPosts() {
    return _db
        .collectionGroup('newsFeed')
        .snapshots()
        .map((snapshot) {
      final posts = snapshot.docs
          .map((doc) {
        try {
          return PostModel.fromSnapshot(doc);
        } catch (e) {
          print('Error parsing post: $e');
          return null;
        }
      })
          .where((post) => post != null)
          .cast<PostModel>()
          .toList();

      // Manual filtering and sorting
      final filteredPosts = posts
          .where((post) =>
      post.audience == 'Global' &&
          !post.isDraft)
          .toList();

      // Manual sorting
      filteredPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      print('Processed ${filteredPosts.length} global posts from ${posts.length} total posts');
      return filteredPosts;
    })
        .handleError((error) {
      print('Collection group error: $error');
      return <PostModel>[];
    });
  }

  // SIMPLE Future version
  Future<List<PostModel>> getGlobalPostsFuture() async {
    try {
      final snapshot = await _db.collectionGroup('newsFeed').get();

      final posts = snapshot.docs
          .map((doc) {
        try {
          return PostModel.fromSnapshot(doc);
        } catch (e) {
          print('Error parsing post: $e');
          return null;
        }
      })
          .where((post) => post != null)
          .cast<PostModel>()
          .toList();

      // Manual filtering and sorting
      final filteredPosts = posts
          .where((post) =>
      post.audience == 'Global' &&
          !post.isDraft)
          .toList();

      filteredPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      print('Future: Processed ${filteredPosts.length} global posts from ${posts.length} total posts');
      return filteredPosts;
    } catch (e) {
      print('Future query failed: $e');
      return [];
    }
  }

  // Even simpler - get ALL posts without any filtering
  Stream<List<PostModel>> getAllPosts() {
    return _db
        .collectionGroup('newsFeed')
        .snapshots()
        .map((snapshot) {
      final posts = snapshot.docs
          .map((doc) {
        try {
          return PostModel.fromSnapshot(doc);
        } catch (e) {
          print('Error parsing post: $e');
          return null;
        }
      })
          .where((post) => post != null)
          .cast<PostModel>()
          .toList();

      // Just sort by timestamp
      posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      print('Loaded ${posts.length} total posts');
      return posts;
    });
  }
  // Debug method to see what posts exist
  Future<void> debugAllPosts() async {
    try {
      print('=== DEBUG: Checking all newsFeed posts ===');

      final snapshot = await _db.collectionGroup('newsFeed').get();

      print('Total posts found: ${snapshot.docs.length}');

      for (final doc in snapshot.docs) {
        final data = doc.data();
        print('--- Post ID: ${doc.id} ---');
        print('User: ${data['userName']}');
        print('Audience: ${data['audience']}');
        print('Draft: ${data['isDraft']}');
        print('Message: ${data['message']}');
        print('Path: ${doc.reference.path}');
        print('');
      }

      print('=== END DEBUG ===');
    } catch (e) {
      print('Debug error: $e');
    }
  }

  // Method to get posts with pagination
  Stream<List<PostModel>> getGlobalPostsPaginated({int limit = 20, DocumentSnapshot? startAfter}) {
    var query = _db
        .collectionGroup('newsFeed')
        .where('audience', isEqualTo: 'Global')
        .where('isDraft', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    return query
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromSnapshot(doc))
        .toList());
  }

  // Get posts by multiple audience types
  Stream<List<PostModel>> getPostsByAudiences(List<String> audiences) {
    // If you want to get posts from multiple audience types
    if (audiences.isEmpty) {
      return Stream.value([]);
    }

    if (audiences.length == 1) {
      return _db
          .collectionGroup('newsFeed')
          .where('audience', isEqualTo: audiences.first)
          .where('isDraft', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
          .map((doc) => PostModel.fromSnapshot(doc))
          .toList());
    }

    // For multiple audiences, you might need separate queries
    // This is a simplified version - you might need to adjust based on your needs
    return _db
        .collectionGroup('newsFeed')
        .where('isDraft', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromSnapshot(doc))
        .where((post) => audiences.contains(post.audience))
        .toList());
  }

  // Get posts by country
  Stream<List<PostModel>> getPostsByCountry(String country) {
    return _db
        .collectionGroup('newsFeed')
        .where('country', isEqualTo: country)
        .where('isDraft', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromSnapshot(doc))
        .toList());
  }

  // Update a post
  Future<void> updatePost(PostModel post) async {
    try {
      await _db
          .collection('Users')
          .doc(post.userId)
          .collection('newsFeed')
          .doc(post.id)
          .update(post.toJson());
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  // Delete a post
  Future<void> deletePost(String userId, String postId) async {
    try {
      await _db
          .collection('Users')
          .doc(userId)
          .collection('newsFeed')
          .doc(postId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }

  // Add a comment to a post
  Future<void> addComment(CommentModel comment) async {
    try {
      await _db
          .collection('Users')
          .doc(comment.userId)
          .collection('comments')
          .doc(comment.id)
          .set(comment.toJson());

      // Update comment count in the post
      await _db
          .collectionGroup('newsFeed')
          .where('id', isEqualTo: comment.postId)
          .get()
          .then((querySnapshot) {
        for (var doc in querySnapshot.docs) {
          doc.reference.update({
            'commentsCount': FieldValue.increment(1),
          });
        }
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

// Update your PostRepository's getPostComments method temporarily:
  Stream<List<CommentModel>> getPostComments(String postId) {
    return _db
        .collectionGroup('comments')
        .where('postId', isEqualTo: postId)
    // Remove orderBy temporarily until index is built
    .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      // Manual sorting as temporary workaround
      final comments = snapshot.docs
          .map((doc) => CommentModel.fromSnapshot(doc))
          .toList();

      // Sort by timestamp descending manually
      comments.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return comments;
    });
  }

  // Update a comment
  Future<void> updateComment(CommentModel comment) async {
    try {
      await _db
          .collection('Users')
          .doc(comment.userId)
          .collection('comments')
          .doc(comment.id)
          .update(comment.toJson());
    } catch (e) {
      throw Exception('Failed to update comment: $e');
    }
  }

  // Delete a comment
  Future<void> deleteComment(String userId, String commentId) async {
    try {
      await _db
          .collection('Users')
          .doc(userId)
          .collection('comments')
          .doc(commentId)
          .delete();

      // Decrement comment count in the post
      // You might want to get the postId first from the comment
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }
}