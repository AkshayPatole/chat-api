import 'package:flutter/services.dart';

class NoEmojiNoSpaceFormatter extends TextInputFormatter {
  final emojiRegex = RegExp(
      r'[\u{1F600}-\u{1F64F}' // Emoticons
      r'\u{1F300}-\u{1F5FF}' // Symbols & Pictographs
      r'\u{1F680}-\u{1F6FF}' // Transport & Map
      r'\u{1F1E0}-\u{1F1FF}' // Flags
      r'\u2600-\u26FF'       // Misc symbols
      r'\u2700-\u27BF'       // Dingbats
      r']+',
      unicode: true);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String cleanText = newValue.text
        .replaceAll(emojiRegex, '') 
        .replaceAll(RegExp(r'^\s+$'), '') 
        .replaceAll(RegExp(r'\s{2,}'), ' '); 

    return newValue.copyWith(
      text: cleanText,
      selection: TextSelection.collapsed(offset: cleanText.length),
    );
  }
}
