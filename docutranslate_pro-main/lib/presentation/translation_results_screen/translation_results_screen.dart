import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/domain_term_highlight.dart';
import './widgets/export_buttons_section.dart';
import './widgets/glossary_popup.dart';
import './widgets/original_text_section.dart';
import './widgets/text_to_speech_fab.dart';
import './widgets/translation_confidence_indicator.dart';

class TranslationResultsScreen extends StatefulWidget {
  const TranslationResultsScreen({Key? key}) : super(key: key);

  @override
  State<TranslationResultsScreen> createState() =>
      _TranslationResultsScreenState();
}

class _TranslationResultsScreenState extends State<TranslationResultsScreen> {
  bool _showSummary = false;
  bool _summarizationEnabled = true;

  // Runtime data (populated from navigation arguments; falls back to mock)
  String _originalText = '';
  String _translatedText = '';
  String? _summarizedText;
  String _sourceLanguage = "English";
  String _targetLanguage = "Hindi";
  double _confidence = 0.87;
  bool _glossaryLoaded = false;

  @override
  void initState() {
    super.initState();
    // Read arguments after first frame to ensure context has route
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        setState(() {
          _originalText = (args['inputText'] as String?)?.trim() ?? _originalText;
          _translatedText = (args['translatedText'] as String?)?.trim() ?? _translatedText;
          _sourceLanguage = (args['inputLanguage'] as String?)?.trim() ?? _sourceLanguage;
          _targetLanguage = (args['targetLanguage'] as String?)?.trim() ?? _targetLanguage;
          final dynamic conf = args['confidence'];
          if (conf is num) {
            _confidence = conf.toDouble() / (conf > 1 ? 100.0 : 1.0);
          }
          // Optional: summarized text and summarization toggle
          _summarizedText = (args['summarizedText'] as String?)?.trim();
          final dynamic summarizeFlag = args['summarize'];
          if (summarizeFlag is bool) {
            _summarizationEnabled = summarizeFlag;
            _showSummary = summarizeFlag && (_summarizedText != null && _summarizedText!.isNotEmpty);
          }
        });
      }

      // Provide safe fallbacks if args were not provided
      if (_originalText.isEmpty || _translatedText.isEmpty) {
        setState(() {
          _originalText = _originalText.isNotEmpty
              ? _originalText
              : "Enter text in previous screen to see results here.";
          _translatedText = _translatedText.isNotEmpty
              ? _translatedText
              : "No translation available. Please try again.";
        });
      }
      // Load extended glossary from assets
      _loadGlossaries();
    });
  }

  // Mock domain terms with definitions
  final Map<String, Map<String, dynamic>> _domainTerms = {
    'plaintiff': {
      'definition':
          'A person who brings a case against another in a court of law. In Hindi legal context, this refers to the party who initiates legal proceedings.',
      'domain': 'legal'
    },
    'motion': {
      'definition':
          'A formal request made to a court for a specific ruling or order. It is a procedural step in legal proceedings.',
      'domain': 'legal'
    },
    'summary judgment': {
      'definition':
          'A judgment entered by a court for one party against another party without a full trial. It is granted when there are no disputes over material facts.',
      'domain': 'legal'
    },
    'defendant': {
      'definition':
          'An individual, company, or institution sued or accused in a court of law. The party against whom legal action is brought.',
      'domain': 'legal'
    },
    'breach': {
      'definition':
          'An act of breaking or failing to observe a law, agreement, or code of conduct. In contract law, it refers to violation of contractual terms.',
      'domain': 'legal'
    },
    'contract': {
      'definition':
          'A written or spoken agreement that is intended to be enforceable by law. It creates legal obligations between parties.',
      'domain': 'legal'
    },
    'material breach': {
      'definition':
          'A significant violation of a contract that defeats the purpose of the agreement and gives the non-breaching party the right to terminate.',
      'domain': 'legal'
    },
    'damages': {
      'definition':
          'Money claimed by, or ordered to be paid to, a person as compensation for a loss or injury caused by another party.',
      'domain': 'legal'
    }
  };

  Future<void> _loadGlossaries() async {
    try {
      final bundle = DefaultAssetBundle.of(context);
      final legalJson = await bundle.loadString('assets/glossary/legal.json');
      final medicalJson = await bundle.loadString('assets/glossary/medical.json');
      final educationJson = await bundle.loadString('assets/glossary/education.json');

      final Map<String, dynamic> legal = json.decode(legalJson);
      final Map<String, dynamic> medical = json.decode(medicalJson);
      final Map<String, dynamic> education = json.decode(educationJson);

      setState(() {
        // Merge into domain terms map
        for (final entry in legal.entries) {
          final value = Map<String, dynamic>.from(entry.value as Map);
          _domainTerms[entry.key] = value;
        }
        for (final entry in medical.entries) {
          final value = Map<String, dynamic>.from(entry.value as Map);
          _domainTerms[entry.key] = value;
        }
        for (final entry in education.entries) {
          final value = Map<String, dynamic>.from(entry.value as Map);
          _domainTerms[entry.key] = value;
        }
        _glossaryLoaded = true;
      });
    } catch (_) {
      // If assets fail to load, keep built-in sample terms
    }
  }

  void _showGlossaryPopup(String term, String definition, String domain) {
    showDialog(
      context: context,
      builder: (context) => GlossaryPopup(
        term: term,
        definition: definition,
        domain: domain,
      ),
    );
  }

  void _navigateToAudioPlayback() {
    Navigator.pushNamed(context, '/audio-playback-screen');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Translation Results',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            Text(
              '$_sourceLanguage → $_targetLanguage',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Share functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Share functionality activated'),
                  backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
                ),
              );
            },
            icon: CustomIconWidget(
              iconName: 'share',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Original Text Section (Collapsible)
              OriginalTextSection(
                originalText: _originalText,
                sourceLanguage: _sourceLanguage,
              ),

              // Translation Confidence Indicator
              TranslationConfidenceIndicator(
                confidence: _confidence,
              ),

              // Summarization Toggle (if enabled)
              if (_summarizationEnabled)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primaryContainer
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'summarize',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 5.w,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'View Summary',
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              'Toggle between full translation and summary',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _showSummary,
                        onChanged: (_summarizedText == null || _summarizedText!.isEmpty)
                            ? null
                            : (value) {
                                setState(() {
                                  _showSummary = value;
                                });
                              },
                      ),
                    ],
                  ),
                ),

              // Translated Text Section with Domain Highlighting
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomIconWidget(
                            iconName: 'translate',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 5.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _showSummary ? 'Summary' : 'Translation',
                                style: AppTheme.lightTheme.textTheme.titleLarge
                                    ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                ),
                              ),
                              Text(
                                'Target: $_targetLanguage',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: 300),
                      child: Container(
                        key: ValueKey(_showSummary),
                        width: double.infinity,
                        child: DomainTermHighlight(
                          text: _showSummary && _summarizedText != null && _summarizedText!.isNotEmpty
                              ? _summarizedText!
                              : _translatedText,
                          domainTerms: _domainTerms,
                          onTermTap: _showGlossaryPopup,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Domain Legend
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Domain Terms Legend',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4.w,
                                height: 4.w,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Legal',
                                style: AppTheme.lightTheme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4.w,
                                height: 4.w,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Medical',
                                style: AppTheme.lightTheme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4.w,
                                height: 4.w,
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Education',
                                style: AppTheme.lightTheme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Tap on highlighted terms for definitions',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              // Export Options
              ExportButtonsSection(
                translatedText: _showSummary && _summarizedText != null && _summarizedText!.isNotEmpty
                    ? _summarizedText!
                    : _translatedText,
                originalText: _originalText,
                sourceLanguage: _sourceLanguage,
                targetLanguage: _targetLanguage,
              ),

              SizedBox(height: 10.h), // Space for FAB
            ],
          ),
        ),
      ),
      floatingActionButton: TextToSpeechFab(
        text: _showSummary && _summarizedText != null && _summarizedText!.isNotEmpty
            ? _summarizedText!
            : _translatedText,
        language: _targetLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
