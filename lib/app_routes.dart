import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'add_patient_screen.dart';
import 'history_screen.dart';
import 'treatment_session_screen.dart';
import 'progress_report_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String addPatient = '/add_patient';
  static const String history = '/history';
  static const String session = '/session';
  static const String report = '/report';

  static Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    home: (context) => const HomeScreen(),
    addPatient: (context) => const AddPatientScreen(),
    history: (context) => const HistoryScreen(patientId: ''),
    session: (context) => const TreatmentSessionScreen(patientId: '', patientName: ''),
    report: (context) => const ProgressReportScreen(patientId: '', patientName: ''),
  };
}