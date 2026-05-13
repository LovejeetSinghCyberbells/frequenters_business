// ignore_for_file: sized_box_for_whitespace

import 'package:flutter/material.dart';
import '../../../widgets/custom_back_button.dart';

class EmailSent extends StatelessWidget {
  const EmailSent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1.0,
                  blurRadius: 10.0,
                  offset: const Offset(0.0, 1.0),
                ),
              ],
            ),
            child: const CustomBackButton(),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Image container
                Center(
                  child: Container(
                    constraints: const BoxConstraints(
                      maxWidth: 244.0,
                      maxHeight: 204.0,
                    ),
                    child: Image.asset(
                      'assets/images/email-sent.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                // Title
                const Text(
                  'Email sent!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF25384D),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                // Description
                const Text(
                  "We've sent a password reset link to your email.\nUse this link to change your password.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF718096),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                // Resend Link section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Didn't get a link? ",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF71727A),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Implement resend functionality
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Resend Link',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D5C6C),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
