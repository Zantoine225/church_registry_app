import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/convert_model.dart';

class ExportService {
  static Future<void> exportPdf(List<ConvertModel> list) async {
    final pdf = pw.Document();

    final headers = [
      'Nom',
      'Prénom',
      'Téléphone',
      'Lieu',
      'Statut',
      'Tribu',
      'Genre',
      'Enfant',
      'Provenance',
      'Responsable',
      'Enregistré par',
      'Date',
    ];
    final data = list
        .map(
          (c) => [
            c.lastName,
            c.firstName,
            c.phone,
            c.location,
            c.status,
            c.tribu ?? 'N/A',
            c.genre ?? 'N/A',
            c.isEnfant ? 'Oui' : 'Non',
            c.provenance,
            c.responsibleName,
            c.recordedBy,
            c.recordedAt.toIso8601String(),
          ],
        )
        .toList();

    pdf.addPage(
      pw.MultiPage(
        build: (ctx) {
          return [
            pw.Header(level: 0, child: pw.Text('Liste des nouveaux convertis')),
            pw.Table.fromTextArray(headers: headers, data: data),
          ];
        },
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'converts.pdf',
    );
  }

  static Future<void> exportCsv(List<ConvertModel> list) async {
    final rows = <List<dynamic>>[];
    rows.add([
      'Nom',
      'Prénom',
      'Téléphone',
      'Lieu',
      'Statut',
      'Tribu',
      'Genre',
      'Enfant',
      'Provenance',
      'Responsable',
      'Enregistré par',
      'Date',
    ]);
    for (final c in list) {
      rows.add([
        c.lastName,
        c.firstName,
        c.phone,
        c.location,
        c.status,
        c.tribu ?? 'N/A',
        c.genre ?? 'N/A',
        c.isEnfant ? 'Oui' : 'Non',
        c.provenance,
        c.responsibleName,
        c.recordedBy,
        c.recordedAt.toIso8601String(),
      ]);
    }
    final csvString = const ListToCsvConverter().convert(rows);
    final bytes = Uint8List.fromList(utf8.encode(csvString));
    await Printing.sharePdf(bytes: bytes, filename: 'converts.csv');
  }
}
