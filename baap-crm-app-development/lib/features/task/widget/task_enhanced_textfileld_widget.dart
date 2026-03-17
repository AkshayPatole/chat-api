// import 'package:flutter/material.dart';
// import '../../../utils/constants/app_colors.dart';
// import '../../../utils/spech_to_text_utlity.dart';
// import '../../../utils/themes/app_text_style.dart';

// class TaskEnhancedTextFieldWidget extends StatefulWidget {
//   final TextEditingController controller;
//   final String hintText;
//   final IconData prefixIcon;
//   final String? Function(String?)? validator;
//   final int maxLines;
//   final VoidCallback? onTap;
//   final bool readOnly;
//   final bool enableSpeechToText;
//   final String? speechLocale;

//   const TaskEnhancedTextFieldWidget({
//     super.key,
//     required this.controller,
//     required this.hintText,
//     required this.prefixIcon,
//     this.validator,
//     this.maxLines = 1,
//     this.onTap,
//     this.readOnly = false,
//     this.enableSpeechToText = false, // Changed default to false for explicit control
//     this.speechLocale = 'en_US',
//   });

//   @override
//   State<TaskEnhancedTextFieldWidget> createState() => _TaskEnhancedTextFieldWidgetState();
// }

// class _TaskEnhancedTextFieldWidgetState extends State<TaskEnhancedTextFieldWidget>
//     with TickerProviderStateMixin {
//   bool _isListening = false;
//   bool _speechAvailable = false;
//   String _speechError = '';
//   late AnimationController _animationController;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
    
//     // Initialize animation controller for mic button
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1000),
//       vsync: this,
//     );
//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.2,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     ));
    
//     // Only initialize speech if enabled
//     if (widget.enableSpeechToText) {
//       _initializeSpeech();
//     }
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     // Only dispose speech if it was enabled
//     if (widget.enableSpeechToText) {
//       SpeechToTextUtility.dispose();
//     }
//     super.dispose();
//   }

//   Future<void> _initializeSpeech() async {
//     try {
//       final available = await SpeechToTextUtility.initialize();
//       if (mounted) {
//         setState(() {
//           _speechAvailable = available;
//         });
//       }
//     } catch (e) {
//       debugPrint('Speech initialization error: $e');
//       if (mounted) {
//         setState(() {
//           _speechAvailable = false;
//         });
//       }
//     }
//   }

//   Future<void> _startListening() async {
//     if (!_speechAvailable) {
//       _showError('Speech recognition not available');
//       return;
//     }

//     setState(() {
//       _isListening = true;
//       _speechError = '';
//     });
    
//     // Start pulsing animation
//     _animationController.repeat(reverse: true);

//     await SpeechToTextUtility.startListening(
//       onResult: (String result) {
//         if (mounted) {
//           // Replace existing text with new result for better UX
//           widget.controller.text = result;
          
//           // Move cursor to end
//           widget.controller.selection = TextSelection.fromPosition(
//             TextPosition(offset: widget.controller.text.length),
//           );
//         }
//       },
//       onError: (String error) {
//         if (mounted) {
//           _showError(error);
//           _stopListening();
//         }
//       },
//       onListeningStarted: () {
//         debugPrint('Speech listening started');
//       },
//       onListeningStopped: () {
//         if (mounted) {
//           _stopListening();
//         }
//       },
//     );
//   }

//   Future<void> _stopListening() async {
//     await SpeechToTextUtility.stopListening();
    
//     if (mounted) {
//       setState(() {
//         _isListening = false;
//       });
      
//       // Stop animation
//       _animationController.stop();
//       _animationController.reset();
//     }
//   }

//   void _showError(String error) {
//     setState(() {
//       _speechError = error;
//     });
    
//     // Show snackbar with error
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(error),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Widget _buildSpeechButton() {
//     // First check: is speech-to-text enabled?
//     if (!widget.enableSpeechToText) {
//       return const SizedBox.shrink();
//     }

//     // Second check: is speech recognition available on device?
//     if (!_speechAvailable) {
//       return const SizedBox.shrink();
//     }

//     // Third check: don't show mic if field is read-only
//     if (widget.readOnly) {
//       return const SizedBox.shrink();
//     }

//     return AnimatedBuilder(
//       animation: _scaleAnimation,
//       builder: (context, child) {
//         return Transform.scale(
//           scale: _isListening ? _scaleAnimation.value : 1.0,
//           child: Container(
//             margin: const EdgeInsets.only(right: 8),
//             child: InkWell(
//               onTap: _isListening ? _stopListening : _startListening,
//               borderRadius: BorderRadius.circular(20),
//               child: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: _isListening 
//                       ? Colors.red.withOpacity(0.2)
//                       : AppColors.parentBgColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(
//                     color: _isListening 
//                         ? Colors.red
//                         : AppColors.parentBgColor.withOpacity(0.3),
//                     width: 1,
//                   ),
//                 ),
//                 child: Icon(
//                   _isListening ? Icons.mic : Icons.mic_none,
//                   size: 20,
//                   color: _isListening 
//                       ? Colors.red
//                       : AppColors.parentBgColor,
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextFormField(
//             cursorColor: AppColors.parentBgColor,
//             controller: widget.controller,
//             maxLines: widget.maxLines,
//             readOnly: widget.readOnly,
//             onTap: widget.onTap,
//             validator: widget.validator,
//             autovalidateMode: AutovalidateMode.onUserInteraction,
//             style: AppTextStyle.mediumNormalText.copyWith(
//               color: AppColors.white,
//               fontSize: 14,
//             ),
//             decoration: InputDecoration(
//               hintText: widget.hintText,
//               hintStyle: AppTextStyle.smallNormalText.copyWith(
//                 color: AppColors.textGreyColor.withOpacity(0.6),
//               ),
//               prefixIcon: Container(
//                 margin: const EdgeInsets.all(12),
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.parentBgColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(
//                   widget.prefixIcon,
//                   size: 20,
//                   color: AppColors.parentBgColor,
//                 ),
//               ),
//               // Conditionally show suffix icon only when speech-to-text is enabled
//               suffixIcon: widget.enableSpeechToText ? _buildSpeechButton() : null,
//               filled: true,
//               fillColor: AppColors.cardBackgroundColor.withOpacity(0.8),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: AppColors.textGreyColor.withOpacity(0.2),
//                 ),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: _isListening 
//                       ? Colors.red.withOpacity(0.5)
//                       : AppColors.textGreyColor.withOpacity(0.2),
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: _isListening 
//                       ? Colors.red
//                       : AppColors.parentBgColor,
//                   width: 2,
//                 ),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 1,
//                 ),
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             ),
//           ),
//         ),
        
//         // Show listening indicator only when speech is enabled and listening
//         if (widget.enableSpeechToText && _isListening)
//           Padding(
//             padding: const EdgeInsets.only(top: 8, left: 4),
//             child: Row(
//               children: [
//                 const SizedBox(
//                   width: 12,
//                   height: 12,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Listening... Tap mic to stop',
//                   style: AppTextStyle.smallNormalText.copyWith(
//                     color: Colors.red,
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//       ],
//     );
//   }
// }