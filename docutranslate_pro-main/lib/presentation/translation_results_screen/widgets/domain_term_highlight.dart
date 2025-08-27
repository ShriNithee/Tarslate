import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class DomainTermHighlight extends StatelessWidget {
  final String text;
  final Map<String, Map<String, dynamic>> domainTerms;
  final Function(String term, String definition, String domain) onTermTap;

  const DomainTermHighlight({
    Key? key,
    required this.text,
    required this.domainTerms,
    required this.onTermTap,
  }) : super(key: key);

  Color _getDomainColor(String domain) {
    switch (domain.toLowerCase()) {
      case 'legal':
        return Colors.blue;
      case 'medical':
        return Colors.green;
      case 'education':
        return Colors.orange;
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  List<TextSpan> _buildHighlightedText() {
    List<TextSpan> spans = [];
    String remainingText = text;
    int currentIndex = 0;

    while (currentIndex < text.length) {
      String? foundTerm;
      int foundIndex = text.length;
      Map<String, dynamic>? termData;

      // Find the earliest domain term in the remaining text
      for (String term in domainTerms.keys) {
        int index = remainingText
            .toLowerCase()
            .indexOf(term.toLowerCase(), currentIndex);
        if (index != -1 && index < foundIndex) {
          foundIndex = index;
          foundTerm = term;
          termData = domainTerms[term];
        }
      }

      if (foundTerm != null && termData != null) {
        // Add text before the term
        if (foundIndex > currentIndex) {
          spans.add(TextSpan(
            text: text.substring(currentIndex, foundIndex),
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              height: 1.6,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ));
        }

        // Add the highlighted term with underline, and desktop hover tooltip via WidgetSpan
        final String termText = text.substring(foundIndex, foundIndex + foundTerm.length);
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Tooltip(
              message: '${termText} • ${termData['domain'].toString().toUpperCase()}\n${termData['definition']}',
              waitDuration: const Duration(milliseconds: 400),
              child: GestureDetector(
                onTap: () => onTermTap(
                  foundTerm!,
                  termData!['definition'],
                  termData['domain'],
                ),
                child: Text(
                  termText,
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    color: _getDomainColor(termData['domain']),
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: _getDomainColor(termData['domain']),
                  ),
                ),
              ),
            ),
          ),
        ));

        currentIndex = foundIndex + foundTerm.length;
      } else {
        // Add remaining text
        spans.add(TextSpan(
          text: text.substring(currentIndex),
          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
            height: 1.6,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ));
        break;
      }
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: _buildHighlightedText(),
      ),
    );
  }
}