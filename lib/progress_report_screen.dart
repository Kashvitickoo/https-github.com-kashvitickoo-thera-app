import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ProgressReportScreen extends StatefulWidget {
  final String patientName, patientId;
  const ProgressReportScreen({super.key, required this.patientName, required this.patientId});

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? _history;
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReportData();
  }

  Future<void> _fetchReportData() async {
    try {
      final h = await supabase.from('patient_history').select().eq('patient_id', widget.patientId.toString()).maybeSingle();
      final s = await supabase.from('assessments').select().eq('patient_id', widget.patientId.toString()).order('created_at', ascending: false);

      setState(() {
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
    pdf.addPage(pw.Page(build: (c) => pw.Column(children: [
      pw.Text('Report: ${widget.patientName}'), 
      pw.Text('Injuries: ${_history?['previous_injuries'] ?? 'None'}')
    ])));
    await Printing.sharePdf(bytes: await pdf.save(), filename: '${widget.patientName}_Report.pdf');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: const Text('Progress Report', style: TextStyle(color: Color(0xFF2D6A76), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF2D6A76)),
        actions: [
          IconButton(icon: const Icon(Icons.share, color: Colors.blueGrey), onPressed: _exportPDF),
          IconButton(icon: const Icon(Icons.picture_as_pdf, color: Colors.blueGrey), onPressed: _exportPDF),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TERA ORIGINAL TEAL HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF76B0B1), 
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.patientName.toLowerCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 24),

                // HISTORY CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('History Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                      const SizedBox(height: 10),
                      Text("Injuries: ${_history?['previous_injuries'] ?? 'None'}", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text("Conditions: ${_history?['chronic_conditions'] ?? 'None'}", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Text("Session Records", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                const Divider(),

                // DETAILED SESSION LIST
                _sessions.isEmpty 
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No sessions found.")))
                  : Column(children: _sessions.map((s) => _buildDetailedSessionCard(s)).toList()),
              ],
            ),
          ),
    );
  }

  // 🚀 NAYA DETAILED SESSION CARD
  Widget _buildDetailedSessionCard(Map<String, dynamic> session) {
    String date = session['created_at'].toString().split('T')[0];
    
    // Yahan hum database se values nikal rahe hain (agar null hui toh N/A dikhayega)
    String rom = session['rom']?.toString() ?? 'N/A';
    String power = session['muscle_power']?.toString() ?? 'N/A';
    String flexion = session['flexion']?.toString() ?? 'N/A';
    String extension = session['extension']?.toString() ?? 'N/A';
    String notes = session['notes'] ?? 'No extra notes';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.blue.shade50, 
                child: Text(session['pain_level'].toString(), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
              ),
              const SizedBox(width: 12),
              Text('Date: $date', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          
          // Vitlas Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _vitalData('ROM', rom),
              _vitalData('Power', power),
              _vitalData('Flexion', flexion),
              _vitalData('Extension', extension),
            ],
          ),
          
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
            child: Text('Notes: $notes', style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _vitalData(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }
}