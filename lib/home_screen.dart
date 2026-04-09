import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart'; // ✅ IMPORTANT
import 'add_patient_screen.dart';
import 'history_screen.dart';
import 'treatment_session_screen.dart';
import 'progress_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _patients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  Future<void> _fetchPatients() async {
    try {
      final data = await supabase
          .from('patients')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _patients = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePatient(String id) async {
    try {
      await supabase.from('patients').delete().match({'id': id});
      _fetchPatients();
    } catch (e) {
      debugPrint('Delete Error: $e');
    }
  }

  void _showViewModal(BuildContext context, Map<String, dynamic> p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(
          child: Text(
            'Patient Profile',
            style: TextStyle(
                color: Color(0xFF2D6A76), fontWeight: FontWeight.bold),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFF5ABCB9),
                child: Icon(Icons.person, color: Colors.white, size: 30)),
            const SizedBox(height: 15),
            _infoRow('Name', p['full_name']),
            _infoRow('Reg No', p['registration_no']),
            _infoRow('Age', '${p['age']} Years'),
            _infoRow('Status', p['status']),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close')),
          )
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toString()),
        ],
      ),
    );
  }

  // 🔥 LOGOUT FUNCTION
  Future<void> _logout() async {
    await supabase.auth.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Color(0xFFE0F7FA), Color(0xFFE1BEE7)]),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,

        // 🔥 UPDATED APPBAR WITH LOGOUT
        appBar: AppBar(
          title: const Text(
            'OT Patient Portal',
            style:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          backgroundColor: Colors.white.withOpacity(0.8),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.black87),
              onPressed: _logout,
            ),
          ],
        ),

        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _patients.length,
                itemBuilder: (context, index) {
                  final p = _patients[index];

                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF5ABCB9),
                              child: Text(p['full_name'][0],
                                  style:
                                      const TextStyle(color: Colors.white)),
                            ),
                            title: Text(p['full_name'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                'Reg: ${p['registration_no']} | Status: ${p['status']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                    icon: const Icon(Icons.visibility,
                                        color: Colors.blueGrey),
                                    onPressed: () =>
                                        _showViewModal(context, p)),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert,
                                      color: Colors.blueGrey),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Future.delayed(
                                          const Duration(milliseconds: 150),
                                          () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  AddPatientScreen(
                                                      patientData: p)),
                                        ).then((_) => _fetchPatients());
                                      });
                                    } else if (value == 'delete') {
                                      _deletePatient(p['id'].toString());
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Edit')
                                        ])),
                                    const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(children: [
                                          Icon(Icons.delete,
                                              color: Colors.red, size: 18),
                                          SizedBox(width: 8),
                                          Text('Delete')
                                        ])),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _actionBtn(
                                  Icons.history,
                                  'History',
                                  const Color(0xFF9C27B0),
                                  () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => HistoryScreen(
                                              patientId:
                                                  p['id'].toString())))),
                              _actionBtn(
                                  Icons.add_box,
                                  'Session',
                                  const Color(0xFFFF9800),
                                  () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              TreatmentSessionScreen(
                                                  patientName:
                                                      p['full_name'],
                                                  patientId:
                                                      p['id'].toString())))),
                              _actionBtn(
                                  Icons.bar_chart,
                                  'Report',
                                  const Color(0xFF009688),
                                  () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              ProgressReportScreen(
                                                  patientName:
                                                      p['full_name'],
                                                  patientId:
                                                      p['id'].toString())))),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),

        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF5ABCB9),
          onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AddPatientScreen()))
              .then((_) => _fetchPatients()),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _actionBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold))
        ],
      ),
    );
  }
}