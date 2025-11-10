// features/personalization/screens/global_text/global_text_screen.dart
import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/mapPicker.dart' as MapPickerChat;
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';

import '../../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../../../utils/constants/colorConstants.dart';
import '../../../../../utils/constants/size.dart';
import '../../../controllers/chatController/newsFeedControllers/postController.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/mapPicker.dart';

class GlobulTextScreen extends StatefulWidget {
  const GlobulTextScreen({super.key});

  @override
  _GlobulTextScreenState createState() => _GlobulTextScreenState();
}

class _GlobulTextScreenState extends State<GlobulTextScreen> {
  final _postController = Get.put(PostController());
  final _userController = Get.put(UserController());
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _messageController = TextEditingController();
  final List<String> _attachments = [];

  final List<String> _audienceOptions = ['Nearby', 'Followers', 'Global'];
  final List<String> _areaOptions = ['Parts', 'Downtown', 'Uptown', 'Suburbs'];

  // Simple map controller for preview
  late MapController _previewMapController;

  @override
  void initState() {
    super.initState();
    _previewMapController = MapController(
      initPosition: GeoPoint(latitude: 20.0, longitude: 0),
      areaLimit: BoundingBox.world(),
    );
    _loadUserCountry();
  }

  Future<void> _loadUserCountry() async {
    final user = _userController.user.value;
    if (user.uid.isNotEmpty) {
      await _postController.loadUserCountry(user.uid);
    }
  }

// Also update the _sendPost and _saveAsDraft methods to use the selected country:
  Future<void> _sendPost() async {
    if (_messageController.text.isEmpty) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Please enter a message');
      return;
    }

    try {
      final user = _userController.user.value;
      await _postController.createPost(
        message: _messageController.text,
        userId: user.uid,
        userRole: user.role,
        userName: '${user.firstName} ${user.lastName}',
        userProfilePic: user.profilePic,
        attachments: _attachments,
        country: _postController.selectedCountry.value, // This will now use the updated country
      );

      kLoaders.successSnackBar(title: 'Success', message: 'Post created successfully');
      Get.back();
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to create post: $e');
    }
  }

  Future<void> _saveAsDraft() async {
    if (_messageController.text.isEmpty) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Please enter a message');
      return;
    }

    try {
      final user = _userController.user.value;
      await _postController.createPost(
        message: _messageController.text,
        userId: user.uid,
        userName: '${user.firstName} ${user.lastName}',
        userRole: user.role,
        userProfilePic: user.profilePic,
        attachments: _attachments,
        country: _postController.selectedCountry.value, // This will now use the updated country
        isDraft: true,
      );

      kLoaders.successSnackBar(title: 'Draft Saved', message: 'Post saved as draft');
      Get.back();
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to save draft: $e');
    }
  }
  @override
  void dispose() {
    _previewMapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: FootballerAppBar(title: 'Globul Text'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kSizes.largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Audience Section
            _buildAudienceSection(),
            const SizedBox(height: kSizes.largePadding),

            // Area Section (only show if audience is Nearby)
            Obx(() => _postController.selectedAudience.value == 'Nearby'
                ? _buildAreaSection()
                : const SizedBox.shrink()),

            const SizedBox(height: kSizes.largePadding),

            // Location Preview Section (show for all audiences)
            _buildLocationPreviewSection(),
            const SizedBox(height: kSizes.largePadding),

            // Write Message Section
            _buildMessageSection(),
            const SizedBox(height: kSizes.largePadding),

            // Attach Files Section
            // _buildAttachFilesSection(), ///todo: uncomment if needed
            const SizedBox(height: kSizes.largePadding * 2),

            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildAudienceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Audience',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: kSizes.mediumPadding),
        Wrap(
          spacing: kSizes.mediumPadding,
          children: _audienceOptions.map((audience) {
            return Obx(() => FilterChip(
              label: Text(audience),
              selected: _postController.selectedAudience.value == audience,
              onSelected: (selected) {
                _postController.selectedAudience.value = audience;
              },
              backgroundColor: Colors.grey[200],
              selectedColor: kColorConstants.klPrimaryColor,
              labelStyle: TextStyle(
                color: _postController.selectedAudience.value == audience
                    ? Colors.white
                    : Colors.black87,
              ),
            ));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select area',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: kSizes.mediumPadding),
        Wrap(
          spacing: kSizes.mediumPadding,
          children: _areaOptions.map((area) {
            return Obx(() => FilterChip(
              label: Text(area),
              selected: _postController.selectedArea.value == area,
              onSelected: (selected) {
                _postController.selectedArea.value = area;
              },
              backgroundColor: Colors.grey[200],
              selectedColor: kColorConstants.klPrimaryColor,
              labelStyle: TextStyle(
                color: _postController.selectedArea.value == area
                    ? Colors.white
                    : Colors.black87,
              ),
            ));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLocationPreviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: kSizes.mediumPadding),
        GestureDetector(
          onTap: _openMapPicker,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(
                color: kColorConstants.klPrimaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Map Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                  child: Container(
                    color: Colors.grey[100],
                    child: Obx(() {
                      // If a country is selected, try to show a more specific area
                      if (_postController.selectedCountry.value.isNotEmpty) {
                        // This is a simplified preview - in a real app you might want to
                        // show an actual map snapshot or use a static map service
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 40,
                                color: Colors.grey[700],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _postController.selectedCountry.value,
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        );
                      } else {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.public,
                                size: 40,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to select location',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    }),
                  ),
                ),

                // Tap overlay
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                    color: Colors.black.withOpacity(0.1),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_location_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Change Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: kSizes.smallPadding),
        Obx(() => Text(
          _postController.selectedCountry.value.isEmpty
              ? 'No location selected'
              : 'Selected: ${_postController.selectedCountry.value}',
          style: TextStyle(
            color: _postController.selectedCountry.value.isEmpty
                ? Colors.grey[500]
                : kColorConstants.klPrimaryColor,
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
        )),
      ],
    );
  }

  Widget _buildMessageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Write Message',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: kSizes.mediumPadding),
        TextField(
          controller: _messageController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Type here',
            hintStyle: Theme.of(context).textTheme.displaySmall!.copyWith(fontStyle: FontStyle.italic),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              borderSide: BorderSide(color: kColorConstants.klPrimaryColor),
            ),
          ),
        ),
      ],
    );
  }
///TODO: use it if required
  /*Widget _buildAttachFilesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attach Files',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: kSizes.mediumPadding),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _attachFile,
              icon: const Icon(Icons.attach_file),
              label: const Text('Attach Files'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black87,
              ),
            ),
            const SizedBox(width: kSizes.mediumPadding),
            if (_attachments.isNotEmpty)
              Text(
                '${_attachments.length} files attached',
                style: TextStyle(color: Colors.grey[600]),
              ),
          ],
        ),
      ],
    );
  }*/

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _saveAsDraft,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: kSizes.mediumPadding),
              side: BorderSide(color: kColorConstants.klPrimaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              ),
            ),
            child: Text(
              'Save as draft',
              style: TextStyle(color: kColorConstants.klPrimaryColor),
            ),
          ),
        ),
        const SizedBox(width: kSizes.mediumPadding),
        Expanded(
          child: ElevatedButton(
            onPressed: _sendPost,
            style: ElevatedButton.styleFrom(
              backgroundColor: kColorConstants.klPrimaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: kSizes.mediumPadding),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              ),
            ),
            child: const Text('Send'),
          ),
        ),
      ],
    );
  }

  void _openMapPicker() {
    Get.to(
          () => MapPickerPageChat(),
      transition: Transition.rightToLeft,
    )?.then((_) {
      // Refresh the UI when returning from map picker
      setState(() {});
    });
  }

  /*Future<void> _attachFile() async {
    final XFile? file = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        _attachments.add(file.path);
      });
    }*/
  }