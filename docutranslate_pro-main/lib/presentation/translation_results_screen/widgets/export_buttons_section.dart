import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:universal_html/html.dart' as html;
import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as pww;
import 'package:archive/archive_io.dart';

import '../../../core/app_export.dart';

class ExportButtonsSection extends StatefulWidget {
  final String translatedText;
  final String originalText;
  final String sourceLanguage;
  final String targetLanguage;

  const ExportButtonsSection({
    Key? key,
    required this.translatedText,
    required this.originalText,
    required this.sourceLanguage,
    required this.targetLanguage,
  }) : super(key: key);

  @override
  State<ExportButtonsSection> createState() => _ExportButtonsSectionState();
}

class _ExportButtonsSectionState extends State<ExportButtonsSection> {
  Map<String, bool> _exportingStatus = {
    'pdf': false,
    'word': false,
    'text': false,
    'audio': false,
    'copy': false,
  };

  Future<void> _exportFile(String type) async {
    setState(() {
      _exportingStatus[type] = true;
    });

    try {
      // Copy to clipboard (no file generation)
      if (type == 'copy') {
        await Clipboard.setData(ClipboardData(text: widget.translatedText));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Copied to clipboard'),
              backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
            ),
          );
        }
        return;
      }

      String content = _generateContent(type);
      String filename = _generateFilename(type);

      await _downloadFile(content, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$type file exported successfully'),
            backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export $type file'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _exportingStatus[type] = false;
        });
      }
    }
  }

  String _generateContent(String type) {
    String timestamp = DateTime.now().toString().split('.')[0];

    switch (type) {
      case 'pdf':
        return '''Tarslate - Translation Report
Generated: $timestamp

Source Language: ${widget.sourceLanguage}
Target Language: ${widget.targetLanguage}

ORIGINAL TEXT:
${widget.originalText}

TRANSLATED TEXT:
${widget.translatedText}

---
Translated with Tarslate
Offline Document Translation Solution''';
      case 'word':
        // DOCX will be generated via minimal OPC packaging; content still plain text
        return widget.translatedText;

      case 'text':
        return widget.translatedText;

      case 'audio':
        return 'Audio file generation initiated for: ${widget.translatedText}';

      default:
        return widget.translatedText;
    }
  }

  String _generateFilename(String type) {
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    switch (type) {
      case 'pdf':
        return 'translation_$timestamp.pdf';
      case 'word':
        return 'translation_$timestamp.docx';
      case 'text':
        return 'translation_$timestamp.txt';
      case 'audio':
        return 'translation_$timestamp.mp3';
      default:
        return 'translation_$timestamp.txt';
    }
  }

  Future<void> _downloadFile(String content, String filename) async {
    if (kIsWeb) {
      Uint8List bytes;
      if (filename.endsWith('.pdf')) {
        bytes = await _buildPdfBytes(content);
      } else if (filename.endsWith('.docx')) {
        bytes = await _buildDocxBytes(content);
      } else {
        bytes = Uint8List.fromList(utf8.encode(content));
      }
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');
      if (filename.endsWith('.pdf')) {
        final bytes = await _buildPdfBytes(content);
        await file.writeAsBytes(bytes, flush: true);
      } else if (filename.endsWith('.docx')) {
        final bytes = await _buildDocxBytes(content);
        await file.writeAsBytes(bytes, flush: true);
      } else {
        await file.writeAsString(content);
      }
    }
  }

  Future<Uint8List> _buildPdfBytes(String content) async {
    final doc = pww.Document();
    doc.addPage(
      pww.MultiPage(
        pageTheme: pww.PageTheme(
          margin: const pww.EdgeInsets.all(24),
        ),
        build: (context) => [
          pww.Text('Tarslate - Translation', style: pww.TextStyle(fontSize: 20, fontWeight: pww.FontWeight.bold)),
          pww.SizedBox(height: 12),
          pww.Text('Source: ${widget.sourceLanguage}    Target: ${widget.targetLanguage}', style: const pww.TextStyle(fontSize: 12)),
          pww.SizedBox(height: 16),
          pww.Text('Original:', style: pww.TextStyle(fontSize: 14, fontWeight: pww.FontWeight.bold)),
          pww.SizedBox(height: 6),
          pww.Text(widget.originalText, style: const pww.TextStyle(fontSize: 12)),
          pww.SizedBox(height: 16),
          pww.Text('Translated:', style: pww.TextStyle(fontSize: 14, fontWeight: pww.FontWeight.bold)),
          pww.SizedBox(height: 6),
          pww.Text(widget.translatedText, style: const pww.TextStyle(fontSize: 12)),
        ],
      ),
    );
    return Uint8List.fromList(await doc.save());
  }

  Future<Uint8List> _buildDocxBytes(String content) async {
    // Minimal DOCX (OpenXML) with plain text in document.xml
    final archive = Archive();
    String documentXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">\n'
        '<w:body>\n'
        '<w:p><w:r><w:t>DocuTranslate Pro - Translation</w:t></w:r></w:p>\n'
        '<w:p><w:r><w:t>${_xmlEscape('Source: ${widget.sourceLanguage}    Target: ${widget.targetLanguage}')}</w:t></w:r></w:p>\n'
        '<w:p><w:r><w:t>Original:</w:t></w:r></w:p>\n'
        '<w:p><w:r><w:t>${_xmlEscape(widget.originalText)}</w:t></w:r></w:p>\n'
        '<w:p><w:r><w:t>Translated:</w:t></w:r></w:p>\n'
        '<w:p><w:r><w:t>${_xmlEscape(widget.translatedText)}</w:t></w:r></w:p>\n'
        '</w:body></w:document>';

    // Required parts for a minimal DOCX package
    final files = <String, List<int>>{
      '[Content_Types].xml': utf8.encode(
          '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
          ' <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\n'
          ' <Default Extension="xml" ContentType="application/xml"/>\n'
          ' <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>\n'
          '</Types>'),
      '_rels/.rels': utf8.encode(
          '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
          ' <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>\n'
          '</Relationships>'),
      'word/_rels/document.xml.rels': utf8.encode(
          '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>'),
      'word/document.xml': utf8.encode(documentXml),
    };
    for (final entry in files.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }
    final encoder = ZipEncoder();
    final data = encoder.encode(archive)!;
    return Uint8List.fromList(data);
  }

  String _xmlEscape(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  Widget _buildExportButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required String type,
    required Color color,
  }) {
    bool isExporting = _exportingStatus[type] ?? false;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      child: ElevatedButton(
        onPressed: isExporting ? null : () => _exportFile(type),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.5.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: isExporting
                  ? SizedBox(
                      width: 6.w,
                      height: 6.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(icon, color: Colors.white, size: 6.w),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isExporting ? 'Exporting...' : title,
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: Colors.white.withValues(alpha: 0.7),
              size: 4.w,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Export Options',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Save your translation in different formats',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),
          _buildExportButton(
            title: 'Save as PDF',
            subtitle: 'Portable document format',
            icon: Icons.picture_as_pdf,
            type: 'pdf',
            color: Colors.red.shade600,
          ),
          _buildExportButton(
            title: 'Save as Word',
            subtitle: 'Microsoft Word document',
            icon: Icons.description,
            type: 'word',
            color: Colors.blue.shade600,
          ),
          _buildExportButton(
            title: 'Save as Text',
            subtitle: 'Plain text file',
            icon: Icons.text_snippet,
            type: 'text',
            color: Colors.grey.shade600,
          ),
          _buildExportButton(
            title: 'Copy to Clipboard',
            subtitle: 'Copy translated text',
            icon: Icons.copy,
            type: 'copy',
            color: Colors.teal.shade600,
          ),
          _buildExportButton(
            title: 'Generate Audio',
            subtitle: 'Text-to-speech MP3 file',
            icon: Icons.audiotrack,
            type: 'audio',
            color: Colors.green.shade600,
          ),
        ],
      ),
    );
  }
}