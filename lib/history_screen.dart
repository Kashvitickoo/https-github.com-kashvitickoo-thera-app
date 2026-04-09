import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data'; 

class HistoryScreen extends StatefulWidget {
  final String patientId;
  const HistoryScreen({super.key, required this.patientId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;
  
  bool _isUploading = false;
  bool _isSaving = false;

  final _injuryCtrl = TextEditingController();
  final _chronicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final Map<String, String> _uploadedUrls = {};
  
  // Tera original ADL list
  final Map<String, String> _adl = {
    'Eating': '', 
    'Dressing': '', 
    'Bathing': '', 
    'Walking': ''
  };

  // Web Upload Logic (No dart:io)
  Future<void> _pickAndUpload(String category) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true, 
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final Uint8List? fileBytes = file.bytes;

        if (fileBytes != null) {
          setState(() => _isUploading = true);
          
          String extension = file.extension ?? 'jpg';
          String fileName = 'pt_${widget.patientId}_${category}_${DateTime.now().millisecondsSinceEpoch}.$extension';
          
          await supabase.storage.from('medical_reports').uploadBinary(
            fileName, 
            fileBytes,
            fileOptions: const FileOptions(contentType: 'application/octet-stream'),
          );

          final String publicUrl = supabase.storage.from('medical_reports').getPublicUrl(fileName);

          setState(() {
            _uploadedUrls[category] = publicUrl;
            _isUploading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$category Uploaded! ✅'), backgroundColor: Colors.green));
        }
      }
    } catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red));
    }
  }

  // 🚀 TERA SAVE LOGIC (Ab ID String mein jayegi, toh save hoga)
  Future<void> _saveFullHistory() async {
    if (!_formKey.currentState!.validate() || _adl.values.contains('')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all compulsory fields!'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isSaving = true);
    try {
      await supabase.from('patient_history').upsert({
        'patient_id': widget.patientId.toString(),
        'previous_injuries': _injuryCtrl.text,
        'chronic_conditions': _chronicCtrl.text,
        'adl_data': _adl,
        'report_urls': _uploadedUrls,
        'additional_notes': _notesCtrl.text,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medical History Synced with Cloud! 🚀'), backgroundColor: Color(0xFF5ABCB9)));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Database Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Medical History & Reports', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF5ABCB9),
        elevation: 0,
      ),
      body: (_isUploading || _isSaving)
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 15), Text("Syncing with Cloud... ☁️")]))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildSection('Basic Medical Details *', [
                      _buildMandatoryField('Previous Injuries *', _injuryCtrl),
                      const SizedBox(height: 15),
                      _buildMandatoryField('Chronic Conditions *', _chronicCtrl),
                    ]),
                    const SizedBox(height: 20),
                    
                    _buildSection('Medical Reports & Imaging 📸', [
                      Row(children: [
                        Expanded(child: _uploadBox('X-Rays 🩻', 'xray')),
                        const SizedBox(width: 10),
                        Expanded(child: _uploadBox('Blood Reports 🩸', 'blood')),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _uploadBox('MRI Scans 🧠', 'mri')),
                        const SizedBox(width: 10),
                        Expanded(child: _uploadBox('CT Scans 📑', 'ct')),
                      ]),
                    ]),
                    const SizedBox(height: 20),

                    _buildSection('Functional History (ADL) *', [
                      ..._adl.keys.map((activity) => _buildADLRow(activity)),
                    ]),
                    const SizedBox(height: 20),

                    _buildSection('Additional Notes', [
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Enter any extra clinical info...',
                          filled: true, fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                    ]),

                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _saveFullHistory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5ABCB9),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('SAVE COMPLETE HISTORY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D6A76))),
          const Divider(height: 25),
          ...children,
        ]),
      ),
    );
  }

  Widget _buildMandatoryField(String label, TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      validator: (v) => v!.isEmpty ? 'This field is compulsory' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true, fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _uploadBox(String label, String category) {
    bool isDone = _uploadedUrls.containsKey(category);
    return InkWell(
      onTap: () => _pickAndUpload(category),
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: isDone ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDone ? Colors.green : Colors.blue.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, 
          children: [
            Icon(isDone ? Icons.check_circle : Icons.cloud_upload, color: isDone ? Colors.green : Colors.blue, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            if (isDone) const Text("Uploaded", style: TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildADLRow(String activity) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(activity, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          DropdownButton<String>(
            hint: const Text('Select *', style: TextStyle(fontSize: 13)),
            value: _adl[activity] == '' ? null : _adl[activity],
            items: ['Independent', 'Needs Assistance', 'Dependent']
                .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (v) => setState(() => _adl[activity] = v!),
          )
        ],
      ),
    );
  }
}