import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddPatientScreen extends StatefulWidget {
  final Map<String, dynamic>? patientData;
  const AddPatientScreen({super.key, this.patientData});
  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;

  late TextEditingController _regNo, _firstName, _lastName, _age, _contact, _address, _refDoctor;
  String? _gender, _dominance, _injuryType;
  String _status = 'Active';

  @override
  void initState() {
    super.initState();
    _regNo = TextEditingController(text: widget.patientData?['registration_no']?.toString() ?? '');
    _firstName = TextEditingController(text: (widget.patientData?['full_name']?.toString() ?? '').split(' ').first);
    _lastName = TextEditingController(text: (widget.patientData?['full_name']?.toString() ?? '').split(' ').last);
    _age = TextEditingController(text: widget.patientData?['age']?.toString() ?? '');
    _contact = TextEditingController(text: widget.patientData?['contact_number']?.toString() ?? '');
    _address = TextEditingController(text: widget.patientData?['address']?.toString() ?? '');
    _refDoctor = TextEditingController(text: widget.patientData?['doctor_reference']?.toString() ?? '');
    _status = widget.patientData?['status'] ?? 'Active';
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'registration_no': _regNo.text,
      'full_name': '${_firstName.text} ${_lastName.text}'.trim(),
      'age': int.tryParse(_age.text) ?? 0,
      'gender': _gender,
      'contact_number': _contact.text,
      'address': _address.text,
      'dominant_hand': _dominance,
      'doctor_reference': _refDoctor.text,
      'status': _status,
    };

    try {
      await supabase.from('patients').upsert(data);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Patient Details'), backgroundColor: const Color(0xFF5ABCB9)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildModernTextField('Registration No. *', _regNo, isNumeric: true),
              const SizedBox(height: 15),
              Row(children: [
                Expanded(child: _buildModernTextField('First Name *', _firstName)),
                const SizedBox(width: 10),
                Expanded(child: _buildModernTextField('Last Name *', _lastName)),
              ]),
              const SizedBox(height: 15),
              _buildModernTextField('Age *', _age, isNumeric: true),
              const SizedBox(height: 15),
              _buildStatusRadio(), // Naya feature!
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: _savePatient,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5ABCB9), minimumSize: const Size(double.infinity, 50)),
                child: const Text('Save Patient', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField(String label, TextEditingController ctrl, {bool isNumeric = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumeric ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: (v) => v!.isEmpty ? 'This field is required' : null,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _buildStatusRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Status *', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: ['Active', 'On Hold', 'Discharged'].map((s) => Row(children: [
            Radio(value: s, groupValue: _status, onChanged: (v) => setState(() => _status = v.toString())),
            Text(s),
          ])).toList(),
        ),
      ],
    );
  }
}