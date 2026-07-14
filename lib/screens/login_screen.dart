import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'admin/admin_home.dart';
import 'teacher/teacher_home.dart';
import 'student/student_home.dart';

/// Écran de connexion BIU Smart Campus.
/// Permet à l'utilisateur de choisir son rôle (Admin, Enseignant, Étudiant)
/// et de se connecter avec des identifiants de démonstration.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String _selectedRole = 'admin';

  // Identifiants de démonstration par rôle
  static const _demoCredentials = {
    'admin': {'email': 'admin@biu.bi', 'pass': 'Admin@2026'},
    'teacher': {'email': 'jp.nkurunziza@biu.bi', 'pass': 'Teach@2026'},
    'student': {'email': 'js@biu.bi', 'pass': '12345'},
    
  };

  void _fillDemo() {
    final creds = _demoCredentials[_selectedRole]!;
    _emailCtrl.text = creds['email']!;
    _passCtrl.text = creds['pass']!;
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // Simulation d'une vérification asynchrone
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _isLoading = false);
    if (!mounted) return;
    Widget destination;
    switch (_selectedRole) {
      case 'teacher':
        destination = const TeacherHome();
        break;
      case 'student':
        destination = const StudentHome(studentId: '001');
        break;
      default:
        destination = const AdminHome();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BuiTheme.navyDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // En-tête avec logo et identité
              _buildHeader(),
              // Formulaire de connexion
              _buildLoginCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo stylisé BIU
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: BuiTheme.goldMid,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text('BIU',
                      style: TextStyle(
                        color: BuiTheme.navyDeep,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      )),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Smart Campus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      )),
                  Text('Système académique intégré',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 11,
                        letterSpacing: 0.5,
                      )),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
          const Text('Bienvenue,',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              )),
          const SizedBox(height: 4),
          Text('Connectez-vous pour accéder\nà votre espace personnel.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 15,
                height: 1.5,
              )),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: BuiTheme.parchment,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sélection du rôle
            Text('Je suis...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BuiTheme.dustGray,
                  letterSpacing: 0.5,
                )),
            const SizedBox(height: 10),
            Row(
              children: [
                _roleChip('admin', Icons.admin_panel_settings_outlined,
                    'Administrateur'),
                const SizedBox(width: 8),
                _roleChip('teacher', Icons.school_outlined, 'Enseignant'),
                const SizedBox(width: 8),
                _roleChip('student', Icons.person_outline, 'Étudiant'),
              ],
            ),
            const SizedBox(height: 24),
            // Champ email
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email institutionnel',
                prefixIcon: Icon(Icons.alternate_email, size: 18),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            // Champ mot de passe
            TextFormField(
              controller: _passCtrl,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline, size: 18),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 8),
            // Lien remplissage auto (démo)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _fillDemo,
                child: const Text('Utiliser les identifiants de démo',
                    style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(height: 16),
            // Bouton de connexion
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Se connecter'),
              ),
            ),
            const SizedBox(height: 32),
            // Mention institutionnelle
            Center(
              child: Text(
                'Bujumbura International University © 2025',
                style: TextStyle(fontSize: 11, color: BuiTheme.dustGray),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleChip(String role, IconData icon, String label) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? BuiTheme.navyDeep : BuiTheme.paperWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? BuiTheme.navyDeep : BuiTheme.lineGray,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 20,
                  color: isSelected ? BuiTheme.goldMid : BuiTheme.dustGray),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : BuiTheme.inkGray,
                  ),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
