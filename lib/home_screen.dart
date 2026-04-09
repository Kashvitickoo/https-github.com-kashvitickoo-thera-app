import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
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
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _patients = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPatients() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabase
          .from('patients')
          .select()
          .order('created_at', ascending: false);

      final patients = <Map<String, dynamic>>[];
      if (data is List) {
        for (final item in data) {
          if (item is Map) {
            patients.add(Map<String, dynamic>.from(item));
          }
        }
      }

      setState(() {
        _patients = patients;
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

  List<Map<String, dynamic>> get _filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    final query = _searchQuery.toLowerCase();
    return _patients.where((patient) {
      final name = patient['full_name']?.toString().toLowerCase() ?? '';
      final reg = patient['registration_no']?.toString().toLowerCase() ?? '';
      return name.contains(query) || reg.contains(query);
    }).toList();
  }

  int get _totalPatients => _patients.length;
  int get _activePatients =>
      _patients.where((p) => p['status']?.toString() == 'Active').length;
  int get _dischargedPatients =>
      _patients.where((p) => p['status']?.toString() == 'Discharged').length;

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
    });
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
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
              color: Color(0xFF2D6A76),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFF5ABCB9),
              child: Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 15),
            _infoRow('Name', p['full_name'] ?? ''),
            _infoRow('Reg No', p['registration_no'] ?? ''),
            _infoRow('Age', '${p['age'] ?? ''} Years'),
            _infoRow('Status', p['status'] ?? ''),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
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
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEDF7FF), Color(0xFFF5F0FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withOpacity(0.95),
          elevation: 0,
          title: const Text(
            'OT Patient Portal',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.black87),
              onPressed: _logout,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      _buildDashboardHeader(),
                      const SizedBox(height: 18),
                      _buildStatsRow(),
                      const SizedBox(height: 18),
                      _buildSearchBar(),
                      const SizedBox(height: 18),
                      Expanded(
                        child: _filteredPatients.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.search_off,
                                        size: 64, color: Colors.black26),
                                    SizedBox(height: 12),
                                    Text(
                                      'No patients found.',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black54),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 16),
                                itemCount: _filteredPatients.length,
                                itemBuilder: (context, index) {
                                  final p = _filteredPatients[index];
                                  return Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    margin:
                                        const EdgeInsets.only(bottom: 16),
                                    elevation: 3,
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        children: [
                                          ListTile(
                                            contentPadding:
                                                EdgeInsets.zero,
                                            leading: CircleAvatar(
                                              backgroundColor:
                                                  const Color(0xFF5ABCB9),
                                              child: Text(
                                                (p['full_name']
                                                            ?.toString()
                                                            .isNotEmpty ==
                                                        true)
                                                    ? p['full_name']
                                                        .toString()
                                                        .substring(0, 1)
                                                        .toUpperCase()
                                                    : '',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            title: Text(
                                              p['full_name'] ?? '',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            subtitle: Text(
                                              'Reg: ${p['registration_no'] ?? ''} · ${p['status'] ?? ''}',
                                              style: const TextStyle(
                                                  color: Colors.black54),
                                            ),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.visibility,
                                                    color: Colors.blueGrey,
                                                  ),
                                                  onPressed: () =>
                                                      _showViewModal(
                                                          context, p),
                                                ),
                                                PopupMenuButton<String>(
                                                  icon: const Icon(
                                                    Icons.more_vert,
                                                    color: Colors.blueGrey,
                                                  ),
                                                  onSelected: (value) {
                                                    if (value == 'edit') {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              AddPatientScreen(
                                                            patientData: p,
                                                          ),
                                                        ),
                                                      ).then((_) => _fetchPatients());
                                                    } else if (value ==
                                                        'delete') {
                                                      _deletePatient(
                                                        p['id']?.toString() ??
                                                            '',
                                                      );
                                                    }
                                                  },
                                                  itemBuilder: (context) => [
                                                    const PopupMenuItem(
                                                      value: 'edit',
                                                      child: Row(
                                                        children: [
                                                          Icon(Icons.edit,
                                                              size: 18),
                                                          SizedBox(width: 8),
                                                          Text('Edit'),
                                                        ],
                                                      ),
                                                    ),
                                                    const PopupMenuItem(
                                                      value: 'delete',
                                                      child: Row(
                                                        children: [
                                                          Icon(Icons.delete,
                                                              color:
                                                                  Colors.red,
                                                              size: 18),
                                                          SizedBox(width: 8),
                                                          Text('Delete'),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Divider(),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceAround,
                                            children: [
                                              _actionBtn(
                                                Icons.history,
                                                'History',
                                                const Color(0xFF9C27B0),
                                                () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        HistoryScreen(
                                                      patientId:
                                                          p['id']?.toString() ??
                                                              '',
                                                    ),
                                                  ),
                                                ),
                                              ),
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
                                                          p['full_name'] ?? '',
                                                      patientId:
                                                          p['id']?.toString() ??
                                                              '',
                                                    ),
                                                  ),
                                                ),
                                              ),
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
                                                          p['full_name'] ?? '',
                                                      patientId:
                                                          p['id']?.toString() ??
                                                              '',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF5ABCB9),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPatientScreen()),
          ).then((_) => _fetchPatients()),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildDashboardHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Good Morning, Doctor',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF222222),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Search and manage your therapy patients from one place.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'Total Patients',
            value: _totalPatients.toString(),
            percent: 1.0,
            color: const Color(0xFF5ABCB9),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            title: 'Active',
            value: _activePatients.toString(),
            percent: _totalPatients == 0
                ? 0
                : _activePatients / _totalPatients,
            color: const Color(0xFF6C63FF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            title: 'Discharged',
            value: _dischargedPatients.toString(),
            percent: _totalPatients == 0
                ? 0
                : _dischargedPatients / _totalPatients,
            color: const Color(0xFFFB8C00),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required double percent,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.pie_chart, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 70,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: percent,
                  color: color,
                  backgroundColor: color.withOpacity(0.18),
                  strokeWidth: 7,
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: const InputDecoration(
          hintText: 'Search patients by name or reg no.',
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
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
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}