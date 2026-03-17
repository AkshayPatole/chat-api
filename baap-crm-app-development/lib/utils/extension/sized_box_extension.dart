import 'package:flutter/material.dart';

extension Sized on num {
  SizedBox get height => SizedBox(
        height: toDouble(),
      );
  SizedBox get width => SizedBox(
        width: toDouble(),
      );
}


extension NotificationSettingsExtension on Map<String, dynamic> {
  // Channel status getters
  bool get isCallEnabled => this['call'] ?? false;
  bool get isWhatsappEnabled => this['whatsapp'] ?? false;
  bool get isEmailEnabled => this['email'] ?? false;
  bool get isSmsEnabled => this['sms'] ?? false;  // Fixed typo: isSms -> isSmsEnabled
  bool get isRoboCallEnabled => this['robo-call'] ?? false;
  bool get isPushEnabled => this['push'] ?? false;

  // Channel ID getters
  String? get callChannelId => this['call_channel_id'];
  String? get whatsappChannelId => this['whatsapp_channel_id'];
  String? get emailChannelId => this['email_channel_id'];
  String? get smsChannelId => this['sms_channel_id'];
  String? get roboCallChannelId => this['robo-call_channel_id'];
  String? get pushChannelId => this['push_channel_id'];

  // Utility methods
  List<String> get enabledChannels {
    final List<String> enabled = [];
    if (isCallEnabled) enabled.add('call');
    if (isWhatsappEnabled) enabled.add('whatsapp');
    if (isEmailEnabled) enabled.add('email');
    if (isSmsEnabled) enabled.add('sms');
    if (isRoboCallEnabled) enabled.add('robo-call');
    if (isPushEnabled) enabled.add('push');
    return enabled;
  }

  List<String> get disabledChannels {
    final List<String> disabled = [];
    if (!isCallEnabled) disabled.add('call');
    if (!isWhatsappEnabled) disabled.add('whatsapp');
    if (!isEmailEnabled) disabled.add('email');
    if (!isSmsEnabled) disabled.add('sms');
    if (!isRoboCallEnabled) disabled.add('robo-call');
    if (!isPushEnabled) disabled.add('push');
    return disabled;
  }

  bool get hasAnyEnabledChannel => 
    isCallEnabled || isWhatsappEnabled || isEmailEnabled || 
    isSmsEnabled || isRoboCallEnabled || isPushEnabled;

  bool get hasAllChannelsDisabled => !hasAnyEnabledChannel;

  // Get status of a specific channel by name
  bool getChannelStatus(String channelName) {
    switch (channelName.toLowerCase()) {
      case 'call':
        return isCallEnabled;
      case 'whatsapp':
        return isWhatsappEnabled;
      case 'email':
        return isEmailEnabled;
      case 'sms':
        return isSmsEnabled;
      case 'robo-call':
      case 'robo_call':
        return isRoboCallEnabled;
      case 'push':
        return isPushEnabled;
      default:
        return this[channelName] ?? false;
    }
  }

  // Get channel ID by channel name
  String? getChannelId(String channelName) {
    switch (channelName.toLowerCase()) {
      case 'call':
        return callChannelId;
      case 'whatsapp':
        return whatsappChannelId;
      case 'email':
        return emailChannelId;
      case 'sms':
        return smsChannelId;
      case 'robo-call':
      case 'robo_call':
        return roboCallChannelId;
      case 'push':
        return pushChannelId;
      default:
        return this['${channelName}_channel_id'];
    }
  }

}



extension StringCasingExtension on String {
  String capitalizeFirst() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  String capitalizeEachWord() {
    return split(" ")
        .map((word) => word.capitalizeFirst())
        .join(" ");
  }

  // Get file extension
  String getFileExtension() {
    if (contains('.')) {
      return split('.').last;
    }
    return '';
  }

  // Get file icon based on extension
  IconData getFileIcon() {
    String extension = getFileExtension().toLowerCase();
    
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'txt':
        return Icons.text_snippet;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'flac':
        return Icons.audio_file;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Check if file is an image
  bool isImageFile() {
    String extension = getFileExtension().toLowerCase();
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    return imageExtensions.contains(extension);
  }

  // Get file type category
  String getFileCategory() {
    String extension = getFileExtension().toLowerCase();
    
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return 'Image';
      case 'pdf':
        return 'PDF';
      case 'doc':
      case 'docx':
        return 'Document';
      case 'xls':
      case 'xlsx':
        return 'Spreadsheet';
      case 'ppt':
      case 'pptx':
        return 'Presentation';
      case 'txt':
        return 'Text';
      case 'zip':
      case 'rar':
      case '7z':
        return 'Archive';
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return 'Video';
      case 'mp3':
      case 'wav':
      case 'flac':
        return 'Audio';
      default:
        return 'File';
    }
  }

  // Get color for file type
  Color getFileColor() {
    String extension = getFileExtension().toLowerCase();
    
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.blue;
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.indigo;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'ppt':
      case 'pptx':
        return Colors.orange;
      case 'txt':
        return Colors.grey;
      case 'zip':
      case 'rar':
      case '7z':
        return Colors.purple;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return Colors.teal;
      case 'mp3':
      case 'wav':
      case 'flac':
        return Colors.pink;
      default:
        return Colors.blueGrey;
    }
  }
}

extension FileContentTypeExtension on String {
  String getContentType() {
    final extension = split('.').last.toLowerCase();
    final typeMap = {
      // Images
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'bmp': 'image/bmp',
      'webp': 'image/webp',
      'svg': 'image/svg+xml',

      // Documents
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls': 'application/vnd.ms-excel',
      'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'ppt': 'application/vnd.ms-powerpoint',
      'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'txt': 'text/plain',
      'rtf': 'application/rtf',

      // Videos
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'avi': 'video/x-msvideo',
      'wmv': 'video/x-ms-wmv',
      'flv': 'video/x-flv',
      'webm': 'video/webm',

      // Audio
      'mp3': 'audio/mpeg',
      'wav': 'audio/wav',
      'ogg': 'audio/ogg',
      'aac': 'audio/aac',

      // Archives
      'zip': 'application/zip',
      'rar': 'application/x-rar-compressed',
      '7z': 'application/x-7z-compressed',
    };

    return typeMap[extension] ?? 'application/octet-stream';
  }
}
