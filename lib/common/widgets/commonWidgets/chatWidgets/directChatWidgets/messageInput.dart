import 'dart:io';
import 'package:b_t_b/common/widgets/commonWidgets/chatWidgets/directChatWidgets/bottomAppBarWidget.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class MessageInput extends StatefulWidget {
  final void Function(String text, List<File>? attachments) onSend;
  final bool loading;
  final VoidCallback onTap2;
  final VoidCallback onTap3;
  final File? selectedImage;
  final void Function(File image)? onImageCaptured;
  final void Function(File video)? onVideoSelected;
  final void Function(File audio)? onAudioSelected;
  final void Function(File file)? onFileSelected;
  final String? editingText;
  final VoidCallback? onCancelEdit;

  const MessageInput({
    Key? key,
    required this.onSend,
    this.loading = false,
    required this.onTap2,
    required this.onTap3,
    this.selectedImage,
    this.onImageCaptured,
    this.onVideoSelected,
    this.onAudioSelected,
    this.onFileSelected,
    this.editingText,
    this.onCancelEdit,
  }) : super(key: key);

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _ctrl = TextEditingController();
  List<File> files = [];

  @override
  void initState() {
    super.initState();
    // Set initial text if editing
    if (widget.editingText != null) {
      _ctrl.text = widget.editingText!;
    }
  }

  @override
  void didUpdateWidget(MessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update text when editing changes
    if (widget.editingText != oldWidget.editingText) {
      _ctrl.text = widget.editingText ?? '';
    }
    if (widget.selectedImage != null &&
        oldWidget.selectedImage != widget.selectedImage) {
      _addImage(widget.selectedImage!);
    }
  }

  void _sendMessage() {
    final txt = _ctrl.text.trim();
    if (txt.isEmpty && files.isEmpty) return;
    widget.onSend(txt, files.isEmpty ? null : files);
    _ctrl.clear();
    setState(() { files = []; });
  }

  void _addImage(File image) {
    setState(() {
      files.add(image);
    });
  }

  void _removeImage() {
    setState(() {
      files.clear();
    });
  }

  void _removeImageAtIndex(int index) {
    setState(() {
      files.removeAt(index);
    });
  }

  void _showAttachmentMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        margin: EdgeInsets.all(kSizes.mediumPadding),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMenuItem(
                icon: Icons.image,
                title: 'Photo & Video',
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              _buildMenuItem(
                icon: Icons.camera_alt,
                title: 'Camera',
                onTap: () {
                  Navigator.pop(context);
                  widget.onTap2();
                },
              ),
              _buildMenuItem(
                icon: Icons.description,
                title: 'Document',
                onTap: () {
                  Navigator.pop(context);
                  _pickDocument();
                },
              ),
              _buildMenuItem(
                icon: Icons.audiotrack,
                title: 'Audio',
                onTap: () {
                  Navigator.pop(context);
                  _pickAudio();
                },
              ),
              _buildMenuItem(
                icon: Icons.videocam,
                title: 'Video Only',
                onTap: () {
                  Navigator.pop(context);
                  _pickVideo();
                },
              ),
              SizedBox(height: kSizes.mediumPadding),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf', 'doc', 'docx', 'txt',
          'ppt', 'pptx', 'xls', 'xlsx',
          'zip', 'rar', 'csv'
        ],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);

        if (widget.onFileSelected != null) {
          widget.onFileSelected!(file);
        } else {
          _addImage(file);
        }

        Get.snackbar(
          'Document Selected',
          '${result.files.single.name} added to attachments',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick document: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      final videoFile = File(pickedFile.path);
      if (widget.onVideoSelected != null) {
        widget.onVideoSelected!(videoFile);
      } else {
        _addImage(videoFile);
      }
    }
  }

  Future<void> _pickAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final audioFile = File(result.files.single.path!);

        if (widget.onAudioSelected != null) {
          widget.onAudioSelected!(audioFile);
        } else {
          _addImage(audioFile);
        }

        Get.snackbar(
          'Audio Selected',
          '${result.files.single.name} added to attachments',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick audio: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      if (widget.onImageCaptured != null) {
        widget.onImageCaptured!(imageFile);
      } else {
        _addImage(imageFile);
      }
    }
  }

  // Helper method to detect file type
  String _getFileType(File file) {
    final extension = file.path.split('.').last.toLowerCase();

    // Image types
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension)) {
      return 'image';
    }
    // Video types
    if (['mp4', 'mov', 'avi', 'wmv', 'flv', 'mkv'].contains(extension)) {
      return 'video';
    }
    // Audio types
    if (['mp3', 'wav', 'aac', 'ogg', 'm4a'].contains(extension)) {
      return 'audio';
    }
    // Document types
    if (['pdf', 'doc', 'docx', 'txt', 'ppt', 'pptx', 'xls', 'xlsx', 'zip', 'rar', 'csv'].contains(extension)) {
      return 'document';
    }

    return 'file';
  }

  // Helper method to get file icon
  IconData _getFileIcon(String fileType) {
    switch (fileType) {
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      case 'document':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Helper method to get file extension for display
  String _getFileExtension(String fileName) {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : 'FILE';
  }

  Widget _buildFilePreview(File file, int index) {
    final fileType = _getFileType(file);
    final fileName = file.path.split('/').last;

    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          margin: EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: _buildFileContent(file, fileType, fileName),
        ),
        Positioned(
          top: 4,
          right: 12,
          child: GestureDetector(
            onTap: () => _removeImageAtIndex(index),
            child: Container(
              padding: EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileContent(File file, String fileType, String fileName) {
    switch (fileType) {
      case 'image':
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            file,
            fit: BoxFit.cover,
            width: 80,
            height: 80,
          ),
        );
      case 'video':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam, size: 32, color: Colors.grey[600]),
            SizedBox(height: 4),
            Text(
              'Video',
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        );
      case 'audio':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.audiotrack, size: 32, color: Colors.grey[600]),
            SizedBox(height: 4),
            Text(
              'Audio',
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        );
      case 'document':
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description, size: 32, color: Colors.grey[600]),
            SizedBox(height: 4),
            Text(
              _getFileExtension(fileName),
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editingText != null;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Show editing indicator
          if (isEditing)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue[50],
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Editing message',
                      style: TextStyle(color: Colors.blue[700], fontSize: 12),
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onCancelEdit,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, size: 14, color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),

          // Display selected files
          if (files.isNotEmpty)
            Container(
              height: 80,
              margin: EdgeInsets.only(bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: files.length,
                itemBuilder: (context, index) {
                  return _buildFilePreview(files[index], index);
                },
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Attachment button with menu
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    // Add button with attachment menu
                    BottomAppBarIcon(
                        onTap: () => _showAttachmentMenu(context),
                        imageString: 'assets/icons/addChat.png'
                    ),
                    BottomAppBarIcon(
                        onTap: widget.onTap2,
                        imageString: 'assets/icons/cameraChat.png'
                    ),
                    BottomAppBarIcon(
                        onTap: widget.onTap3,
                        imageString: 'assets/icons/galleryChat.png'
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),

              // Text field container
              Expanded(
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: 40,
                    maxHeight: 100,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          maxLines: null,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (text) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: isEditing ? 'Edit your message...' : 'Write a message...',
                            hintStyle: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8),

              // Send button
              widget.loading
                  ? Container(
                width: 40,
                height: 40,
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              )
                  : Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: _sendMessage,
                  borderRadius: BorderRadius.circular(20),
                  splashColor: Colors.white24,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    child: Image.asset(
                      'assets/icons/sendChat.png',
                      width: 32,
                      height: 32,
                      color: kColorConstants.klPrimaryColor,
                    ),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kColorConstants.klPrimaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: kColorConstants.klPrimaryColor,
                ),
              ),
              SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}