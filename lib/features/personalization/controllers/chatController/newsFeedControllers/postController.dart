// features/personalization/controllers/post_controller.dart
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../../data/repositories/chatRepository/postRepository.dart';
import '../../../models/newsFeedModels/commentModel.dart';
import '../../../models/newsFeedModels/postModel.dart';

class PostController extends GetxController {
  static PostController get instance => Get.find();

  final _postRepository = Get.put(PostRepository());
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<PostModel> allPosts = <PostModel>[].obs;
  final RxList<PostModel> userPosts = <PostModel>[].obs;
  final RxList<CommentModel> postComments = <CommentModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString selectedAudience = 'Global'.obs;
  final RxString selectedArea = ''.obs;
  final RxString userRole = ''.obs;
  final RxString selectedCountry = ''.obs;

  @override
  void onInit() {
    loadGlobalPosts();
    super.onInit();
  }

  // Update selected country and save to user's address document
  Future<void> updateSelectedCountry(String country, String userId) async {
    selectedCountry.value = country;

    try {
      // Update the user's address document
      await _firestore
          .collection('Users')
          .doc(userId)
          .collection('addresses')
          .doc('initial')
          .update({
        'country': country,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // If document doesn't exist, create it
      await _firestore
          .collection('Users')
          .doc(userId)
          .collection('addresses')
          .doc('initial')
          .set({
        'country': country,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Load user's country from address document
  Future<void> loadUserCountry(String userId) async {
    try {
      final doc = await _firestore
          .collection('Users')
          .doc(userId)
          .collection('addresses')
          .doc('initial')
          .get();

      if (doc.exists && doc.data() != null) {
        final country = doc.data()!['country'] as String?;
        if (country != null && country.isNotEmpty) {
          selectedCountry.value = country;
        }
      }
    } catch (e) {
      print('Error loading user country: $e');
    }
  }

  // ... rest of your existing methods remain the same
  void loadGlobalPosts() {
    isLoading.value = true;
    print('Starting to load global posts...');

    _postRepository.getGlobalPosts().listen(
          (posts) {
        allPosts.assignAll(posts);
        isLoading.value = false;
        print('✅ SUCCESS: Loaded ${posts.length} global posts');
      },
      onError: (error) {
        print('❌ Stream error: $error');
        // Try the absolute simplest approach
        _loadAllPosts();
      },
    );
  }

  void _loadWithFuture() {
    _postRepository.getGlobalPostsFuture().then((posts) {
      allPosts.assignAll(posts);
      isLoading.value = false;
      print('✅ Future loaded ${posts.length} posts');
    }).catchError((error) {
      print('❌ Future error: $error');
      _loadAllPosts();
    });
  }

  void _loadAllPosts() {
    print('Trying absolute simplest approach...');
    _postRepository.getAllPosts().listen(
          (posts) {
        allPosts.assignAll(posts);
        isLoading.value = false;
        print('✅ Simplest approach: Loaded ${posts.length} total posts');

        // Show what we actually got
        for (var post in posts) {
          print('Post: ${post.userName} - Audience: ${post.audience} - Draft: ${post.isDraft}');
        }
      },
      onError: (error) {
        print('❌ Even simplest approach failed: $error');
        isLoading.value = false;
        allPosts.clear();
        Get.snackbar(
          'Connection Issue',
          'Please check your internet connection',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  Future<void> refreshGlobalPosts() async {
    isLoading.value = true;
    allPosts.clear();
    loadGlobalPosts();
  }


  void loadPostsByCountry(String country) {
    isLoading.value = true;
    _postRepository.getPostsByCountry(country).listen((posts) {
      allPosts.assignAll(posts);
      isLoading.value = false;
    });
  }

  void loadUserPosts(String userId) {
    _postRepository.getUserPosts(userId).listen((posts) {
      userPosts.assignAll(posts);
    });
  }

  Future<void> createPost({
    required String message,
    required String userId,
    required String userName,
    required String userRole,
    String? userProfilePic,
    List<String> attachments = const [],
    GeoPoint? location,
    String? country,
    bool isDraft = false,
  }) async {
    try {
      // Use selected country if no country provided
      final postCountry = country ?? selectedCountry.value;

      final post = PostModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        userName: userName,
        userRole: userRole,
        userProfilePic: userProfilePic,
        audience: selectedAudience.value,
        selectedArea: selectedArea.value,
        message: message,
        attachments: attachments,
        location: location,
        country: postCountry,
        timestamp: Timestamp.now(),
        isDraft: isDraft,
      );

      await _postRepository.createPost(post);
    } catch (e) {
      rethrow;
    }
  }

  // Add a comment to a post
  Future<void> addComment({
    required String postId,
    required String message,
    required String userId,
    required String userName,
    required String userRole,
    String? userProfilePic,
  }) async {
    try {
      final comment = CommentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        postId: postId,
        userId: userId,
        userName: userName,
        userRole:userRole,
        userProfilePic: userProfilePic,
        message: message,
        timestamp: Timestamp.now(),
      );

      await _postRepository.addComment(comment);
    } catch (e) {
      rethrow;
    }
  }

  // Load comments for a post
// In your PostController, add this method:
  void loadPostComments(String postId) {
    try {
      _postRepository.getPostComments(postId).listen(
            (comments) {
          postComments.assignAll(comments);
        },
        onError: (error) {
          print('Error loading comments: $error');
          // You can add error state handling here if needed
        },
      );
    } catch (e) {
      print('Exception in loadPostComments: $e');
    }
  }

  // Update post methods
  Future<void> updatePost(PostModel post) async {
    try {
      await _postRepository.updatePost(post);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePost(String userId, String postId) async {
    try {
      await _postRepository.deletePost(userId, postId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateComment(CommentModel comment) async {
    try {
      await _postRepository.updateComment(comment);
    } catch (e) {
      rethrow;
    }
  }
  // Add this method to your PostController class
  Stream<List<CommentModel>> getPostCommentsStream(String postId) {
    return _postRepository.getPostComments(postId);
  }

  Future<void> deleteComment(String userId, String commentId) async {
    try {
      await _postRepository.deleteComment(userId, commentId);
    } catch (e) {
      rethrow;
    }
  }
}