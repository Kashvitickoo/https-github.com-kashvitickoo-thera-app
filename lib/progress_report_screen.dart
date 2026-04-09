import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class ProgressReportScreen extends StatefulWidget {
  final String patientName, patientId;
  const ProgressReportScreen({
    super.key,
    required this.patientName,
    required this.patientId,
  });

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? _history;
  Map<String, dynamic>? _patientData;
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReportData();
  }

  Future<void> _fetchReportData() async {
    try {
      final patient = await supabase
          .from('patients')
          .select()
          .eq('id', widget.patientId)
          .maybeSingle();

      final h = await supabase
          .from('patient_history')
          .select()
          .eq('patient_id', widget.patientId)
          .maybeSingle();

      final s = await supabase
          .from('assessments')
          .select()
          .eq('patient_id', widget.patientId)
          .order('created_at', ascending: false);

      setState(() {
        _patientData = patient;
        _history = h;
        _sessions = List<Map<String, dynamic>>.from(s);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Fetch Error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _exportPDF() async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(now);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(35),
        header: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [PdfColors.teal, PdfColors.cyan],
                    begin: const pw.Alignment(0, 0),
                    end: const pw.Alignment(1, 0),
                  ),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'YOUR THERAPIST',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'OCCUPATIONAL THERAPY PROGRESS REPORT',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Patient Assessment & Clinical Record',
                      style: pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Report Generated: $formattedDate',
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                  pw.Text(
                    'Page ${context.pageNumber} of ${context.pagesCount}',
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                '⚕️ CONFIDENTIAL MEDICAL DOCUMENT - For Authorized Personnel Only',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.red),
                textAlign: pw.TextAlign.center,
              ),
            ],
          );
        },
        build: (pw.Context context) {
          return [
            // Patient Information Section
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(width: 5, color: PdfColors.teal),
                ),
                color: PdfColors.teal50,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '👤 PATIENT INFORMATION',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.teal,
                    ),
                  ),
                  pw.SizedBox(height: 14),
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _pdfDetailRow('Patient Name', widget.patientName.toUpperCase()),
                            pw.SizedBox(height: 8),
                            _pdfDetailRow('Registration No.', _patientData?['registration_no']?.toString() ?? 'N/A'),
                            pw.SizedBox(height: 8),
                            _pdfDetailRow('Age', '${_patientData?['age'] ?? 'N/A'} years'),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 20),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _pdfDetailRow('Gender', _patientData?['gender']?.toString() ?? 'N/A'),
                            pw.SizedBox(height: 8),
                            _pdfDetailRow('Contact No.', _patientData?['contact_number']?.toString() ?? 'N/A'),
                            pw.SizedBox(height: 8),
                            _pdfDetailRow('Status', _patientData?['status']?.toString() ?? 'N/A'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Medical History Section
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  left: pw.BorderSide(width: 5, color: PdfColors.blue),
                ),
                color: PdfColors.blue50,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '📋 MEDICAL HISTORY & ASSESSMENT',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue,
                    ),
                  ),
                  pw.SizedBox(height: 14),
                  _pdfDetailRow('Injury Type', _patientData?['injury_type']?.toString() ?? 'N/A'),
                  pw.SizedBox(height: 8),
                  _pdfDetailRow('Dominant Hand', _patientData?['dominant_hand']?.toString() ?? 'N/A'),
                  pw.SizedBox(height: 8),
                  _pdfDetailRow('Previous Injuries', _history?['previous_injuries']?.toString() ?? 'None Reported'),
                  pw.SizedBox(height: 8),
                  _pdfDetailRow('Chronic Conditions', _history?['chronic_conditions']?.toString() ?? 'None Reported'),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Treatment Sessions
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '📊 TREATMENT SESSIONS & CLINICAL ASSESSMENT',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey900,
                  ),
                ),
                pw.SizedBox(height: 14),
                if (_sessions.isEmpty)
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                    ),
                    child: pw.Text(
                      'No treatment sessions recorded yet.',
                      style: pw.TextStyle(color: PdfColors.grey700, fontSize: 11),
                      textAlign: pw.TextAlign.center,
                    ),
                  )
                else
                  pw.Column(
                    children: _sessions
                        .asMap()
                        .entries
                        .map((entry) {
                          final index = entry.key + 1;
                          final session = entry.value;
                          final date = session['created_at']?.toString().split('T')[0] ?? 'N/A';

                          return pw.Container(
                            margin: const pw.EdgeInsets.only(bottom: 14),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: PdfColors.grey300, width: 1),
                              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                            ),
                            child: pw.Column(
                              children: [
                                pw.Container(
                                  width: double.infinity,
                                  padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                  decoration: pw.BoxDecoration(
                                    color: PdfColors.grey100,
                                    borderRadius: const pw.BorderRadius.only(
                                      topLeft: pw.Radius.circular(8),
                                      topRight: pw.Radius.circular(8),
                                    ),
                                  ),
                                  child: pw.Row(
                                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text(
                                        'Session #$index',
                                        style: pw.TextStyle(
                                          fontSize: 11,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.grey900,
                                        ),
                                      ),
                                      pw.Text(
                                        date,
                                        style: pw.TextStyle(
                                          fontSize: 10,
                                          color: PdfColors.grey700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(12),
                                  child: pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Table(
                                        border: pw.TableBorder.all(
                                          color: PdfColors.grey300,
                                          width: 0.5,
                                        ),
                                        columnWidths: {
                                          0: const pw.FlexColumnWidth(1),
                                          1: const pw.FlexColumnWidth(1),
                                          2: const pw.FlexColumnWidth(1),
                                          3: const pw.FlexColumnWidth(1),
                                        },
                                        children: [
                                          pw.TableRow(
                                            decoration: pw.BoxDecoration(color: PdfColors.teal50),
                                            children: [
                                              _pdfTableCell('Pain Level', bold: true),
                                              _pdfTableCell('ROM (°)', bold: true),
                                              _pdfTableCell('Muscle Power', bold: true),
                                              _pdfTableCell('Flexibility', bold: true),
                                            ],
                                          ),
                                          pw.TableRow(
                                            children: [
                                              _pdfTableCell('${session['pain_level']?.toString() ?? 'N/A'}/10'),
                                              _pdfTableCell('${session['rom']?.toString() ?? 'N/A'}°'),
                                              _pdfTableCell(session['muscle_power']?.toString() ?? 'N/A'),
                                              _pdfTableCell('${session['flexion']?.toString() ?? 'N/A'}°'),
                                            ],
                                          ),
                                        ],
                                      ),
                                      pw.SizedBox(height: 10),
                                      pw.Text(
                                        'Clinical Notes:',
                                        style: pw.TextStyle(
                                          fontSize: 10,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.grey900,
                                        ),
                                      ),
                                      pw.SizedBox(height: 6),
                                      pw.Text(
                                        session['notes']?.toString() ?? 'No additional notes',
                                        style: pw.TextStyle(
                                          fontSize: 10,
                                          color: PdfColors.grey800,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        })
                        .toList(),
                  ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: '${widget.patientName}_Report_${DateFormat('ddMMMyyyy').format(now)}.pdf',
    );
  }

  pw.Widget _pdfDetailRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 100,
          child: pw.Text(
            '$label:',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
              color: PdfColors.grey900,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey800,
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _pdfTableCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: bold ? PdfColors.grey900 : PdfColors.grey800,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F8),
      appBar: AppBar(
        title: const Text(
          'Progress Report',
          style: TextStyle(
            color: Color(0xFF2D6A76),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(0xFF2D6A76)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 28),
            onPressed: _exportPDF,
            tooltip: 'Download PDF Report',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF5ABCB9),
                          Color(0xFF2D8F8A),
                          Color(0xFF1B6B64),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF5ABCB9).withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text(
                              '📋 ',
                              style: TextStyle(fontSize: 24),
                            ),
                            Expanded(
                              child: Text(
                                'Progress Report',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.patientName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Reg. #${_patientData?['registration_no'] ?? 'N/A'} • ${_patientData?['status'] ?? 'N/A'}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildInfoCard(
                    title: '👤 Patient Information',
                    color: const Color(0xFF5ABCB9),
                    children: [
                      _buildInfoRow('Age', '${_patientData?['age'] ?? 'N/A'} years'),
                      _buildDivider(),
                      _buildInfoRow('Gender', _patientData?['gender']?.toString() ?? 'N/A'),
                      _buildDivider(),
                      _buildInfoRow('Contact', _patientData?['contact_number']?.toString() ?? 'N/A'),
                      _buildDivider(),
                      _buildInfoRow('Current Status', _patientData?['status']?.toString() ?? 'N/A'),
                    ],
                  ),
                  const SizedBox(height: 18),

                  _buildInfoCard(
                    title: '⚕️ Medical History',
                    color: const Color(0xFF6C63FF),
                    children: [
                      _buildInfoRow('Injury Type', _patientData?['injury_type']?.toString() ?? 'N/A'),
                      _buildDivider(),
                      _buildInfoRow('Dominant Hand', _patientData?['dominant_hand']?.toString() ?? 'N/A'),
                      _buildDivider(),
                      _buildInfoRow('Previous Injuries', _history?['previous_injuries']?.toString() ?? 'None'),
                      _buildDivider(),
                      _buildInfoRow('Chronic Conditions', _history?['chronic_conditions']?.toString() ?? 'None'),
                    ],
                  ),
                  const SizedBox(height: 28),

                  Row(
                    children: [
                      const Text(
                        '🏥 Treatment Sessions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D6A76),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5ABCB9).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_sessions.length} Sessions',
                          style: const TextStyle(
                            color: Color(0xFF5ABCB9),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  _sessions.isEmpty
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.05),
                            ),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.inbox_outlined, size: 72, color: Colors.black12),
                              SizedBox(height: 16),
                              Text(
                                'No Sessions Recorded',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Add treatment sessions to view progress data',
                                style: TextStyle(
                                  color: Colors.black38,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: _sessions
                              .asMap()
                              .entries
                              .map((entry) {
                                final index = entry.key + 1;
                                final session = entry.value;
                                return _buildSessionCard(session, index);
                              })
                              .toList(),
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(width: 5, color: color),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF5ABCB9),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        height: 1,
        color: Colors.black.withValues(alpha: 0.05),
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session, int index) {
    final date = session['created_at']?.toString().split('T')[0] ?? 'N/A';
    final rom = session['rom']?.toString() ?? 'N/A';
    final power = session['muscle_power']?.toString() ?? 'N/A';
    final flexion = session['flexion']?.toString() ?? 'N/A';
    final extension = session['extension']?.toString() ?? 'N/A';
    final painLevel = session['pain_level']?.toString() ?? 'N/A';
    final notes = session['notes']?.toString() ?? 'No notes';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF5ABCB9).withValues(alpha: 0.1),
                  const Color(0xFF6C63FF).withValues(alpha: 0.1),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Session #$index',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D6A76),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5ABCB9).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Completed ✓',
                    style: TextStyle(
                      color: Color(0xFF5ABCB9),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF6B6B).withValues(alpha: 0.15),
                        const Color(0xFFFF9999).withValues(alpha: 0.15),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: Color(0xFFFF6B6B), size: 22),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pain Level',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$painLevel / 10',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6B6B),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: painLevel.compareTo('5') >= 0
                              ? Colors.red.withValues(alpha: 0.2)
                              : Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          painLevel.compareTo('5') >= 0 ? '⚠️ High' : '✅ Good',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: painLevel.compareTo('5') >= 0
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  '📊 Assessment Metrics',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D6A76),
                  ),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    _buildMetricTile('📐 ROM', '$rom°', const Color(0xFF5ABCB9)),
                    _buildMetricTile('💪 Muscle Power', power, const Color(0xFF6C63FF)),
                    _buildMetricTile('🔄 Flexion', '$flexion°', const Color(0xFFFF9800)),
                    _buildMetricTile('↗️ Extension', '$extension°', const Color(0xFF26C6DA)),
                  ],
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F7F7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF5ABCB9).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📝 Clinical Notes',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D6A76),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notes,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}