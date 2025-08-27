import 'package:flutter/material.dart';
import '../presentation/translation_results_screen/translation_results_screen.dart';
import '../presentation/document_upload_screen/document_upload_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/audio_playback_screen/audio_playback_screen.dart';
import '../presentation/text_input_screen/text_input_screen.dart';
import '../presentation/language_selection_screen/language_selection_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String translationResults = '/translation-results-screen';
  static const String documentUpload = '/document-upload-screen';
  static const String home = '/home-screen';
  static const String audioPlayback = '/audio-playback-screen';
  static const String textInput = '/text-input-screen';
  static const String languageSelection = '/language-selection-screen';

  static Map<String, WidgetBuilder> routes = {
    // Launch the app at the Home screen
    initial: (context) => const HomeScreen(),
    translationResults: (context) => const TranslationResultsScreen(),
    documentUpload: (context) => const DocumentUploadScreen(),
    home: (context) => const HomeScreen(),
    audioPlayback: (context) => const AudioPlaybackScreen(),
    textInput: (context) => const TextInputScreen(),
    languageSelection: (context) => const LanguageSelectionScreen(),
    // TODO: Add your other routes here
  };
}
