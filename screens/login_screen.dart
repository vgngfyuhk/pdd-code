import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;
  bool _loading    = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {Color color = Colors.orange}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message,
                  style: GoogleFonts.plusJakartaSans(
                      color: Colors.white, fontSize: 14))),
        ]),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final name = await StorageService.loginUser(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
    );

    setState(() => _loading = false);
    if (!mounted) return;

    if (name != null) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showSnack('Invalid email or password. Please try again.',
          color: Colors.red.shade700);
    }
  }

  // ── Forgot Password dialog ─────────────────────────────────
  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    int step = 0; // 0=email, 1=new password

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: Row(children: [
            Icon(Icons.lock_reset_rounded, color: AppTheme.accent, size: 24),
            const SizedBox(width: 10),
            Text(
              step == 0 ? 'Forgot Password' : 'Reset Password',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
                fontSize: 18,
              ),
            ),
          ]),
          content: Form(
            key: formKey,
            child: step == 0
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                      'Enter your registered email address to verify your account.',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: AppTheme.textGrey,
                          height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Registered Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => (v != null && v.contains('@'))
                          ? null
                          : 'Enter a valid email',
                    ),
                  ])
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(children: [
                        Icon(Icons.check_circle_outline,
                            color: Colors.green.shade700, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Email verified! Set your new password.',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: Colors.green.shade800),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: newPassCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => (v != null && v.length >= 6)
                          ? null
                          : 'Min 6 characters',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => v == newPassCtrl.text
                          ? null
                          : 'Passwords do not match',
                    ),
                  ]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: GoogleFonts.plusJakartaSans(
                      color: AppTheme.textGrey, fontSize: 15)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                minimumSize: const Size(100, 42),
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                if (step == 0) {
                  // Verify email exists
                  final users = await StorageService.getAllUsers();
                  final exists = users.any((u) =>
                      (u['email'] as String).trim().toLowerCase() ==
                      emailCtrl.text.trim().toLowerCase());
                  if (!exists) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Email not found.',
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white)),
                        backgroundColor: Colors.red.shade700,
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                    return;
                  }
                  setS(() => step = 1);
                } else {
                  // Update password
                  await StorageService.updatePassword(
                    email: emailCtrl.text.trim(),
                    newPassword: newPassCtrl.text,
                  );
                  Navigator.pop(ctx);
                  _showSnack('Password updated successfully! Please login.',
                      color: Colors.green.shade700);
                }
              },
              child: Text(step == 0 ? 'Verify Email' : 'Reset Password',
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: Container(
        decoration: AppTheme.splashGradient,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Back to landing
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () =>
                                Navigator.pushReplacementNamed(
                                    context, '/landing'),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.white24, width: 1.2),
                              ),
                              child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 18,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Logo
                        _buildLogo(),
                        const SizedBox(height: 22),

                        Text('Welcome Back',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            )),
                        const SizedBox(height: 6),
                        Text('Login to Open Apex DSS',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              color: Colors.white60,
                            )),
                        const SizedBox(height: 30),

                        // Login Card
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10))
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _fieldLabel('Email Address'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15),
                                  decoration: const InputDecoration(
                                    hintText: 'doctor@hospital.com',
                                    prefixIcon: Icon(Icons.email_outlined,
                                        size: 20),
                                  ),
                                  validator: (v) =>
                                      v != null && v.trim().contains('@')
                                          ? null
                                          : 'Enter a valid email',
                                ),
                                const SizedBox(height: 20),

                                _fieldLabel('Password'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _passCtrl,
                                  obscureText: _obscure,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _login(),
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15),
                                  decoration: InputDecoration(
                                    hintText: 'Enter your password',
                                    prefixIcon: const Icon(
                                        Icons.lock_outline,
                                        size: 20),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        size: 20,
                                        color: AppTheme.textGrey,
                                      ),
                                      onPressed: () => setState(
                                          () => _obscure = !_obscure),
                                    ),
                                  ),
                                  validator: (v) =>
                                      v != null && v.trim().length >= 6
                                          ? null
                                          : 'Min 6 characters',
                                ),
                                const SizedBox(height: 10),

                                // Forgot password
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: GestureDetector(
                                    onTap: _showForgotPasswordDialog,
                                    child: Text(
                                      'Forgot Password?',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Login button
                                _buildLoginButton(),
                                const SizedBox(height: 20),

                                _buildDivider(),
                                const SizedBox(height: 20),

                                _buildGoogleButton(),
                                const SizedBox(height: 12),

                                _buildCreateAccountButton(),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                        Text(
                          'Secure · Private · HIPAA Compliant',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppTheme.accent, width: 3.5),
        boxShadow: [
          BoxShadow(
              color: AppTheme.accent.withOpacity(0.4),
              blurRadius: 28,
              spreadRadius: 2)
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: ClipOval(
        child: Image.asset('assets/logo.png',
            fit: BoxFit.contain, filterQuality: FilterQuality.high),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.textDark,
        ));
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppTheme.primary,
        boxShadow: AppTheme.buttonShadow,
      ),
      child: ElevatedButton(
        onPressed: _loading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: _loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.login_rounded,
                      size: 18, color: Colors.white),
                  const SizedBox(width: 10),
                  Text('Login',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      )),
                ],
              ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(children: [
      Expanded(
          child: Divider(color: AppTheme.borderColor, thickness: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Text('OR',
            style: GoogleFonts.plusJakartaSans(
              color: AppTheme.textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            )),
      ),
      Expanded(
          child: Divider(color: AppTheme.borderColor, thickness: 1)),
    ]);
  }

  // Google button shows "Coming Soon" — real OAuth requires Firebase setup
  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () => _showSnack(
          'Google Sign-In requires Firebase setup. Coming soon!',
          color: AppTheme.primary,
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: AppTheme.borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text('G',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    )),
              ),
            ),
            const SizedBox(width: 12),
            Text('Continue with Google',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateAccountButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, '/register'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.primary,
          side: const BorderSide(color: AppTheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          backgroundColor: AppTheme.lightPurple,
        ),
        icon: const Icon(Icons.person_add_outlined, size: 18),
        label: Text('Create New Account',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            )),
      ),
    );
  }
}
