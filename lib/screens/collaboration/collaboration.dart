import 'dart:convert';

import 'package:business_app/screens/settings/change_password_screen.dart';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Collaboration extends StatefulWidget {
  const Collaboration({Key? key}) : super(key: key);

  @override
  State<Collaboration> createState() => _CollaborationState();
}

class _CollaborationState extends State<Collaboration> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _websiteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessTypeController.dispose();
    _contactPersonController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void onSubmit() async {
    try {
      if (!_formKey.currentState!.validate()) return;
      setState(() => _isSubmitting = true);

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(
            '${ApiConstants.baseUrl}/business/collaboration-post'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'partner_business_id': 4,
          'target_business_type': _businessNameController.text.trim(),
          'description': "dv dss",
          'start_date': "2026-05-15",
          'end_date': "2026-05-16",
          'contact_name': _contactPersonController.text.trim(),
          'contact_email': _emailController.text.trim(),
          'contact_phone': _phoneController.text.trim(),
          'social_links': _websiteController.text.trim(),
        }),
      );

      debugPrint('Change password status: ${response.statusCode}');
      debugPrint('Change password body: ${response.body}');

      if (!mounted) return;

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackBar('add collaboration successfully!', isError: false);
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context);
      } else {
        String errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Failed to add collaboration';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading:CustomBackButton(size: 35,),
        centerTitle: true,
        title: const Text(
          'Collaboration',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader(title: 'Business Information'),
              const SizedBox(height: 20),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FormField(
                          label: 'Business Name',
                          controller: _businessNameController,
                          hintText: 'Business Name',
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 20),
                        _FormField(
                          label: 'Business Type',
                          controller: _businessTypeController,
                          hintText: 'Business Type',
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 30),
                        const _SectionHeader(title: 'Contact Info'),
                        const SizedBox(height: 20),
                        _FormField(
                          label: 'Contact Person Name',
                          controller: _contactPersonController,
                          hintText: 'Contact Person Name',
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 20),
                        _FormField(
                          label: 'Email',
                          controller: _emailController,
                          hintText: 'Email',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 20),
                        _FormField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          hintText: 'Phone Number',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 20),
                        _FormField(
                          label: 'Website/Social Media Links (Optional)',
                          controller: _websiteController,
                          hintText: 'Paste Link here',
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              _ContinueButton(
                onPressed: () => onSubmit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.black54,
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final int maxLines;

  const _FormField({
    required this.label,
    required this.hintText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            suffixIcon: suffixIcon,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: const BorderSide(color: Color(0xFF005B71)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool isLoading;

  const _ContinueButton({
    required this.onPressed,
    this.label = 'Continue',
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1F6E8C),
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}
