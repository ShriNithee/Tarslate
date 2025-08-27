import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/action_card_widget.dart';
import './widgets/language_selector_widget.dart';
import './widgets/offline_status_widget.dart';
import './widgets/recent_files_widget.dart';
import './widgets/toggle_option_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _enableSummarization = false;
  bool _enableTextToSpeech = true;
  bool _isOfflineReady = true;
  bool _hasNetworkConnection = true;
  String _sourceLanguage = 'English';
  String _targetLanguage = 'Hindi';

  // Mock recent files data
  final List<Map<String, dynamic>> _recentFiles = [
    {
      "id": 1,
      "name": "Legal Document Translation.pdf",
      "type": "pdf",
      "lastModified": DateTime.now().subtract(Duration(hours: 2)),
      "size": "2.4 MB",
      "sourceLanguage": "English",
      "targetLanguage": "Hindi"
    },
    {
      "id": 2,
      "name": "Medical Report Summary.docx",
      "type": "docx",
      "lastModified": DateTime.now().subtract(Duration(days: 1)),
      "size": "1.8 MB",
      "sourceLanguage": "Hindi",
      "targetLanguage": "Tamil"
    },
    {
      "id": 3,
      "name": "Educational Material.txt",
      "type": "text",
      "lastModified": DateTime.now().subtract(Duration(days: 3)),
      "size": "0.5 MB",
      "sourceLanguage": "Tamil",
      "targetLanguage": "English"
    }
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkConnectivityStatus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _checkConnectivityStatus() {
    // Simulate connectivity check
    setState(() {
      _hasNetworkConnection = true;
      _isOfflineReady = true;
    });
  }

  void _navigateToDocumentUpload() {
    Navigator.pushNamed(context, '/document-upload-screen');
  }

  void _navigateToLanguageSelection() async {
    final result =
        await Navigator.pushNamed(context, '/language-selection-screen');

    // Handle the returned language selection data
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        if (result['fromLanguage'] != null &&
            result['fromLanguage'] != 'Auto-detect') {
          _sourceLanguage = result['fromLanguage'];
        }
        if (result['toLanguage'] != null) {
          _targetLanguage = result['toLanguage'];
        }
      });

      // Show confirmation toast
      Fluttertoast.showToast(
        msg: "Languages updated: $_sourceLanguage → $_targetLanguage",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _navigateToTextInput() async {
    // Pass current language selection to text input screen
    await Navigator.pushNamed(
      context,
      '/text-input-screen',
      arguments: {
        'sourceLanguage': _sourceLanguage,
        'targetLanguage': _targetLanguage,
      },
    );
  }

  void _navigateToTranslationResults() {
    Navigator.pushNamed(context, '/translation-results-screen');
  }

  void _navigateToAudioPlayback() {
    Navigator.pushNamed(context, '/audio-playback-screen');
  }

  void _handleRecentFileTap(Map<String, dynamic> file) {
    HapticFeedback.lightImpact();
    // Navigate to translation results with file data
    _navigateToTranslationResults();
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'help_outline',
                color: theme.primaryColor,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Help & Guidance',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to DocuTranslate Pro!',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                '• Upload PDF or Word documents for translation\n'
                '• Scan images with text using your camera\n'
                '• Type or paste text directly\n'
                '• Enable summarization for shorter output\n'
                '• Use text-to-speech to hear translations\n'
                '• All features work offline',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Got it!'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // App Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 2.h,
              ),
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tarslate',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 20.sp,
                              ),
                            ),
                            Text(
                              'Offline Document Translation',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimary
                                    .withValues(alpha: 0.9),
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _showHelpDialog,
                        icon: CustomIconWidget(
                          iconName: 'help_outline',
                          color: theme.colorScheme.onPrimary,
                          size: 6.w,
                        ),
                        iconSize: 6.w,
                        padding: EdgeInsets.all(2.w),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  // Tab Bar
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: theme.colorScheme.onPrimary,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      labelColor: theme.primaryColor,
                      unselectedLabelColor:
                          theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                      labelStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName: 'home',
                                color: _tabController.index == 0
                                    ? theme.primaryColor
                                    : theme.colorScheme.onPrimary
                                        .withValues(alpha: 0.7),
                                size: 4.w,
                              ),
                              SizedBox(width: 1.w),
                              Text('Home'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName: 'history',
                                color: _tabController.index == 1
                                    ? theme.primaryColor
                                    : theme.colorScheme.onPrimary
                                        .withValues(alpha: 0.7),
                                size: 4.w,
                              ),
                              SizedBox(width: 1.w),
                              Text('History'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName: 'settings',
                                color: _tabController.index == 2
                                    ? theme.primaryColor
                                    : theme.colorScheme.onPrimary
                                        .withValues(alpha: 0.7),
                                size: 4.w,
                              ),
                              SizedBox(width: 1.w),
                              Text('Settings'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab Bar View
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildHomeTab(),
                  _buildHistoryTab(),
                  _buildSettingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _navigateToTextInput,
              icon: CustomIconWidget(
                iconName: 'add',
                color: theme.colorScheme.onPrimary,
                size: 5.w,
              ),
              label: Text(
                'Quick Translate',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: theme.primaryColor,
              foregroundColor: theme.colorScheme.onPrimary,
            )
          : null,
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Offline Status
          OfflineStatusWidget(
            isOfflineReady: _isOfflineReady,
            hasNetworkConnection: _hasNetworkConnection,
          ),

          SizedBox(height: 2.h),

          // Language Selector
          LanguageSelectorWidget(
            sourceLanguage: _sourceLanguage,
            targetLanguage: _targetLanguage,
            onTap: _navigateToLanguageSelection,
          ),

          SizedBox(height: 2.h),

          // Action Cards
          Text(
            'Choose Translation Method',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
          ),
          SizedBox(height: 1.h),

          ActionCardWidget(
            title: 'Upload PDF Document',
            iconName: 'picture_as_pdf',
            onTap: _navigateToDocumentUpload,
          ),

          ActionCardWidget(
            title: 'Upload Word Document',
            iconName: 'description',
            onTap: _navigateToDocumentUpload,
          ),

          ActionCardWidget(
            title: 'Scan Image Text',
            iconName: 'camera_alt',
            onTap: _navigateToDocumentUpload,
          ),

          ActionCardWidget(
            title: 'Type or Paste Text',
            iconName: 'text_fields',
            onTap: _navigateToTextInput,
          ),

          SizedBox(height: 2.h),

          // Toggle Options
          Text(
            'Translation Options',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
          ),
          SizedBox(height: 1.h),

          ToggleOptionWidget(
            title: 'Enable Summarization',
            subtitle: 'Get shorter, key-point summaries',
            value: _enableSummarization,
            onChanged: (value) {
              setState(() {
                _enableSummarization = value;
              });
            },
            iconName: 'summarize',
          ),

          ToggleOptionWidget(
            title: 'Enable Text-to-Speech',
            subtitle: 'Hear translations spoken aloud',
            value: _enableTextToSpeech,
            onChanged: (value) {
              setState(() {
                _enableTextToSpeech = value;
              });
            },
            iconName: 'volume_up',
          ),

          SizedBox(height: 2.h),

          // Recent Files
          RecentFilesWidget(
            recentFiles: _recentFiles,
            onFileTap: _handleRecentFileTap,
          ),

          SizedBox(height: 10.h), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Translation History',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
          SizedBox(height: 2.h),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _recentFiles.length,
            itemBuilder: (context, index) {
              final file = _recentFiles[index];
              return Container(
                margin: EdgeInsets.only(bottom: 2.h),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(12),
                  color: theme.cardColor,
                  child: InkWell(
                    onTap: () => _handleRecentFileTap(file),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      child: Row(
                        children: [
                          Container(
                            width: 12.w,
                            height: 12.w,
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: CustomIconWidget(
                                iconName: file['type'] == 'pdf'
                                    ? 'picture_as_pdf'
                                    : 'description',
                                color: theme.primaryColor,
                                size: 6.w,
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  file['name'] as String,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 0.5.h),
                                Text(
                                  '${file['sourceLanguage']} → ${file['targetLanguage']}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.primaryColor,
                                    fontSize: 12.sp,
                                  ),
                                ),
                                Text(
                                  '${file['size']} • ${_formatDate(file['lastModified'] as DateTime)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CustomIconWidget(
                            iconName: 'chevron_right',
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                            size: 5.w,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
          SizedBox(height: 2.h),
          _buildSettingsSection(
            'Translation Settings',
            [
              _buildSettingsItem(
                'Default Languages',
                'Set preferred source and target languages',
                'language',
                () => _navigateToLanguageSelection(),
              ),
              _buildSettingsItem(
                'Translation Quality',
                'High quality (slower) vs Fast (lower quality)',
                'tune',
                () {},
              ),
              _buildSettingsItem(
                'Offline Models',
                'Manage downloaded language models',
                'cloud_download',
                () {},
              ),
            ],
          ),
          _buildSettingsSection(
            'Audio Settings',
            [
              _buildSettingsItem(
                'Voice Speed',
                'Adjust text-to-speech playback speed',
                'speed',
                () {},
              ),
              _buildSettingsItem(
                'Voice Language',
                'Select voice for each language',
                'record_voice_over',
                () {},
              ),
            ],
          ),
          _buildSettingsSection(
            'Storage & Privacy',
            [
              _buildSettingsItem(
                'Clear History',
                'Remove all translation history',
                'delete_sweep',
                () {},
              ),
              _buildSettingsItem(
                'Storage Usage',
                'View app storage and model sizes',
                'storage',
                () {},
              ),
              _buildSettingsItem(
                'Privacy Policy',
                'View our privacy and data policy',
                'privacy_tip',
                () {},
              ),
            ],
          ),
          _buildSettingsSection(
            'Help & Support',
            [
              _buildSettingsItem(
                'User Guide',
                'Learn how to use all features',
                'help',
                () => _showHelpDialog(),
              ),
              _buildSettingsItem(
                'Report Issue',
                'Send feedback or report problems',
                'bug_report',
                () {},
              ),
              _buildSettingsItem(
                'About',
                'App version and information',
                'info',
                () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> items) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 3.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
              color: theme.primaryColor,
            ),
          ),
          SizedBox(height: 1.h),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: items,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
      String title, String subtitle, String iconName, VoidCallback onTap) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: iconName,
                    color: theme.primaryColor,
                    size: 5.w,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 12.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              CustomIconWidget(
                iconName: 'chevron_right',
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                size: 5.w,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}