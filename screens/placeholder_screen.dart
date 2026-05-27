import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';

// ── Reusable "Coming Soon" screen ──────────────────────────────
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;
  final Color? color;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.message = 'This feature is coming soon.\nWe are working on it!',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(
                  context, '/home'),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: c.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 50, color: c),
              ),
              const SizedBox(height: 28),
              Text(title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  )),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: AppTheme.textGrey,
                    height: 1.6,
                  )),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: c.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: c.withOpacity(0.3)),
                ),
                child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.construction_rounded,
                          size: 18, color: c),
                      const SizedBox(width: 8),
                      Text('Coming in Next Update',
                          style:
                              GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c,
                          )),
                    ]),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/home', (_) => false),
                  icon: const Icon(Icons.home_rounded,
                      size: 18),
                  label: Text('Back to Home',
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Individual named screens using PlaceholderScreen ──────────

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      message:
          'No notifications yet.\nCase alerts and reminders will appear here.',
      color: Color(0xFF3B82F6),
    );
  }
}

class DecisionTreeScreen extends StatelessWidget {
  const DecisionTreeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Decision Tree',
      icon: Icons.account_tree_rounded,
      message:
          'Interactive decision tree for open apex management.\nComing in the next update!',
      color: Color(0xFF10B981),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _oldCtrl    = TextEditingController();
  final _newCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure1 = true, _obscure2 = true, _obscure3 = true;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(
                  context, '/home'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
                maxWidth: AppTheme.maxFormWidth),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                            Icons.lock_outline_rounded,
                            size: 36,
                            color: AppTheme.primary),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text('Change Password',
                          style:
                              GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          )),
                    ),
                    const SizedBox(height: 28),
                    _passField('Current Password',
                        _oldCtrl, _obscure1, () {
                      setState(() => _obscure1 = !_obscure1);
                    }),
                    const SizedBox(height: 16),
                    _passField('New Password', _newCtrl,
                        _obscure2, () {
                      setState(() => _obscure2 = !_obscure2);
                    }),
                    const SizedBox(height: 16),
                    _passField('Confirm New Password',
                        _confirmCtrl, _obscure3, () {
                      setState(() => _obscure3 = !_obscure3);
                    }, confirm: true),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                            content: Text(
                                'Password change coming soon!'),
                            backgroundColor:
                                AppTheme.primary,
                          ));
                        },
                        child: Text('Update Password',
                            style: GoogleFonts
                                .plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passField(String label,
      TextEditingController ctrl, bool obscure,
      VoidCallback toggle,
      {bool confirm = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            )),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: label,
            prefixIcon: const Icon(Icons.lock_outline,
                size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppTheme.textGrey),
              onPressed: toggle,
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Required';
            if (confirm && v != _newCtrl.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
      ],
    );
  }
}