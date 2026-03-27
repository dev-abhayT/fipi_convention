import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fipi_convention/screens/participant_dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'organizer_event_selector_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'participant';
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }



  Future<void> _handleLogin() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password'),
            backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final errorMessage = await AuthService().login(
        userEmail: _emailController.text.trim(),
        userPassword: _passwordController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
        return;
      }

      // ✅ Navigate directly — don't wait for StreamBuilder
      if (currentUserRole == 'organizer') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OrganizerEventSelectorScreen()),
        );
      } else if (currentUserRole == 'participant') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ParticipantDashboardScreen()),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed In Successfully!'),
            backgroundColor: Colors.green),
      );

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Authentication failed.'),
            backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo/Header
                SizedBox(height: 0),
                Container(
                  width: 170,
                  height: 130,
                  child: Center(
                    child: Image.asset(
                      Theme.of(context).brightness == Brightness.dark
                          ? 'assets/images/ism x fipi - dark.png'
                          : 'assets/images/ism x fipi - white.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Text('Welcomes you to the', style: Theme.of(context).textTheme.bodyMedium,textAlign: TextAlign.center,),
                SizedBox(height: 24),

                // Title
                Text(
                  '14th Annual FIPI Student Chapter Convention',
                  style: Theme.of(context).textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'IIT-ISM Dhanbad',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Divider(
                   color: AppTheme.primaryOrange,//isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
                  thickness: 1.5, // How thick the line is

                ),

                SizedBox(height: 12),

                // NEW: Instructions for pre-generated credentials
                Align(
                  alignment: Alignment.center, // Aligns text to start of the field
                  child: Text(
                    'Authorized Login',textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Role Selection


                // Email Field
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Registered Email Address',
                    hintStyle: TextStyle(color: AppTheme.textGrey),
                    prefixIcon: Icon(Icons.mail, color: AppTheme.primaryOrange),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppTheme.primaryOrange,//isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppTheme.primaryOrange,
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                SizedBox(height: 16),

                // Password Field
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: TextStyle(color: AppTheme.textGrey),
                    prefixIcon: Icon(Icons.lock, color: AppTheme.primaryOrange),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: AppTheme.primaryOrange,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppTheme.primaryOrange,//isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppTheme.primaryOrange,
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                SizedBox(height: 40),

                // Login Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    // Logic: If loading, disable button (null).
                    // If not, pass the function reference.
                    onPressed: _isLoading ? null : _handleLogin,
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.textWhite),
                        ),
                      )
                          : Text(
                        'Sign In',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isDarkMode ? Colors.black : AppTheme.textWhite
                        ),
                      ),

                  ),
                ),
                SizedBox(height: 24),

                // Footer
                Text(
                  'In case of any troubles logging in, please contact the organizing team',textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
