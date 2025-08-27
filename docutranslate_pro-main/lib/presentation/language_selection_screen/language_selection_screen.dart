import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/language_section_widget.dart';
import './widgets/swap_languages_button_widget.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({Key? key}) : super(key: key);

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  String _selectedFromLanguage = 'auto';
  String _selectedToLanguage = 'hi';
  double? _autoDetectConfidence = 0.85;

  // Mock data for supported languages
  final List<Map<String, dynamic>> _supportedLanguages = [
    {
      'code': 'en',
      'name': 'English',
      'nativeName': 'English',
      'flag': '🇺🇸',
      'isOfflineAvailable': true,
    },
    {
      'code': 'hi',
      'name': 'Hindi',
      'nativeName': 'हिन्दी',
      'flag': '🇮🇳',
      'isOfflineAvailable': true,
    },
    {
      'code': 'ta',
      'name': 'Tamil',
      'nativeName': 'தமிழ்',
      'flag': '🇮🇳',
      'isOfflineAvailable': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSavedLanguagePreferences();
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start slide animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _slideController.forward();
    });
  }

  void _loadSavedLanguagePreferences() {
    // In a real app, this would load from SharedPreferences
    // For now, using default values
    setState(() {
      _selectedFromLanguage = 'auto';
      _selectedToLanguage = 'hi';
    });
  }

  void _handleFromLanguageSelection(String languageCode) {
    setState(() {
      _selectedFromLanguage = languageCode;
      if (languageCode == 'auto') {
        _autoDetectConfidence = 0.85; // Mock confidence level
      }
    });
    _provideFeedback();
  }

  void _handleToLanguageSelection(String languageCode) {
    setState(() {
      _selectedToLanguage = languageCode;
    });
    _provideFeedback();
  }

  void _handleSwapLanguages() {
    if (_selectedFromLanguage == 'auto') return;

    setState(() {
      final temp = _selectedFromLanguage;
      _selectedFromLanguage = _selectedToLanguage;
      _selectedToLanguage = temp;
      _autoDetectConfidence = null;
    });
    _provideFeedback();
  }

  void _handleAudioPreview(String languageCode) {
    // Mock audio preview functionality
    _provideFeedback();

    // In a real app, this would play sample text in the selected language
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Playing sample audio for ${_getLanguageName(languageCode)}',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _handleApplyChanges() {
    _provideFeedback();

    // Save language preferences (in real app, would use SharedPreferences)
    _saveLanguagePreferences();

    // Get the current route's arguments to check if we came from text input
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    if (args != null && args.containsKey('inputText')) {
      // If we came from text input screen, proceed to translation results
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.translationResults,
        arguments: {
          'inputText': args['inputText'],
          'inputLanguage': _selectedFromLanguage == 'auto'
              ? 'English'
              : _getLanguageName(_selectedFromLanguage),
          'targetLanguage': _getLanguageName(_selectedToLanguage),
          'translatedText': _getTranslatedText(
              args['inputText'],
              _selectedFromLanguage == 'auto'
                  ? 'English'
                  : _getLanguageName(_selectedFromLanguage),
              _getLanguageName(_selectedToLanguage)),
          'formatting': args['formatting'] ?? {},
          'confidence': _autoDetectConfidence != null
              ? _autoDetectConfidence! * 100
              : 95.0,
        },
      );
    } else {
      // Return to previous screen with selected languages for home screen update
      Navigator.pop(context, {
        'fromLanguage': _selectedFromLanguage == 'auto'
            ? 'Auto-detect'
            : _getLanguageName(_selectedFromLanguage),
        'toLanguage': _getLanguageName(_selectedToLanguage),
        'autoDetectConfidence': _autoDetectConfidence,
      });
    }
  }

  void _saveLanguagePreferences() {
    // In a real app, this would save to SharedPreferences
    // For now, just a placeholder
  }

  void _provideFeedback() {
    HapticFeedback.lightImpact();
  }

  String _getLanguageName(String languageCode) {
    final language = _supportedLanguages.firstWhere(
      (lang) => lang['code'] == languageCode,
      orElse: () => {'name': 'Unknown'},
    );
    return language['name'] as String;
  }

  bool _canSwapLanguages() {
    return _selectedFromLanguage != 'auto' &&
        _selectedFromLanguage != _selectedToLanguage;
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      SizedBox(height: 2.h),

                      // From Language Section
                      LanguageSectionWidget(
                        title: 'Translate From',
                        selectedLanguageCode: _selectedFromLanguage,
                        languages: _supportedLanguages,
                        onLanguageSelected: _handleFromLanguageSelection,
                        onAudioPreview: _handleAudioPreview,
                        showAutoDetect: true,
                        confidenceLevel: _selectedFromLanguage == 'auto'
                            ? _autoDetectConfidence
                            : null,
                      ),

                      // Swap Button
                      SwapLanguagesButtonWidget(
                        onSwap: _handleSwapLanguages,
                        isEnabled: _canSwapLanguages(),
                      ),

                      // To Language Section
                      LanguageSectionWidget(
                        title: 'Translate To',
                        selectedLanguageCode: _selectedToLanguage,
                        languages: _supportedLanguages,
                        onLanguageSelected: _handleToLanguageSelection,
                        onAudioPreview: _handleAudioPreview,
                      ),

                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),

              // Apply Button
              _buildApplyButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Close Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: CustomIconWidget(
                  iconName: 'close',
                  size: 20,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ),
          ),

          SizedBox(width: 4.w),

          // Title
          Expanded(
            child: Text(
              'Select Languages',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(width: 14.w), // Balance the close button
        ],
      ),
    );
  }

  Widget _buildApplyButton() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Language Selection Summary
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'translate',
                  size: 20,
                  color: AppTheme.lightTheme.primaryColor,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    '${_selectedFromLanguage == 'auto' ? 'Auto-detect' : _getLanguageName(_selectedFromLanguage)} → ${_getLanguageName(_selectedToLanguage)}',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_selectedFromLanguage == 'auto' &&
                    _autoDetectConfidence != null)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color:
                          AppTheme.getSuccessColor(true).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${(_autoDetectConfidence! * 100).toInt()}%',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.getSuccessColor(true),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          // Apply Changes Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleApplyChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'check_circle',
                    size: 20,
                    color: Colors.white,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Apply Changes',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTranslatedText(
      String inputText, String fromLanguage, String toLanguage) {
    // Mock translation based on languages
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
}
