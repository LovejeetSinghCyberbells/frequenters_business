import 'dart:convert';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color kPrimary = Color(0xFF005B71);
const Color kAccent = Color(0xFF2F6D88);
const Color kTeal = Color(0xFF00796B);
const Color kTealLight = Color(0xFFE0F2F1);
const Color kBorder = Color(0xFFDDDDDD);
const Color kBackground = Color(0xFFF7F9FA);

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _isSubmitting = false;

  int _strengthLevel = 3;
  String _strengthLabel = '';
  Color _strengthColor = Colors.transparent;

  @override
  void dispose() {
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _checkStrength(String value) {
    int score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value)) score++;
    if (RegExp(r'[0-9]').hasMatch(value)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) score++;

    String label;
    Color color;
    switch (score) {
      case 1:
        label = 'Weak';
        color = Colors.red;
        break;
      case 2:
        label = 'Fair';
        color = Colors.orange;
        break;
      case 3:
        label = 'Good';
        color = Colors.amber.shade700;
        break;
      case 4:
        label = 'Strong';
        color = kTeal;
        break;
      default:
        label = '';
        color = Colors.transparent;
    }

    setState(() {
      _strengthLevel = score;
      _strengthLabel = label;
      _strengthColor = color;
    });
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: Duration(seconds: isError ? 4 : 2),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isError ? const Color(0xFFFFEBEB) : kTealLight,
            border: Border.all(
              color: isError
                  ? Colors.red.withOpacity(0.4)
                  : kTeal.withOpacity(0.4),
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.12)
                      : kTeal.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError ? LucideIcons.xCircle : LucideIcons.checkCircle,
                  color: isError ? Colors.red : kTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isError ? 'Something went wrong' : 'Success',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isError ? Colors.red.shade700 : kTeal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12,
                        color: isError
                            ? Colors.red.shade600
                            : const Color(0xFF00695C),
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).clearSnackBars(),
                child: Icon(
                  LucideIcons.x,
                  size: 16,
                  color: isError ? Colors.red.shade400 : kTeal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(
            '${ApiConstants.baseUrl}/business/change-password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'current_password': _currentPassCtrl.text.trim(),
          'new_password': _newPassCtrl.text.trim(),
          'confirm_password': _confirmPassCtrl.text.trim(),
        }),
      );

      debugPrint('Change password status: ${response.statusCode}');
      debugPrint('Change password body: ${response.body}');

      if (!mounted) return;

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackBar('Password changed successfully!', isError: false);
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context);
      } else {
        String errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Failed to change password';
        if (responseData['errors'] != null) {
          errorMessage +=
              '\n${(responseData['errors'] as Map<String, dynamic>).values.map((e) => e is List ? e.join(', ') : e.toString()).join('\n')}';
        }
        _showSnackBar(errorMessage);
      }
    } catch (e) {
      debugPrint('Error: $e');
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kPrimary,
        elevation: 0,
        leading: CustomBackButton(size: 35,),
        title: const Text(
          'Change Password',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kTealLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kTeal.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: kTeal.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.shieldCheck,
                            color: kTeal, size: 22),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Secure your account',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: kTeal,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Use a strong password with letters, numbers & symbols.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF00695C),
                                  height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                _fieldLabel('Current Password', required: true),
                _passwordField(
                  controller: _currentPassCtrl,
                  hint: 'Enter your current password',
                  isVisible: _showCurrent,
                  onToggle: () => setState(() => _showCurrent = !_showCurrent),
                  validator: (v) => v == null || v.isEmpty
                      ? 'Current password is required'
                      : null,
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade200)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Create new password',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade200)),
                  ],
                ),

                const SizedBox(height: 20),

                _fieldLabel('New Password', required: true),
                _passwordField(
                  controller: _newPassCtrl,
                  hint: 'Enter your new password',
                  isVisible: _showNew,
                  onToggle: () => setState(() => _showNew = !_showNew),
                  onChanged: _checkStrength,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'New password is required';
                    }
                    if (v.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                ),

                if (_newPassCtrl.text.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _buildStrengthIndicator(),
                ],

                const SizedBox(height: 20),

                _fieldLabel('Confirm New Password', required: true),
                _passwordField(
                  controller: _confirmPassCtrl,
                  hint: 'Re-enter your new password',
                  isVisible: _showConfirm,
                  onToggle: () => setState(() => _showConfirm = !_showConfirm),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (v != _newPassCtrl.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                _buildRequirements(),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary,
                      disabledBackgroundColor: kPrimary.withOpacity(0.6),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.password,
                                  color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Update Password',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Cancel button ───────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: kBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: kAccent,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Reusable widgets ──────────────────────────────────────────────────────

  Widget _fieldLabel(String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kAccent,
            letterSpacing: 0.2,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ]
              : [],
        ),
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool isVisible,
    required VoidCallback onToggle,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: const Icon(LucideIcons.lock, color: kAccent, size: 18),
        suffixIcon: GestureDetector(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              isVisible ? LucideIcons.eyeOff : LucideIcons.eye,
              color: kAccent,
              size: 18,
            ),
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        filled: true,
        fillColor: kBackground,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kTeal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildStrengthIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (i) {
            final filled = i < _strengthLevel;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 3 ? 5 : 0),
                height: 4,
                decoration: BoxDecoration(
                  color: filled ? _strengthColor : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        ),
        if (_strengthLabel.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                _strengthLevel >= 3
                    ? LucideIcons.shieldCheck
                    : LucideIcons.shieldAlert,
                size: 13,
                color: _strengthColor,
              ),
              const SizedBox(width: 5),
              Text(
                'Password strength: $_strengthLabel',
                style: TextStyle(
                  fontSize: 12,
                  color: _strengthColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildRequirements() {
    final password = _newPassCtrl.text;
    final checks = [
      (
        'At least 8 characters',
        password.length >= 8,
      ),
      (
        'At least one uppercase letter (A–Z)',
        RegExp(r'[A-Z]').hasMatch(password),
      ),
      (
        'At least one number (0–9)',
        RegExp(r'[0-9]').hasMatch(password),
      ),
      (
        'At least one special character (!@#\$...)',
        RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kBackground,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.info, size: 14, color: kAccent),
              SizedBox(width: 6),
              Text(
                'Password requirements',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...checks.map((check) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: check.$2 ? kTeal : Colors.grey.shade200,
                        border: Border.all(
                          color: check.$2 ? kTeal : Colors.grey.shade300,
                        ),
                      ),
                      child: Icon(
                        LucideIcons.check,
                        size: 11,
                        color: check.$2 ? Colors.white : Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      check.$1,
                      style: TextStyle(
                        fontSize: 12,
                        color: check.$2 ? const Color(0xFF00695C) : Colors.grey,
                        fontWeight:
                            check.$2 ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
