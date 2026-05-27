import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode       = false;
  bool _notifications  = true;
  bool _autoSave       = true;
  bool _biometric      = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          _section('Appearance', [
            _toggle('Dark Mode', 'Switch to dark theme',
                Icons.dark_mode_outlined, _darkMode,
                (v) => setState(() => _darkMode = v)),
          ]),
          const SizedBox(height: 16),
          _section('Preferences', [
            _toggle('Push Notifications', 'Receive case reminders',
                Icons.notifications_outlined, _notifications,
                (v) => setState(() => _notifications = v)),
            _toggle('Auto-Save Cases', 'Save cases automatically after analysis',
                Icons.save_outlined, _autoSave,
                (v) => setState(() => _autoSave = v)),
            _toggle('Biometric Login', 'Use fingerprint to sign in',
                Icons.fingerprint_rounded, _biometric,
                (v) => setState(() => _biometric = v)),
          ]),
          const SizedBox(height: 16),
          _section('About', [
            _infoTile('App Version', '1.0.0', Icons.info_outline),
            _infoTile('Developer', 'Open Apex DSS Team', Icons.code_rounded),
            _infoTile('Purpose', 'PDD Project — Clinical Decision Support',
                Icons.school_outlined),
          ]),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const Icon(Icons.info_rounded, color: AppTheme.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Settings are saved automatically. Some features are coming in future updates.',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, color: AppTheme.primary),
              )),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primary)),
        const SizedBox(height: 10),
        const Divider(height: 1),
        ...children,
      ]),
    );
  }

  Widget _toggle(String title, String sub, IconData icon,
      bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.plusJakartaSans(
              fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textDark)),
          Text(sub, style: GoogleFonts.plusJakartaSans(
              fontSize: 11, color: AppTheme.textGrey)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: AppTheme.primary),
      ]),
    );
  }

  Widget _infoTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(
            fontSize: 14, color: AppTheme.textDark))),
        Text(value, style: GoogleFonts.plusJakartaSans(
            fontSize: 13, color: AppTheme.textGrey, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}