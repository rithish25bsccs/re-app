import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/project_models.dart';
import '../models/social_models.dart';

class PdfReportService {
  static Future<void> exportDailyReport({
    required Project project,
    required DailyReport report,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'SiteSupervisor - Daily Progress Report',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(report.dateKey),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Project: ${project.name}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Location: ${project.location.isEmpty ? "Not recorded" : project.location}'),
          pw.Text('Supervisor: ${report.supervisorName}'),
          pw.Divider(),
          pw.SizedBox(height: 8),
          pw.Text('Task Summary', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Bullet(text: 'Completed Tasks: ${report.completedTasksCount}'),
          pw.Bullet(text: 'Ongoing Tasks: ${report.ongoingTasksCount}'),
          pw.Bullet(text: 'Pending Tasks: ${report.pendingTasksCount}'),
          pw.SizedBox(height: 8),
          pw.Text('Workforce Attendance', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text('Present Workers: ${report.presentWorkersCount}'),
          pw.SizedBox(height: 8),
          pw.Text('Materials Consumed', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text(report.materialsSummary),
          pw.SizedBox(height: 8),
          pw.Text('Issues & Delays', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text(report.issuesAndDelays),
          pw.SizedBox(height: 8),
          pw.Text('Supervisor Remarks', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text(report.remarks.isEmpty ? 'None' : report.remarks),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
