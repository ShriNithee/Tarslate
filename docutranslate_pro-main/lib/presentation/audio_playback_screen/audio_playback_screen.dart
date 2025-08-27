import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/audio_actions_widget.dart';
import './widgets/media_controls_widget.dart';
import './widgets/progress_bar_widget.dart';
import './widgets/text_display_widget.dart';
import './widgets/voice_settings_widget.dart';

class AudioPlaybackScreen extends StatefulWidget {
  const AudioPlaybackScreen({Key? key}) : super(key: key);

  @override
  State<AudioPlaybackScreen> createState() => _AudioPlaybackScreenState();
}

class _AudioPlaybackScreenState extends State<AudioPlaybackScreen>
    with TickerProviderStateMixin {
  // Audio playback state
  bool _isPlaying = false;
  bool _isRepeatMode = false;
  bool _isSaving = false;
  double _playbackSpeed = 1.0;
  double _volume = 0.8;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = const Duration(minutes: 3, seconds: 45);

  // Text and sentence tracking
  String _translatedText = "";
  List<String> _sentences = [];
  int _currentSentenceIndex = 0;

  // Voice settings
  String _selectedVoice = "Hindi Female Voice";
  final List<String> _availableVoices = [
    "Hindi Female Voice",
    "Hindi Male Voice",
    "Tamil Female Voice",
    "Tamil Male Voice",
    "English Female Voice",
    "English Male Voice",
  ];

  // Mock translated text data
  final Map<String, dynamic> _mockTextData = {
    "originalText":
        "Welcome to DocuTranslate Pro. This application helps you translate documents between English, Hindi, and Tamil languages with offline capabilities.",
    "translatedText":
        "डॉक्यूट्रांसलेट प्रो में आपका स्वागत है। यह एप्लिकेशन आपको ऑफ़लाइन क्षमताओं के साथ अंग्रेजी, हिंदी और तमिल भाषाओं के बीच दस्तावेजों का अनुवाद करने में मदद करता है।",
    "targetLanguage": "Hindi",
    "sentences": [
      "डॉक्यूट्रांसलेट प्रो में आपका स्वागत है।",
      "यह एप्लिकेशन आपको ऑफ़लाइन क्षमताओं के साथ अंग्रेजी, हिंदी और तमिल भाषाओं के बीच दस्तावेजों का अनुवाद करने में मदद करता है।"
    ]
  };

  @override
  void initState() {
    super.initState();
    _initializeAudioData();
  }

  void _initializeAudioData() {
    setState(() {
      _translatedText = _mockTextData["translatedText"] as String;
      _sentences = (_mockTextData["sentences"] as List).cast<String>();
      _currentSentenceIndex = 0;
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _startPlayback();
    } else {
      _pausePlayback();
    }

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  void _startPlayback() {
    // Simulate audio playback progression
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_isPlaying && mounted) {
        setState(() {
          _currentPosition = Duration(
            milliseconds: _currentPosition.inMilliseconds + 100,
          );

          // Auto-advance sentences based on time
          final sentenceProgress = _currentPosition.inMilliseconds /
              (_totalDuration.inMilliseconds / _sentences.length);
          _currentSentenceIndex =
              sentenceProgress.floor().clamp(0, _sentences.length - 1);

          // Check if playback is complete
          if (_currentPosition >= _totalDuration) {
            if (_isRepeatMode) {
              _currentPosition = Duration.zero;
              _currentSentenceIndex = 0;
            } else {
              _isPlaying = false;
            }
          }
        });

        if (_isPlaying) {
          _startPlayback();
        }
      }
    });
  }

  void _pausePlayback() {
    // Playback paused - no additional action needed
  }

  void _stopPlayback() {
    setState(() {
      _isPlaying = false;
      _currentPosition = Duration.zero;
      _currentSentenceIndex = 0;
    });
    HapticFeedback.mediumImpact();
  }

  void _previousSentence() {
    setState(() {
      _currentSentenceIndex =
          (_currentSentenceIndex - 1).clamp(0, _sentences.length - 1);
      _currentPosition = Duration(
        milliseconds: (_currentSentenceIndex *
                _totalDuration.inMilliseconds /
                _sentences.length)
            .round(),
      );
    });
    HapticFeedback.selectionClick();
  }

  void _nextSentence() {
    setState(() {
      _currentSentenceIndex =
          (_currentSentenceIndex + 1).clamp(0, _sentences.length - 1);
      _currentPosition = Duration(
        milliseconds: (_currentSentenceIndex *
                _totalDuration.inMilliseconds /
                _sentences.length)
            .round(),
      );
    });
    HapticFeedback.selectionClick();
  }

  void _onSpeedChanged(double speed) {
    setState(() {
      _playbackSpeed = speed;
    });

    // Haptic feedback at 1.0x speed
    if (speed == 1.0) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _onVolumeChanged(double volume) {
    setState(() {
      _volume = volume;
    });
  }

  void _onSeek(Duration position) {
    setState(() {
      _currentPosition = position;
      final sentenceProgress = position.inMilliseconds /
          (_totalDuration.inMilliseconds / _sentences.length);
      _currentSentenceIndex =
          sentenceProgress.floor().clamp(0, _sentences.length - 1);
    });
  }

  void _onVoiceChanged(String voice) {
    setState(() {
      _selectedVoice = voice;
    });
  }

  void _previewVoice() {
    // Simulate voice preview
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Playing preview with $_selectedVoice'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleRepeatMode() {
    setState(() {
      _isRepeatMode = !_isRepeatMode;
    });
    HapticFeedback.selectionClick();
  }

  void _saveAudioFile() async {
    setState(() {
      _isSaving = true;
    });

    // Simulate audio file generation
    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isSaving = false;
    });

    HapticFeedback.heavyImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Audio file saved successfully!'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () {
            // Open file location
          },
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              // Text display
              TextDisplayWidget(
                text: _translatedText,
                currentSentenceIndex: _currentSentenceIndex,
                sentences: _sentences,
              ),

              SizedBox(height: 3.h),

              // Progress bar
              ProgressBarWidget(
                currentPosition: _currentPosition,
                totalDuration: _totalDuration,
                onSeek: _onSeek,
              ),

              SizedBox(height: 3.h),

              // Media controls
              MediaControlsWidget(
                isPlaying: _isPlaying,
                onPlayPause: _togglePlayPause,
                onPrevious: _previousSentence,
                onNext: _nextSentence,
                onStop: _stopPlayback,
                playbackSpeed: _playbackSpeed,
                onSpeedChanged: _onSpeedChanged,
              ),

              SizedBox(height: 3.h),

              // Voice settings
              VoiceSettingsWidget(
                selectedVoice: _selectedVoice,
                availableVoices: _availableVoices,
                onVoiceChanged: _onVoiceChanged,
                volume: _volume,
                onVolumeChanged: _onVolumeChanged,
                onPreviewVoice: _previewVoice,
              ),

              SizedBox(height: 3.h),

              // Audio actions
              AudioActionsWidget(
                isRepeatMode: _isRepeatMode,
                onToggleRepeat: _toggleRepeatMode,
                onSaveAudio: _saveAudioFile,
                isSaving: _isSaving,
                estimatedFileSize: "2.1 MB",
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
      elevation: 4,
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: CustomIconWidget(
          iconName: 'close',
          color: AppTheme.lightTheme.colorScheme.onPrimary,
          size: 24,
        ),
        tooltip: 'Close audio playback',
      ),
      title: Text(
        'Audio Playback',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: AppTheme.lightTheme.colorScheme.onPrimary,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: () {
            Navigator.pushNamed(context, '/translation-results-screen');
          },
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            size: 24,
          ),
          tooltip: 'Back to results',
        ),
      ],
    );
  }
}
