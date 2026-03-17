
// Response model for signed URL
class SignedUrlResponse {
  final String signedUrl;
  final String fileUrl;
  final String fileName;
  final bool success;
  final String message;

  SignedUrlResponse({
    required this.signedUrl,
    required this.fileUrl,
    required this.fileName,
    required this.success,
    required this.message,
  });

  factory SignedUrlResponse.fromJson(Map<String, dynamic> json) {
    // Handle the actual API response format
    String url = json['url'] ?? '';
    String fileName = json['fileName'] ?? '';
    
    // Extract base URL without query parameters for fileUrl
    String fileUrl = '';
    if (url.isNotEmpty) {
      Uri uri = Uri.parse(url);
      fileUrl = '${uri.scheme}://${uri.host}${uri.path}';
    }
    
    return SignedUrlResponse(
      signedUrl: url,
      fileUrl: fileUrl,
      fileName: fileName,
      success: url.isNotEmpty,
      message: url.isNotEmpty ? 'Success' : 'Failed to get signed URL',
    );
  }
}
