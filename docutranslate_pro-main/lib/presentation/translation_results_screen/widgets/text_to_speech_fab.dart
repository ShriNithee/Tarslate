import 'dart:io' if (dart.library.io) 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/app_export.dart';

class TextToSpeechFab extends StatefulWidget {
  final String text;
  final String language;

  const TextToSpeechFab({
    Key? key,
    required this.text,
    required this.language,
  }) : super(key: key);

  @override
  State<TextToSpeechFab> createState() => _TextToSpeechFabState();
}

class _TextToSpeechFabState extends State<TextToSpeechFab>
    with TickerProviderStateMixin {
  bool _isPlaying = false;
  bool _isExpanded = false;
  double _speechSpeed = 1.0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _configureTts();
  }

  @override
  void dispose() {
    _tts.stop();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _configureTts() async {
    await _tts.setLanguage(_mapLanguage(widget.language));
    await _tts.setSpeechRate(_speechSpeed * 0.5); // FlutterTts rate ~0-1
    await _tts.setVolume(1.0);
  }

  String _mapLanguage(String language) {
    switch (language.toLowerCase()) {
      case 'hindi':
        return 'hi-IN';
      case 'tamil':
        return 'ta-IN';
      default:
        return 'en-US';
    }
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _tts.stop();
      setState(() {
        _isPlaying = false;
      });
      _animationController.stop();
      _animationController.reset();
      return;
    }

    await _configureTts();
    _tts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
        _animationController.stop();
        _animationController.reset();
      }
    });

    setState(() {
      _isPlaying = true;
    });
    _animationController.repeat(reverse: true);
    await _tts.speak(widget.text);
  }

  Future<void> _saveMp3() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final wavPath = '${dir.path}/translation_${timestamp}.wav';
      final mp3Path = '${dir.path}/translation_${timestamp}.mp3';

      // 1) Synthesize WAV via Windows SAPI using PowerShell (offline)
      await _synthesizeWithSapiToWav(wavPath, widget.text, _mapLanguage(widget.language), _speechSpeed);

      // 2) Try convert to MP3 if ffmpeg is available
      final converted = await _tryFfmpegConvert(wavPath, mp3Path);

      if (mounted) {
        final savedPath = converted ? mp3Path : wavPath;
        final label = converted ? 'MP3' : 'WAV';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved ${label} to: ${savedPath}'),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                // Best-effort open directory
                final parent = Directory(savedPath).parent.path;
                await Process.run('explorer', [parent]);
              },
              textColor: Colors.white,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to save audio'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _synthesizeWithSapiToWav(String wavPath, String text, String locale, double speed) async {
    // Prepare Base64 text to avoid escaping issues in PowerShell
    final base64Text = base64Encode(utf8.encode(text));
    final rate = ((speed - 1.0) * 2).toStringAsFixed(0);
    
    final script = '''
\$textBytes = [System.Convert]::FromBase64String("$base64Text")
\$text = [System.Text.Encoding]::UTF8.GetString(\$textBytes)
\$voiceLocale = "$locale"
\$rate = $rate

\$spk = New-Object -ComObject SAPI.SpVoice
\$stream = New-Object -ComObject SAPI.SpFileStream
\$format = New-Object -ComObject SAPI.SpAudioFormat
\$format.Type = 22 # 22 = SAFT22kHz16BitMono (compact, intelligible)
\$stream.Format = \$format
\$stream.Open("$wavPath", 3, \$false)
\$spk.AudioOutputStream = \$stream

# Select a voice by locale if available
\$voices = \$spk.GetVoices()
foreach (\$v in \$voices) {
  if (\$v.GetDescription().ToLower().Contains(\$voiceLocale.Split('-')[0])) { \$spk.Voice = \$v; break }
}

\$spk.Rate = \$rate
\$spk.Speak(\$text)
\$stream.Close()
''';
    final tempDir = await getTemporaryDirectory();
    final ps1 = File('${tempDir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.ps1');
    await ps1.writeAsString(script, flush: true);
    await Process.run('powershell', ['-ExecutionPolicy', 'Bypass', '-File', ps1.path]);
  }

  Future<bool> _tryFfmpegConvert(String wavPath, String mp3Path) async {
    try {
      final probe = await Process.run('ffmpeg', ['-version']);
      if (probe.exitCode != 0) return false;
      final res = await Process.run('ffmpeg', ['-y', '-i', wavPath, '-codec:a', 'libmp3lame', mp3Path]);
      return res.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  Widget _buildSpeedControl() {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'speed',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'Speed: ${_speechSpeed.toStringAsFixed(1)}x',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Text(
                '0.5x',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _speechSpeed,
                  min: 0.5,
                  max: 2.0,
                  divisions: 6,
                  onChanged: (value) {
                    setState(() {
                      _speechSpeed = value;
                    });
                  },
                ),
              ),
              Text(
                '2.0x',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_isExpanded) _buildSpeedControl(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isExpanded)
              FloatingActionButton(
                heroTag: "expand_fab",
                onPressed: _toggleExpanded,
                backgroundColor: AppTheme.lightTheme.colorScheme.surface,
                foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
                mini: true,
                child: CustomIconWidget(
                  iconName: 'expand_less',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 5.w,
                ),
              ),
            if (_isExpanded) SizedBox(width: 3.w),
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: FloatingActionButton.extended(
                    heroTag: "main_fab",
                    onPressed: _togglePlayback,
                    backgroundColor: _isPlaying
                        ? AppTheme.lightTheme.colorScheme.error
                        : AppTheme.lightTheme.colorScheme.tertiary,
                    foregroundColor: Colors.white,
                    icon: _isPlaying
                        ? CustomIconWidget(
                            iconName: 'pause',
                            color: Colors.white,
                            size: 6.w,
                          )
                        : CustomIconWidget(
                            iconName: 'play_arrow',
                            color: Colors.white,
                            size: 6.w,
                          ),
                    label: Text(
                      _isPlaying ? 'Pause' : 'Play Audio',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
            if (!_isExpanded) SizedBox(width: 3.w),
            if (!_isExpanded)
              FloatingActionButton(
                heroTag: "settings_fab",
                onPressed: _toggleExpanded,
                backgroundColor: AppTheme.lightTheme.colorScheme.surface,
                foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
                mini: true,
                child: CustomIconWidget(
                  iconName: 'settings',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 5.w,
                ),
              ),
            if (_isExpanded) SizedBox(width: 3.w),
            if (_isExpanded)
              FloatingActionButton(
                heroTag: "download_fab",
                onPressed: _saveMp3,
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: Colors.white,
                mini: true,
                child: CustomIconWidget(
                  iconName: 'download',
                  color: Colors.white,
                  size: 5.w,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
