import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TreatmentSessionScreen extends StatefulWidget {
  final String patientName, patientId;
  const TreatmentSessionScreen({super.key, required this.patientName, required this.patientId});
  @override
  State<TreatmentSessionScreen> createState() => _TreatmentSessionScreenState();
}

class _TreatmentSessionScreenState extends State<TreatmentSessionScreen> {
  final supabase = Supabase.instance.client;
  String _sessionNo = '1';
  String? _organ = 'Shoulder'; 
  String? _side;
  
  final Map<String, String?> _rom = {};
  final Map<String, String?> _mp = {};
  final Map<String, String?> _handFunc = {};
  final _notesCtrl = TextEditingController();
  final _painCtrl = TextEditingController();

  final List<String> romOptions = ['Normal', '0-30°', '30-60°', '60-90°', '90-135°', 'Full'];
  final List<String> mpOptions = ['Normal (5/5)', '0-2', '2-3', '3-4', '4-5'];
  final List<String> handOptions = ['Good', 'Fair', 'Poor', 'Present (+)', 'Absent (-)'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE0F2FE), Color(0xFFF1F5F9)])),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withOpacity(0.9), elevation: 0,
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('YOUR THERAPIST', style: TextStyle(color: Color(0xFF2D6A76), fontWeight: FontWeight.w900, fontSize: 16)),
            Text('Dr. Yogita Shengde', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ]),
          iconTheme: const IconThemeData(color: Color(0xFF2D6A76)),
          actions: [
            Padding(padding: const EdgeInsets.all(8.0), child: ElevatedButton.icon(onPressed: _saveSession, icon: const Icon(Icons.save, size: 18, color: Colors.white), label: const Text('Save Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF08A5D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))))),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildCard('📅 Session Setup', Colors.blue, [
                Row(children: [Expanded(child: _buildModernDropdown('Affected Organ', ['Shoulder', 'Elbow', 'Wrist', 'Hand'], _organ, (v) => setState(() { _organ = v; _rom.clear(); _mp.clear(); }))), const SizedBox(width: 16), Expanded(child: _buildModernDropdown('Affected Side', ['Left', 'Right', 'Bilateral'], _side, (v) => setState(() => _side = v)))]),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: _buildModernDropdown('Session No.', ['1', '2', '3', '4', '5'], _sessionNo, (v) => setState(() => _sessionNo = v!))), const SizedBox(width: 16), Expanded(child: _buildTextField('Pain Scale (0-10)', _painCtrl))]),
              ]),
              _buildCard('📏 Range of Motion (ROM)', Colors.teal, _getRomFields()),
              _buildCard('⚡ Muscle Power (MP)', Colors.orange, _getMpFields()),
              _buildCard('🖐️ Hand Function', Colors.purple, [
                _buildRowItem('Gross Grasp', handOptions, 'Gross Grasp', _handFunc),
                _buildRowItem('Grip', handOptions, 'Grip', _handFunc),
                _buildRowItem('Pinch', handOptions, 'Pinch', _handFunc),
                _buildRowItem('Opposition', handOptions, 'Opposition', _handFunc),
                _buildRowItem('Release', handOptions, 'Release', _handFunc),
              ]),
              _buildCard('📝 Clinical Notes', Colors.red, [
                _buildTextField('Detailed Session Notes & Sensory Exam', _notesCtrl, maxLines: 4),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _getRomFields() {
    List<String> fields = [];
    if (_organ == 'Shoulder') {
      fields = ['Flexion', 'Extension', 'Abduction', 'Internal Rotation', 'External Rotation'];
    } else if (_organ == 'Elbow') fields = ['Flexion', 'Extension', 'Pronation', 'Supination'];
    else if (_organ == 'Wrist') fields = ['Flexion', 'Extension', 'Ulnar Deviation', 'Radial Deviation'];
    if (fields.isEmpty) return [const Text('Select specific organ for ROM', style: TextStyle(color: Colors.grey))];
    return fields.map((f) => _buildRowItem(f, romOptions, f, _rom)).toList();
  }

  List<Widget> _getMpFields() {
    List<String> fields = [];
    if (_organ == 'Shoulder') {
      fields = ['Deltoid', 'Supraspinatus', 'Infraspinatus', 'Biceps', 'Triceps'];
    } else if (_organ == 'Elbow') fields = ['Biceps', 'Triceps', 'Supinator', 'Pronator'];
    else if (_organ == 'Wrist' || _organ == 'Hand') fields = ['Flexors (FCR/FCU)', 'Extensors (ECR/ECU)'];
    if (fields.isEmpty) return [const Text('Select specific organ for MP', style: TextStyle(color: Colors.grey))];
    return fields.map((f) => _buildRowItem(f, mpOptions, f, _mp)).toList();
  }

  Widget _buildHeader() => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF5ABCB9), Color(0xFF3B9996)]), borderRadius: BorderRadius.circular(16)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Patient', style: TextStyle(color: Colors.white70)), Text(widget.patientName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))]), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [const Text('Session', style: TextStyle(color: Colors.white70)), Text('#$_sessionNo', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))])]));
  Widget _buildCard(String title, Color color, List<Widget> children) => Container(margin: const EdgeInsets.only(bottom: 20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border(top: BorderSide(color: color, width: 5)), boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))]), child: ExpansionTile(initiallyExpanded: true, shape: const Border(), title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: color.withOpacity(0.9))), children: [Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children))]));
  Widget _buildTextField(String label, TextEditingController ctrl, {int maxLines = 1}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))), const SizedBox(height: 8), TextFormField(controller: ctrl, maxLines: maxLines, decoration: InputDecoration(filled: true, fillColor: const Color(0xFFF8FAFC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)))]);
  Widget _buildModernDropdown(String label, List<String> items, String? value, ValueChanged<String?> onChanged) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))), const SizedBox(height: 8), DropdownButtonFormField<String>(initialValue: value, decoration: InputDecoration(filled: true, fillColor: const Color(0xFFF8FAFC), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)), items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged)]);
  Widget _buildRowItem(String label, List<String> items, String key, Map<String, String?> map) => Padding(padding: const EdgeInsets.only(bottom: 12.0), child: Row(children: [Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))), Expanded(flex: 3, child: _buildModernDropdown('', items, map[key], (v) => setState(() => map[key] = v)))]));

  // 🚀 TERA FIX KIYA HUA SAVE FUNCTION
 
  Future<void> _saveSession() async {
    try {
      // 1. Button dabte hi sabse pehle yeh Orange popup aayega
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saving Data... Please wait ⏳'), backgroundColor: Colors.orange, duration: Duration(seconds: 1))
      );

      // 2. Data ikhatta karna (Safe mode)
      String otherRom = _rom.entries.where((e) => e.value != null && e.key != 'Flexion' && e.key != 'Extension').map((e) => '${e.key}: ${e.value}').join(', ');
      String powerString = _mp.entries.where((e) => e.value != null).map((e) => '${e.key}: ${e.value}').join(', ');
      String handString = _handFunc.entries.where((e) => e.value != null).map((e) => '${e.key}: ${e.value}').join(', ');

      String fullNotes = 'Organ: $_organ | Side: ${_side ?? 'None'}\nHand Func: ${handString.isEmpty ? 'N/A' : handString}\nNotes: ${_notesCtrl.text}';

      // 3. Supabase mein bhejna
      await supabase.from('assessments').insert({
        'patient_id': widget.patientId.toString(),
        'pain_level': int.tryParse(_painCtrl.text) ?? 0,
        'notes': fullNotes,
        'flexion': _rom['Flexion'] ?? 'N/A',
        'extension': _rom['Extension'] ?? 'N/A',
        'rom': otherRom.isEmpty ? 'N/A' : otherRom,
        'muscle_power': powerString.isEmpty ? 'N/A' : powerString,
      });
      
      // 4. Success! Green Popup
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session Saved Successfully! ✅'), backgroundColor: Colors.green, duration: Duration(seconds: 3))
        );
        Navigator.pop(context); // Screen band karke peeche jayega
      }
    } catch (e) {
      // 5. Agar fail hua toh Red Error aayega
      debugPrint('CRITICAL ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fail: $e'), backgroundColor: Colors.red, duration: const Duration(seconds: 5))
        );
      }
    }
  }
}