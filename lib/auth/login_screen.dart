import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minitaskhub/auth/auth_provider.dart';
import 'package:minitaskhub/auth/signup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).signIn(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      if (next.hasError) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          const _BackgroundSet(),
          Center(
            child: SingleChildScrollView(
              child: _GlassLoginForm(
                emailController: _emailController,
                passwordController: _passwordController,
                isLoading: isLoading,
                onLogin: _handleLogin,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundSet extends StatelessWidget {
  const _BackgroundSet();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE0F7FA), // Light Cyan base
      child: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: _BlurBlob(color: Colors.teal.shade200, size: 400),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: _BlurBlob(color: Colors.cyan.shade100, size: 300),
          ),
           Positioned(
            top: 200,
            right: 50,
            child: _BlurBlob(color: Colors.white, size: 250),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),
        ],
      ),
    );
  }
}

class _BlurBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _BlurBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _GlassLoginForm extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onLogin;

  const _GlassLoginForm({
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome Back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: Colors.teal.shade900,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 40),
              _GlassTextField(hint: 'Email', controller: emailController),
              const SizedBox(height: 20),
              _GlassTextField(hint: 'Password', obscure: true, controller: passwordController),
              const SizedBox(height: 40),
              _GlowingButton(
                  text: isLoading ? 'Logging In...' : 'Log In', 
                  onTap: isLoading ? null : onLogin
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen()));
                }, 
                child: Text("Don't have an account? Sign Up", style: TextStyle(color: Colors.teal.shade900))
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassTextField extends StatelessWidget {
  final String hint;
  final bool obscure;
  final TextEditingController controller;

  const _GlassTextField({required this.hint, this.obscure = false, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(2, 2),
              blurRadius: 4,
              blurStyle: BlurStyle.inner),
          BoxShadow(
              color: Colors.white.withOpacity(0.8),
              offset: const Offset(-2, -2),
              blurRadius: 4,
              blurStyle: BlurStyle.inner),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: TextStyle(color: Colors.teal.shade900),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.teal.shade900.withOpacity(0.5)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}

class _GlowingButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _GlowingButton({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Colors.cyan, Colors.blueAccent],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.6),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
