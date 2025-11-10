import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../features/personalization/controllers/userController.dart';
import '../../../../../features/personalization/models/chatModel.dart';

class MessageTile extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const MessageTile({
    Key? key,
    required this.message,
    required this.isMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profilePic = UserController.instance.user.value.profilePic;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[300],
            ),
            SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Display attachments if message has them
                if (message.attachments.isNotEmpty) _buildAttachments(),

                // Display text if not empty
                if (message.content.isNotEmpty) ...[
                  SizedBox(height: message.attachments.isNotEmpty ? 8 : 0),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[500] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomLeft: isMe ? Radius.circular(12) : Radius.circular(4),
                        bottomRight: isMe ? Radius.circular(4) : Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      message.content,
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ] else if (message.attachments.isEmpty) ...[
                  // If no attachments and no text, show empty message indicator
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[500] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomLeft: isMe ? Radius.circular(12) : Radius.circular(4),
                        bottomRight: isMe ? Radius.circular(4) : Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      '📎 Attachment',
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black87,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],

                // Timestamp
                SizedBox(height: 4),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    _formatTime(message.timestamp.toDate()),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[100],
              backgroundImage: profilePic!.isNotEmpty
                  ? NetworkImage(profilePic!)
                  : null,
              child: profilePic!.isNotEmpty
                  ? null
                  : Icon(Icons.person, size: 16, color: Colors.blue),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachments() {
    return Column(
      children: message.attachments.asMap().entries.map((entry) {
        final index = entry.key;
        final attachmentUrl = entry.value;
        final fileType = _getFileTypeFromUrl(attachmentUrl);
        final fileName = _getFileNameFromUrl(attachmentUrl);

        return Container(
          margin: EdgeInsets.only(bottom: 4),
          constraints: BoxConstraints(
            maxWidth: 250,
          ),
          child: _buildAttachmentWidget(attachmentUrl, fileType, fileName),
        );
      }).toList(),
    );
  }

  Widget _buildAttachmentWidget(String attachmentUrl, String fileType, String fileName) {
    return GestureDetector(
      onTap: () => _openAttachment(attachmentUrl),
      child: Container(
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMe ? Colors.blue[100]! : Colors.grey[300]!,
          ),
        ),
        child: _buildAttachmentContent(attachmentUrl, fileType, fileName),
      ),
    );
  }

  Widget _buildAttachmentContent(String attachmentUrl, String fileType, String fileName) {
    switch (fileType) {
      case 'image':
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: attachmentUrl,
            width: 250,
            height: 200,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (context, url, error) => _buildErrorWidget('Image', fileName),
          ),
        );

      case 'pdf':
        return _buildDocumentWidget(attachmentUrl, fileName, Icons.picture_as_pdf, Colors.red);

      case 'document':
        return _buildDocumentWidget(attachmentUrl, fileName, Icons.description, Colors.blue);

      case 'video':
        return _buildMediaWidget(attachmentUrl, fileName, Icons.videocam, 'Video File');

      case 'audio':
        return _buildMediaWidget(attachmentUrl, fileName, Icons.audiotrack, 'Audio File');

      default:
        return _buildDocumentWidget(attachmentUrl, fileName, Icons.insert_drive_file, Colors.grey);
    }
  }

  Widget _buildDocumentWidget(String url, String fileName, IconData icon, Color color) {
    return Container(
      width: 250,
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getDocumentType(fileName),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  'Tap to open',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.download, color: Colors.blue, size: 20),
        ],
      ),
    );
  }

  Widget _buildMediaWidget(String url, String fileName, IconData icon, String typeLabel) {
    return Container(
      width: 250,
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 24, color: Colors.blue),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typeLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  'Tap to view',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.play_arrow, color: Colors.blue, size: 20),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String type, String fileName) {
    return Container(
      height: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
          SizedBox(height: 8),
          Text(
            'Failed to load $type',
            style: TextStyle(color: Colors.grey[600]),
          ),
          if (fileName.isNotEmpty) ...[
            SizedBox(height: 4),
            Text(
              fileName,
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  String _getFileTypeFromUrl(String url) {
    final lowerUrl = url.toLowerCase();

    if (lowerUrl.contains('.pdf')) return 'pdf';
    if (lowerUrl.contains('.jpg') || lowerUrl.contains('.jpeg') || lowerUrl.contains('.png') ||
        lowerUrl.contains('.gif') || lowerUrl.contains('.webp') || lowerUrl.contains('.bmp')) {
      return 'image';
    }
    if (lowerUrl.contains('.mp4') || lowerUrl.contains('.mov') || lowerUrl.contains('.avi') ||
        lowerUrl.contains('.wmv') || lowerUrl.contains('.flv') || lowerUrl.contains('.mkv')) {
      return 'video';
    }
    if (lowerUrl.contains('.mp3') || lowerUrl.contains('.wav') || lowerUrl.contains('.aac') ||
        lowerUrl.contains('.ogg') || lowerUrl.contains('.m4a')) {
      return 'audio';
    }
    if (lowerUrl.contains('.doc') || lowerUrl.contains('.docx') || lowerUrl.contains('.txt') ||
        lowerUrl.contains('.ppt') || lowerUrl.contains('.pptx') || lowerUrl.contains('.xls') ||
        lowerUrl.contains('.xlsx') || lowerUrl.contains('.zip') || lowerUrl.contains('.rar') ||
        lowerUrl.contains('.csv')) {
      return 'document';
    }

    return 'file';
  }

  String _getFileNameFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        return pathSegments.last;
      }
    } catch (e) {
      // If URL parsing fails, try to extract from the string
      final parts = url.split('/');
      if (parts.isNotEmpty) {
        return parts.last;
      }
    }
    return 'Document';
  }

  String _getDocumentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return 'PDF Document';
      case 'doc':
      case 'docx':
        return 'Word Document';
      case 'xls':
      case 'xlsx':
        return 'Excel Spreadsheet';
      case 'ppt':
      case 'pptx':
        return 'PowerPoint';
      case 'txt':
        return 'Text File';
      case 'zip':
      case 'rar':
        return 'Compressed File';
      case 'csv':
        return 'CSV File';
      default:
        return 'Document';
    }
  }

  Future<void> _openAttachment(String url) async {
    try {
      if (await canLaunch(url)) {
        await launch(url);
      } else {
        _showErrorSnackbar('Cannot open this file type',);
      }
    } catch (e) {
      _showErrorSnackbar('Error opening file: $e');
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        content: Text(message,style: const TextStyle(color: Colors.white),),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}