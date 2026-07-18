import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/models/project_model.dart';
import 'date_helper.dart';

class PdfGenerator {
  PdfGenerator._();

  static Future<Uint8List> generateProjectReport(ProjectModel project) async {
    final pdf = pw.Document();

    final fontHeadline = await PdfGoogleFonts.interBold();
    final fontBody = await PdfGoogleFonts.interRegular();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'GOVERNMENT INFRASTRUCTURE DIRECTORATE',
                        style: pw.TextStyle(
                          font: fontHeadline,
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Official Progress Report',
                        style: pw.TextStyle(
                          font: fontHeadline,
                          fontSize: 18,
                          color: PdfColors.blueGrey900,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Report Date: ${DateHelper.formatShortDate(DateTime.now())}',
                        style: pw.TextStyle(font: fontBody, fontSize: 10),
                      ),
                      pw.Text(
                        'Project ID: ${project.id}',
                        style: pw.TextStyle(font: fontHeadline, fontSize: 10, color: PdfColors.amber800),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(thickness: 2, color: PdfColors.blueGrey900),
              pw.SizedBox(height: 16),

              // Project General Specifications
              pw.Text(
                '1. GENERAL SPECIFICATIONS',
                style: pw.TextStyle(font: fontHeadline, fontSize: 12, color: PdfColors.blueGrey900),
              ),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                children: [
                  _buildTableRow(fontHeadline, fontBody, 'Project Name', project.name),
                  _buildTableRow(fontHeadline, fontBody, 'Executing Authority', project.authority),
                  _buildTableRow(fontHeadline, fontBody, 'Primary Contractor', project.contractor),
                  _buildTableRow(fontHeadline, fontBody, 'Target District', project.district),
                  _buildTableRow(fontHeadline, fontBody, 'Allocated Budget', '\$${project.budget.toStringAsFixed(2)} Million'),
                  _buildTableRow(fontHeadline, fontBody, 'Road Length', '${project.roadLength} kilometers'),
                  _buildTableRow(fontHeadline, fontBody, 'Operational Status', project.status.displayName.toUpperCase()),
                  _buildTableRow(fontHeadline, fontBody, 'Current Completion', '${project.completionPercentage.toStringAsFixed(1)}%'),
                  _buildTableRow(fontHeadline, fontBody, 'Project Schedule', '${DateHelper.formatShortDate(project.startDate)} - ${DateHelper.formatShortDate(project.endDate)}'),
                  if (project.delayDays > 0)
                    _buildTableRow(fontHeadline, fontBody, 'Reported Delay', '${project.delayDays} Days'),
                ],
              ),
              pw.SizedBox(height: 20),

              // Construction Stages
              pw.Text(
                '2. CONSTRUCTION STAGES MONITORING',
                style: pw.TextStyle(font: fontHeadline, fontSize: 12, color: PdfColors.blueGrey900),
              ),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1.5),
                  2: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Stage Name', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Progress', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Status', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                    ],
                  ),
                  ...project.stages.map((s) {
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(s.name, style: pw.TextStyle(font: fontBody, fontSize: 10)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text('${s.progress.toStringAsFixed(1)}%', style: pw.TextStyle(font: fontBody, fontSize: 10)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(s.isCompleted ? 'COMPLETED' : 'IN PROGRESS', style: pw.TextStyle(font: fontHeadline, fontSize: 9, color: s.isCompleted ? PdfColors.green700 : PdfColors.amber800)),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 20),

              // Materials Inventory
              pw.Text(
                '3. MATERIALS & LOGISTICS INVENTORY',
                style: pw.TextStyle(font: fontHeadline, fontSize: 12, color: PdfColors.blueGrey900),
              ),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(1.5),
                  2: const pw.FlexColumnWidth(3),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Material Item', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Quantity', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('Primary Usage Area', style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                      ),
                    ],
                  ),
                  ...project.materials.map((m) {
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(m.name, style: pw.TextStyle(font: fontHeadline, fontSize: 10)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(m.quantity, style: pw.TextStyle(font: fontBody, fontSize: 10)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(m.usage, style: pw.TextStyle(font: fontBody, fontSize: 10)),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 20),

              // Signatures
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey600, width: 1)))),
                      pw.SizedBox(height: 4),
                      pw.Text('Authorized Project Engineer', style: pw.TextStyle(font: fontBody, fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey600, width: 1)))),
                      pw.SizedBox(height: 4),
                      pw.Text('Monitoring Officer Signature', style: pw.TextStyle(font: fontBody, fontSize: 9)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.TableRow _buildTableRow(
      pw.Font labelFont, pw.Font valFont, String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(label, style: pw.TextStyle(font: labelFont, fontSize: 10)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value, style: pw.TextStyle(font: valFont, fontSize: 10)),
        ),
      ],
    );
  }
}
