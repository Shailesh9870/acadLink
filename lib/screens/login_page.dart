import 'dart:ui';
import 'package:flutter/material.dart';
import 'admin/admin_home.dart';
import 'student_dashboard.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  // Controllers
  final _rollCtrl = TextEditingController();
  final _studentPassCtrl = TextEditingController();
  final _adminUserCtrl = TextEditingController();
  final _adminPassCtrl = TextEditingController();

  bool _isStudent = true;
  bool _isLoading = false;
  bool _showStudentPass = false;
  bool _showAdminPass = false;

  late AnimationController _animCtrl;
  late Animation<double> _cardAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _cardAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _rollCtrl.dispose();
    _studentPassCtrl.dispose();
    _adminUserCtrl.dispose();
    _adminPassCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ─── Switch tab ────────────────────────────────────────────────────────────

  void _switchTab(bool toStudent) {
    if (_isStudent == toStudent) return;
    _animCtrl.reverse().then((_) {
      setState(() => _isStudent = toStudent);
      _animCtrl.forward();
    });
  }

  // ─── Login logic ───────────────────────────────────────────────────────────

  void _login() async {
    setState(() => _isLoading = true);

    if (_isStudent) {
      final rollText = _rollCtrl.text.trim();
      if (rollText.isEmpty || _studentPassCtrl.text.isEmpty) {
        _showError('Enter valid roll number and password');
        setState(() => _isLoading = false);
        return;
      }

      final student = await AuthService.loginStudent(rollText, _studentPassCtrl.text);
      setState(() => _isLoading = false);

      if (student != null) {
        final rollNo = student['roll_no'] as String;
        await SessionService.saveStudentSession(rollNo);
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => StudentDashboard(rollNo: rollNo),
            ),
          );
        }
      } else {
        _showError('Invalid Roll Number or Password');
      }
    } else {
      if (_adminUserCtrl.text.isEmpty || _adminPassCtrl.text.isEmpty) {
        _showError('Enter admin credentials');
        setState(() => _isLoading = false);
        return;
      }

      final success = await AuthService.loginAdmin(
          _adminUserCtrl.text.trim(), _adminPassCtrl.text);
      setState(() => _isLoading = false);

      if (success) {
        await SessionService.saveAdminSession();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminHome()),
          );
        }
      } else {
        _showError('Invalid Admin Credentials');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ],
      ),
      backgroundColor: Colors.red.shade700,
    ));
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A1628), Color(0xFF0D2137), Color(0xFF0A2818)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: FadeTransition(
                  opacity: _cardAnim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(_cardAnim),
                    child: _buildCard(isMobile),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(bool isMobile) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo + title
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF1DE9B6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00C853).withOpacity(0.35),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.school_rounded,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [Color(0xFF00E676), Color(0xFF1DE9B6)],
                ).createShader(b),
                child: const Text(
                  'AcadLink',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sign in to continue',
                style: TextStyle(color: Colors.white38, fontSize: 13),
              ),

              const SizedBox(height: 28),

              // Tab switcher
              _buildTabSwitcher(),

              const SizedBox(height: 24),

              // Form
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: _isStudent
                    ? _buildStudentForm()
                    : _buildAdminForm(),
              ),

              const SizedBox(height: 24),

              // Login button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          _isStudent ? 'Student Login' : 'Admin Login',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              const SizedBox(height: 16),
              Text(
                _isStudent
                    ? 'Contact your administrator for credentials'
                    : 'Admin access only',
                style: const TextStyle(color: Colors.white24, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _tab('Student', Icons.person_outline, true),
          _tab('Admin', Icons.admin_panel_settings_outlined, false),
        ],
      ),
    );
  }

  Widget _tab(String label, IconData icon, bool isStudentTab) {
    final active = _isStudent == isStudentTab;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(isStudentTab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF00C853) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: const Color(0xFF00C853).withOpacity(0.3),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: active ? Colors.white : Colors.white38),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white38,
                  fontWeight:
                      active ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentForm() {
    return Column(
      key: const ValueKey('student'),
      children: [
        _inputField(
          controller: _rollCtrl,
          label: 'Roll Number (e.g. 101 or U2351037)',
          icon: Icons.badge_outlined,
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 14),
        _inputField(
          controller: _studentPassCtrl,
          label: 'Password',
          icon: Icons.lock_outline,
          obscure: !_showStudentPass,
          suffixIcon: IconButton(
            icon: Icon(
              _showStudentPass ? Icons.visibility_off : Icons.visibility,
              color: Colors.white38,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _showStudentPass = !_showStudentPass),
          ),
        ),
      ],
    );
  }

  Widget _buildAdminForm() {
    return Column(
      key: const ValueKey('admin'),
      children: [
        _inputField(
          controller: _adminUserCtrl,
          label: 'Username',
          icon: Icons.admin_panel_settings_outlined,
        ),
        const SizedBox(height: 14),
        _inputField(
          controller: _adminPassCtrl,
          label: 'Password',
          icon: Icons.lock_outline,
          obscure: !_showAdminPass,
          suffixIcon: IconButton(
            icon: Icon(
              _showAdminPass ? Icons.visibility_off : Icons.visibility,
              color: Colors.white38,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _showAdminPass = !_showAdminPass),
          ),
        ),
      ],
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      onSubmitted: (_) => _login(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00C853), width: 1.5),
        ),
      ),
    );
  }
}
