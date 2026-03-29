import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/project.dart';

String _getFullText(Project project) {
  return project.chapters.map((ch) => '${ch.title}\n\n${ch.content}').join('\n\n---\n\n');
}

String _sanitizeFilename(String title) {
  return title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
}

Future<void> exportTXT(Project project) async {
  final header = '${project.title}\nGenre: ${project.genre}\n\n${'=' * 40}\n\n';
  final content = header + _getFullText(project);
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${_sanitizeFilename(project.title)}.txt');
  await file.writeAsString(content);
  await Share.shareXFiles([XFile(file.path)]);
}

Future<void> exportPDF(Project project) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (pw.Context context) {
        final widgets = <pw.Widget>[];

        // Title
        widgets.add(
          pw.Center(
            child: pw.Text(
              project.title,
              style: pw.TextStyle(
                fontSize: 28,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        );
        widgets.add(pw.SizedBox(height: 8));

        // Genre
        widgets.add(
          pw.Center(
            child: pw.Text(
              'Genre: ${project.genre}',
              style: pw.TextStyle(
                fontSize: 14,
                fontStyle: pw.FontStyle.italic,
                color: PdfColors.grey600,
              ),
            ),
          ),
        );
        widgets.add(pw.SizedBox(height: 20));

        // Separator
        widgets.add(pw.Divider(color: PdfColors.grey300));
        widgets.add(pw.SizedBox(height: 20));

        // Chapters
        for (final chapter in project.chapters) {
          widgets.add(
            pw.Text(
              chapter.title,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 10));

          final paragraphs = chapter.content.split('\n\n');
          for (final para in paragraphs) {
            if (para.trim().isNotEmpty) {
              widgets.add(
                pw.Paragraph(
                  text: para.trim(),
                  style: const pw.TextStyle(fontSize: 12, lineSpacing: 4),
                ),
              );
            }
          }
          widgets.add(pw.SizedBox(height: 16));
        }

        return widgets;
      },
    ),
  );

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${_sanitizeFilename(project.title)}.pdf');
  await file.writeAsBytes(await pdf.save());
  await Share.shareXFiles([XFile(file.path)]);
}
