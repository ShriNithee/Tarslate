import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/auto_detection_widget.dart';
import './widgets/language_switcher_widget.dart';
import './widgets/text_formatting_toolbar_widget.dart';
import './widgets/text_input_area_widget.dart';
import './widgets/translate_button_widget.dart';
import './widgets/voice_input_widget.dart';

class TextInputScreen extends StatefulWidget {
  const TextInputScreen({Key? key}) : super(key: key);

  @override
  State<TextInputScreen> createState() => _TextInputScreenState();
}

class _TextInputScreenState extends State<TextInputScreen> {
  final TextEditingController _textController = TextEditingController();

  // Language state
  String _currentInputLanguage = 'English';
  final List<String> _supportedLanguages = ['English', 'Hindi'];

  // Voice input state
  bool _isListening = false;
  bool _isVoiceAvailable = true;

  // Auto detection state
  bool _isAutoDetectionEnabled = false;
  String? _detectedLanguage;
  double? _detectionConfidence;

  // Text formatting state
  bool _isBoldEnabled = false;
  bool _isItalicEnabled = false;
  bool _isBulletEnabled = false;

  // Translation state
  bool _isTranslating = false;

  // Mock data for language detection
  final Map<String, Map<String, dynamic>> _mockDetectionData = {
    'hello world': {'language': 'English', 'confidence': 95.0},
    'नमस्ते दुनिया': {'language': 'Hindi', 'confidence': 92.0},
    'how are you': {'language': 'English', 'confidence': 88.0},
    'आप कैसे हैं': {'language': 'Hindi', 'confidence': 90.0},
    'good morning': {'language': 'English', 'confidence': 93.0},
    'सुप्रभात': {'language': 'Hindi', 'confidence': 89.0},
  };

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);

    // Get language preferences from arguments if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        setState(() {
          if (args['sourceLanguage'] != null) {
            _currentInputLanguage = args['sourceLanguage'];
          }
          // Store target language for later use
          if (args['targetLanguage'] != null) {
            // You can add a _targetLanguage variable to use this
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (_isAutoDetectionEnabled && _textController.text.isNotEmpty) {
      _performLanguageDetection(_textController.text);
    }
    setState(() {});
  }

  void _performLanguageDetection(String text) {
    // Simulate language detection with mock data
    final lowerText = text.toLowerCase().trim();

    // Check for exact matches first
    if (_mockDetectionData.containsKey(lowerText)) {
      final detection = _mockDetectionData[lowerText]!;
      setState(() {
        _detectedLanguage = detection['language'] as String;
        _detectionConfidence = detection['confidence'] as double;
      });
      return;
    }

    // Check for partial matches or patterns
    if (text.contains(RegExp(r'[अ-ह]'))) {
      // Contains Devanagari characters
      setState(() {
        _detectedLanguage = 'Hindi';
        _detectionConfidence = 85.0;
      });
    } else if (text.contains(RegExp(r'[a-zA-Z]'))) {
      // Contains English characters
      setState(() {
        _detectedLanguage = 'English';
        _detectionConfidence = 80.0;
      });
    } else {
      setState(() {
        _detectedLanguage = null;
        _detectionConfidence = null;
      });
    }
  }

  void _switchLanguage() {
    setState(() {
      final currentIndex = _supportedLanguages.indexOf(_currentInputLanguage);
      final nextIndex = (currentIndex + 1) % _supportedLanguages.length;
      _currentInputLanguage = _supportedLanguages[nextIndex];
    });

    Fluttertoast.showToast(
      msg: "Input language switched to $_currentInputLanguage",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      if (clipboardData != null && clipboardData.text != null) {
        final currentText = _textController.text;
        final selection = _textController.selection;

        final newText = currentText.replaceRange(
          selection.start,
          selection.end,
          clipboardData.text!,
        );

        _textController.text = newText;
        _textController.selection = TextSelection.collapsed(
          offset: selection.start + clipboardData.text!.length,
        );

        Fluttertoast.showToast(
          msg: "Text pasted successfully",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } else {
        Fluttertoast.showToast(
          msg: "No text found in clipboard",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to paste text",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _clearAllText() {
    if (_textController.text.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Clear All Text',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to clear all entered text? This action cannot be undone.',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _textController.clear();
                setState(() {
                  _detectedLanguage = null;
                  _detectionConfidence = null;
                });
                Navigator.of(context).pop();
                Fluttertoast.showToast(
                  msg: "All text cleared",
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.error,
              ),
              child: Text('Clear All'),
            ),
          ],
        );
      },
    );
  }

  void _toggleVoiceInput() {
    setState(() {
      _isListening = !_isListening;
    });

    if (_isListening) {
      // Simulate voice input
      Fluttertoast.showToast(
        msg: "Voice input started - speak now",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );

      // Simulate voice recognition after 3 seconds
      Future.delayed(Duration(seconds: 3), () {
        if (_isListening) {
          setState(() {
            _isListening = false;
          });

          // Add mock voice input text
          final mockVoiceText = _currentInputLanguage == 'Hindi'
              ? "यह आवाज़ से लिखा गया टेक्स्ट है"
              : "This is voice input text";

          _textController.text +=
              (_textController.text.isEmpty ? '' : ' ') + mockVoiceText;

          Fluttertoast.showToast(
            msg: "Voice input completed",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      });
    } else {
      Fluttertoast.showToast(
        msg: "Voice input stopped",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _toggleAutoDetection(bool enabled) {
    setState(() {
      _isAutoDetectionEnabled = enabled;
      if (!enabled) {
        _detectedLanguage = null;
        _detectionConfidence = null;
      } else if (_textController.text.isNotEmpty) {
        _performLanguageDetection(_textController.text);
      }
    });
  }

  void _toggleBold() {
    setState(() {
      _isBoldEnabled = !_isBoldEnabled;
    });
  }

  void _toggleItalic() {
    setState(() {
      _isItalicEnabled = !_isItalicEnabled;
    });
  }

  void _toggleBulletPoints() {
    setState(() {
      _isBulletEnabled = !_isBulletEnabled;
    });
  }

  Future<void> _translateText() async {
    if (_textController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: "Please enter text to translate",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    setState(() {
      _isTranslating = true;
    });

    // Simulate translation process
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isTranslating = false;
    });

    // Navigate directly to translation results screen instead of language selection
    Navigator.pushNamed(
      context,
      AppRoutes.translationResults,
      arguments: {
        'inputText': _textController.text,
        'inputLanguage': _detectedLanguage ?? _currentInputLanguage,
        'targetLanguage':
            'Hindi', // Default target language, can be made dynamic
        'translatedText': _getTranslatedText(_textController.text,
            _detectedLanguage ?? _currentInputLanguage, 'Hindi'),
        'formatting': {
          'bold': _isBoldEnabled,
          'italic': _isItalicEnabled,
          'bullets': _isBulletEnabled,
        },
        'confidence': _detectionConfidence ?? 95.0,
      },
    );
  }

  // Add method to simulate translation
  String _getTranslatedText(
      String inputText, String fromLanguage, String toLanguage) {
    // Mock translation based on detected or selected language
    final mockTranslations = {
      'hello world': {
        'English-Hindi': 'नमस्ते दुनिया',
        'English-Tamil': 'வணக்கம் உலகம்',
      },
      'how are you': {
        'English-Hindi': 'आप कैसे हैं',
        'English-Tamil': 'நீங்கள் எப்படி இருக்கிறீர்கள்',
      },
      'good morning': {
        'English-Hindi': 'सुप्रभात',
        'English-Tamil': 'காலை வணக்கம்',
      },
      'नमस्ते दुनिया': {
        'Hindi-English': 'Hello World',
        'Hindi-Tamil': 'வணக்கம் உலகம்',
      },
      'आप कैसे हैं': {
        'Hindi-English': 'How are you',
        'Hindi-Tamil': 'நீங்கள் எப்படி இருக்கிறீர்கள்',
      },
    };

    final key = '${fromLanguage}-${toLanguage}';
    final lowerText = inputText.toLowerCase().trim();

    if (mockTranslations.containsKey(lowerText) &&
        mockTranslations[lowerText]!.containsKey(key)) {
      return mockTranslations[lowerText]![key]!;
    }

    // Default mock translation
    if (toLanguage == 'Hindi') {
      return 'अनुवादित पाठ: $inputText';
    } else if (toLanguage == 'Tamil') {
      return 'மொழிபெயர்க்கப்பட்ட உரை: $inputText';
    } else {
      return 'Translated text: $inputText';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Text Input',
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        foregroundColor: AppTheme.lightTheme.appBarTheme.foregroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
        leading: IconButton(
          onPressed: () => Navigator.pushNamed(context, '/home-screen'),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 24,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: LanguageSwitcherWidget(
              currentLanguage: _currentInputLanguage,
              onLanguageSwitch: _switchLanguage,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header info
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primaryContainer
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'info_outline',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        'Enter or paste text in $_currentInputLanguage for translation. Use voice input or auto-detection for convenience.',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Text input area
              TextInputAreaWidget(
                controller: _textController,
                hintText:
                    'Type or paste your text here in $_currentInputLanguage...',
                onTextChanged: (String text) => _onTextChanged(),
                onPaste: _pasteFromClipboard,
                onClear: _clearAllText,
              ),

              SizedBox(height: 3.h),

              // Voice input and auto detection row
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: VoiceInputWidget(
                      isListening: _isListening,
                      onToggleListening: _toggleVoiceInput,
                      isAvailable: _isVoiceAvailable,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    flex: 3,
                    child: AutoDetectionWidget(
                      isEnabled: _isAutoDetectionEnabled,
                      onToggle: _toggleAutoDetection,
                      detectedLanguage: _detectedLanguage,
                      confidence: _detectionConfidence,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Text formatting toolbar
              TextFormattingToolbarWidget(
                isBoldEnabled: _isBoldEnabled,
                isItalicEnabled: _isItalicEnabled,
                isBulletEnabled: _isBulletEnabled,
                onBoldToggle: _toggleBold,
                onItalicToggle: _toggleItalic,
                onBulletToggle: _toggleBulletPoints,
              ),

              SizedBox(height: 4.h),

              // Translate button
              TranslateButtonWidget(
                isEnabled: _textController.text.trim().isNotEmpty,
                isLoading: _isTranslating,
                onPressed: _translateText,
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
