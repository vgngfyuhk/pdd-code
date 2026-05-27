import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _isLoading      = false;

  // Password strength
  int _passStrength = 0;

  void _checkPasswordStrength(String pass) {
    int strength = 0;
    if (pass.length >= 6) strength++;
    if (pass.length >= 10) strength++;
    if (pass.contains(RegExp(r'[A-Z]'))) strength++;
    if (pass.contains(RegExp(r'[0-9]'))) strength++;
    if (pass.contains(RegExp(r'[!@#\$&*~]'))) strength++;
    setState(() => _passStrength = strength);
  }

  Color get _strengthColor {
    if (_passStrength <= 1) return Colors.red;
    if (_passStrength <= 2) return Colors.orange;
    if (_passStrength <= 3) return Colors.yellow.shade700;
    return Colors.green;
  }

  String get _strengthLabel {
    if (_passStrength <= 1) return 'Weak';
    if (_passStrength <= 2) return 'Fair';
    if (_passStrength <= 3) return 'Good';
    return 'Strong';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final success = await StorageService.registerUser(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );

    setState(() => _isLoading = false);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_outline,
              color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text('Account created! Please login.',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white)),
          ]),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Email already registered.',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white)),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F8F8), Color(0xFFF2F2F2),
                     Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxFormWidth),
                child: Column(
                  children: [

                    // ── Back + Logo row ───────────────────
                    Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.06),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ── Logo ──────────────────────────────
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: AppTheme.primary, width: 3),
                        boxShadow: AppTheme.logoShadow,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text('Create Account',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      )),
                    const SizedBox(height: 4),
                    Text('Join Open Apex DSS today',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppTheme.textGrey,
                      )),
                    const SizedBox(height: 28),

                    // ── Form Card ─────────────────────────
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(24),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [

                            // Full Name
                            _label('Full Name'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameCtrl,
                              textCapitalization:
                                  TextCapitalization.words,
                              decoration: const InputDecoration(
                                hintText: 'Dr. John Smith',
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  size: 20),
                              ),
                              validator: (v) =>
                                v != null && v.trim().length >= 3
                                  ? null
                                  : 'Enter full name (min 3 chars)',
                            ),
                            const SizedBox(height: 18),

                            // Email
                            _label('Email Address'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType:
                                  TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText:
                                    'doctor@hospital.com',
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  size: 20),
                              ),
                              validator: (v) =>
                                v != null && v.contains('@')
                                  ? null
                                  : 'Enter a valid email',
                            ),
                            const SizedBox(height: 18),

                            // Password
                            _label('Password'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: _obscurePass,
                              onChanged: _checkPasswordStrength,
                              decoration: InputDecoration(
                                hintText:
                                    'Create a strong password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePass
                                      ? Icons
                                        .visibility_off_outlined
                                      : Icons
                                        .visibility_outlined,
                                    size: 20,
                                    color: AppTheme.textGrey,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePass =
                                        !_obscurePass),
                                ),
                              ),
                              validator: (v) =>
                                v != null && v.length >= 6
                                  ? null
                                  : 'Min 6 characters',
                            ),

                            // Password strength bar
                            if (_passCtrl.text.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Row(children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: _passStrength / 5,
                                      backgroundColor:
                                          Colors.grey.shade200,
                                      valueColor:
                                        AlwaysStoppedAnimation(
                                          _strengthColor),
                                      minHeight: 5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(_strengthLabel,
                                  style:
                                    GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _strengthColor,
                                    )),
                              ]),
                            ],
                            const SizedBox(height: 18),

                            // Confirm Password
                            _label('Confirm Password'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _confirmCtrl,
                              obscureText: _obscureConfirm,
                              decoration: InputDecoration(
                                hintText:
                                    'Re-enter your password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                      ? Icons
                                        .visibility_off_outlined
                                      : Icons
                                        .visibility_outlined,
                                    size: 20,
                                    color: AppTheme.textGrey,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureConfirm =
                                        !_obscureConfirm),
                                ),
                              ),
                              validator: (v) =>
                                v == _passCtrl.text
                                  ? null
                                  : 'Passwords do not match',
                            ),
                            const SizedBox(height: 28),

                            // Register button
                            Container(
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(14),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1A1A1A),
                                    Color(0xFF2D2D2D),
                                    Color(0xFF444444),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow:
                                    AppTheme.buttonShadow,
                              ),
                              child: ElevatedButton.icon(
                                onPressed: _isLoading
                                    ? null : _register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14)),
                                ),
                                icon: _isLoading
                                  ? const SizedBox(
                                      width: 18, height: 18,
                                      child:
                                        CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ))
                                  : const Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.white,
                                      size: 18),
                                label: Text(
                                  _isLoading
                                    ? 'Creating Account...'
                                    : 'Create Account',
                                  style:
                                    GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    )),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Divider
                            Row(children: [
                              Expanded(child: Divider(
                                color: AppTheme.borderColor)),
                              Padding(
                                padding:
                                  const EdgeInsets.symmetric(
                                    horizontal: 12),
                                child: Text('OR',
                                  style:
                                    GoogleFonts.plusJakartaSans(
                                      color: AppTheme.textGrey,
                                      fontSize: 12,
                                    )),
                              ),
                              Expanded(child: Divider(
                                color: AppTheme.borderColor)),
                            ]),
                            const SizedBox(height: 16),

                            // Google button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: BorderSide(
                                    color: AppTheme.borderColor,
                                    width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                      BorderRadius.circular(14)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                    MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 26, height: 26,
                                      decoration: BoxDecoration(
                                        color:
                                          const Color(0xFFF5F5F5),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppTheme.primary
                                            .withOpacity(0.3)),
                                      ),
                                      child: Center(
                                        child: Text('G',
                                          style: GoogleFonts
                                            .plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight:
                                                FontWeight.w800,
                                              color:
                                                AppTheme.primary,
                                            )),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Continue with Google',
                                      style: GoogleFonts
                                        .plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight:
                                            FontWeight.w600,
                                          color:
                                            AppTheme.textDark,
                                        )),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    // Back to login
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text('Already have an account? ',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppTheme.textGrey,
                          )),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text('Login',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.textDark,
      ));
  }
}