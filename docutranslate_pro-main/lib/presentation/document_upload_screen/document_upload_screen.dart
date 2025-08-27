import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/file_validation_error.dart';
import './widgets/recent_file_item.dart';
import './widgets/upload_method_card.dart';
import './widgets/upload_progress_widget.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({Key? key}) : super(key: key);

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFileType = 'PDF';
  List<String> _selectedFiles = [];
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _uploadStatus = '';
  String _errorMessage = '';
  String? _errorSuggestion;
  bool _showError = false;

  // Mock recent files data
  final List<Map<String, dynamic>> _recentFiles = [
    {
      "id": "1",
      "name": "Legal_Contract_2024.pdf",
      "size": "2.4 MB",
      "type": "PDF",
      "modified": "27/08/2024",
      "path": "/documents/legal_contract_2024.pdf",
    },
    {
      "id": "2",
      "name": "Medical_Report_Patient.docx",
      "size": "1.8 MB",
      "type": "DOCX",
      "modified": "26/08/2024",
      "path": "/documents/medical_report_patient.docx",
    },
    {
      "id": "3",
      "name": "Educational_Syllabus.pdf",
      "size": "3.2 MB",
      "type": "PDF",
      "modified": "25/08/2024",
      "path": "/documents/educational_syllabus.pdf",
    },
    {
      "id": "4",
      "name": "Government_Form_Application.docx",
      "size": "956 KB",
      "type": "DOCX",
      "modified": "24/08/2024",
      "path": "/documents/government_form_application.docx",
    },
    {
      "id": "5",
      "name": "Healthcare_Guidelines.pdf",
      "size": "4.1 MB",
      "type": "PDF",
      "modified": "23/08/2024",
      "path": "/documents/healthcare_guidelines.pdf",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    try {
      List<String> allowedExtensions =
          _selectedFileType == 'PDF' ? ['pdf'] : ['doc', 'docx'];

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;

        // Validate file size (50MB max)
        if (file.size > 50 * 1024 * 1024) {
          _showValidationError(
            'File size too large. Maximum allowed size is 50MB.',
            'Please compress your file or select a smaller document.',
          );
          return;
        }

        // Validate file type
        String? extension = file.extension?.toLowerCase();
        if (extension == null || !allowedExtensions.contains(extension)) {
          _showValidationError(
            'Unsupported file format. Please select a $_selectedFileType file.',
            'Supported formats: ${allowedExtensions.join(', ').toUpperCase()}',
          );
          return;
        }

        setState(() {
          _selectedFiles = [file.name];
          _showError = false;
        });

        _startUploadProcess(file);
      }
    } catch (e) {
      _showValidationError(
        'Unable to access files. Please check permissions.',
        'Make sure the app has permission to access your files.',
      );
    }
  }

  void _selectRecentFile(Map<String, dynamic> fileData) {
    HapticFeedback.lightImpact();

    String fileName = fileData['name'] as String;
    bool isCurrentlySelected = _selectedFiles.contains(fileName);

    setState(() {
      if (isCurrentlySelected) {
        _selectedFiles.remove(fileName);
      } else {
        _selectedFiles = [fileName];
        _showError = false;
      }
    });
  }

  void _startUploadProcess(PlatformFile file) {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _uploadStatus = 'Preparing file for upload...';
    });

    // Simulate upload progress
    _simulateUploadProgress();
  }

  void _simulateUploadProgress() {
    const int totalSteps = 100;
    int currentStep = 0;

    void updateProgress() {
      if (currentStep < totalSteps && _isUploading) {
        currentStep += 2;
        setState(() {
          _uploadProgress = currentStep.toDouble();

          if (currentStep < 30) {
            _uploadStatus = 'Reading file contents...';
          } else if (currentStep < 60) {
            _uploadStatus = 'Extracting text from document...';
          } else if (currentStep < 90) {
            _uploadStatus = 'Validating document structure...';
          } else {
            _uploadStatus = 'Finalizing upload...';
          }
        });

        Future.delayed(const Duration(milliseconds: 100), updateProgress);
      } else if (_isUploading) {
        _completeUpload();
      }
    }

    updateProgress();
  }

  void _completeUpload() {
    setState(() {
      _isUploading = false;
      _uploadProgress = 100.0;
      _uploadStatus = 'Upload completed successfully!';
    });

    // Navigate to language selection after a brief delay
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pushNamed(context, '/language-selection-screen');
    });
  }

  void _cancelUpload() {
    setState(() {
      _isUploading = false;
      _uploadProgress = 0.0;
      _uploadStatus = '';
      _selectedFiles.clear();
    });
  }

  void _showValidationError(String message, String? suggestion) {
    setState(() {
      _errorMessage = message;
      _errorSuggestion = suggestion;
      _showError = true;
    });
  }

  void _dismissError() {
    setState(() {
      _showError = false;
      _errorMessage = '';
      _errorSuggestion = null;
    });
  }

  void _uploadSelectedFiles() {
    if (_selectedFiles.isNotEmpty) {
      // Find the selected file data
      Map<String, dynamic>? selectedFileData = _recentFiles.firstWhere(
        (file) => file['name'] == _selectedFiles.first,
        orElse: () => {},
      );

      if (selectedFileData.isNotEmpty) {
        setState(() {
          _isUploading = true;
          _uploadProgress = 0.0;
          _uploadStatus = 'Processing ${selectedFileData['name']}...';
        });

        _simulateUploadProgress();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
        leading: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              margin: EdgeInsets.all(2.w),
              child: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
                size: 6.w,
              ),
            ),
          ),
        ),
        title: Text(
          'Upload $_selectedFileType Document',
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 4.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _selectedFileType,
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // File type selector
            Container(
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                onTap: (index) {
                  setState(() {
                    _selectedFileType = index == 0 ? 'PDF' : 'DOCX';
                    _selectedFiles.clear();
                    _showError = false;
                  });
                },
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'picture_as_pdf',
                          color: _selectedFileType == 'PDF'
                              ? AppTheme.lightTheme.tabBarTheme.labelColor!
                              : AppTheme
                                  .lightTheme.tabBarTheme.unselectedLabelColor!,
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text('PDF Files'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'description',
                          color: _selectedFileType == 'DOCX'
                              ? AppTheme.lightTheme.tabBarTheme.labelColor!
                              : AppTheme
                                  .lightTheme.tabBarTheme.unselectedLabelColor!,
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text('DOCX Files'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Error display
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: FileValidationError(
                errorMessage: _errorMessage,
                suggestion: _errorSuggestion,
                isVisible: _showError,
                onDismiss: _dismissError,
              ),
            ),

            // Upload progress
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: UploadProgressWidget(
                progress: _uploadProgress,
                statusText: _uploadStatus,
                isVisible: _isUploading,
                onCancel: _cancelUpload,
              ),
            ),

            // Main content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildUploadContent(),
                  _buildUploadContent(),
                ],
              ),
            ),

            // Upload button
            if (_selectedFiles.isNotEmpty && !_isUploading)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(4.w),
                child: ElevatedButton(
                  onPressed: _uploadSelectedFiles,
                  style:
                      AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                    minimumSize:
                        WidgetStateProperty.all(Size(double.infinity, 7.h)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'cloud_upload',
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                        size: 5.w,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'Upload Selected (${_selectedFiles.length})',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),

          // Upload methods section
          Text(
            'Choose Upload Method',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          UploadMethodCard(
            title: 'Browse Files',
            description:
                'Select $_selectedFileType files from your device storage',
            iconName: 'folder_open',
            onTap: _pickFiles,
            isEnabled: !_isUploading,
          ),

          UploadMethodCard(
            title: 'Recent Files',
            description: 'Choose from recently accessed documents',
            iconName: 'history',
            onTap: () {
              // Scroll to recent files section
            },
            isEnabled: !_isUploading,
          ),

          UploadMethodCard(
            title: 'Cloud Storage',
            description: 'Access files from Google Drive or iCloud',
            iconName: 'cloud',
            onTap: () {
              _showValidationError(
                'Cloud storage integration coming soon!',
                'Please use Browse Files or Recent Files for now.',
              );
            },
            isEnabled: false,
          ),

          SizedBox(height: 3.h),

          // Recent files section
          Text(
            'Recent $_selectedFileType Files',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),

          // Filter recent files by type
          ..._recentFiles
              .where((file) =>
                  file['type'].toString().toLowerCase() ==
                  _selectedFileType.toLowerCase())
              .map((file) => RecentFileItem(
                    fileData: file,
                    isSelected: _selectedFiles.contains(file['name']),
                    onTap: () => _selectRecentFile(file),
                  ))
              .toList(),

          if (_recentFiles
              .where((file) =>
                  file['type'].toString().toLowerCase() ==
                  _selectedFileType.toLowerCase())
              .isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(6.w),
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'folder_open',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 12.w,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'No recent $_selectedFileType files found',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Use "Browse Files" to select documents from your device',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

          SizedBox(height: 10.h),
        ],
      ),
    );
  }
}
