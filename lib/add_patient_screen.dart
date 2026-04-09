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

  late TextEditingController _regNo;
  late TextEditingController _firstName;
  late TextEditingController _lastName;
  late TextEditingController _age;
  late TextEditingController _contact;
  late TextEditingController _address;
  late TextEditingController _refDoctor;
  String? _gender;
  String? _dominance;
  String? _injuryType;
  String _status = 'Active';

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _handDominance = ['Right', 'Left', 'Ambidextrous'];
  final List<String> _injuryTypes = [
    'Back Pain',
    'Neck Pain',
    'Sports Injury',
    'Post-Surgery',
    'General Checkup'
  ];
  final List<String> _statusOptions = ['Active', 'On Hold', 'Discharged'];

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
    _gender = widget.patientData?['gender'];
    _dominance = widget.patientData?['dominant_hand'];
    _injuryType = widget.patientData?['injury_type'];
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
      'injury_type': _injuryType,
      'doctor_reference': _refDoctor.text,
      'status': _status,
    };

    try {
      await supabase.from('patients').upsert(data);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving patient: $e')),
        );
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF5ABCB9),
        title: const Text('Add Patient Details'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            right: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 120,
            left: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5ABCB9), Color(0xFF60D2BA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Patient Intake',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Fill in the details below to add a new patient record.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _detailChip('Clinic record', Icons.folder_open),
                          const SizedBox(width: 10),
                          _detailChip('Therapy patient', Icons.self_improvement),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 12),
                        )
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          _buildModernTextField('Registration No. *', _regNo, isNumeric: true),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField('First Name *', _firstName)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildModernTextField('Last Name *', _lastName)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField('Age *', _age, isNumeric: true)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildModernTextField('Contact Number *', _contact, isNumeric: true)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildDropdownField('Gender *', _gender, _genders, (value) => setState(() => _gender = value)),
                          const SizedBox(height: 16),
                          _buildDropdownField('Dominant Hand *', _dominance, _handDominance, (value) => setState(() => _dominance = value)),
                          const SizedBox(height: 16),
                          _buildDropdownField('Injury Type', _injuryType, _injuryTypes, (value) => setState(() => _injuryType = value)),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _address,
                            maxLines: 4,
                            validator: (v) => v!.isEmpty ? 'This field is required' : null,
                            decoration: _inputDecoration('Address *'),
                          ),
                          const SizedBox(height: 16),
                          _buildModernTextField('Doctor Reference', _refDoctor),
                          const SizedBox(height: 20),
                          _buildStatusSelector(),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _savePatient,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF5ABCB9),
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Save Patient',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTextField(String label, TextEditingController ctrl, {bool isNumeric = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumeric ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: (v) => v!.isEmpty ? 'This field is required' : null,
      decoration: _inputDecoration(label),
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      items: options.map((option) {
        return DropdownMenuItem(value: option, child: Text(option));
      }).toList(),
      onChanged: onChanged,
      validator: (v) => v == null || v.isEmpty ? 'This field is required' : null,
      decoration: _inputDecoration(label),
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _statusOptions.map(
            (option) {
              final bool selected = _status == option;
              return ChoiceChip(
                label: Text(option),
                selected: selected,
                selectedColor: const Color(0xFF5ABCB9),
                backgroundColor: const Color(0xFFF0F7F7),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _status = option),
              );
            },
          ).toList(),
        ),
      ],
    );
  }
}