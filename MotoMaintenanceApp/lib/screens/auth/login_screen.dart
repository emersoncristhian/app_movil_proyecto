import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'register_screen.dart';
import '../main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo() {
    setState(() {
      _emailController.text = 'carlos.r@mail.com';
      _passwordController.text = 'moto1234';
    });
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa tu correo y contraseña'),
          backgroundColor: AppColors.statusRed,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final error = await context.read<AppState>().login(email, password);
    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.statusRed),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailCtrl = TextEditingController(text: _emailController.text.trim());
    final codeCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    bool codeSent = false;
    bool busy = false;
    String? infoText;
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            title: const Text(
              'Recuperar contraseña',
              style: TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    codeSent
                        ? 'Ingresa el código de 6 dígitos y tu nueva contraseña.'
                        : 'Te enviaremos un código de recuperación de 6 dígitos.',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: resetEmailCtrl,
                    enabled: !codeSent && !busy,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: AppColors.textWhite),
                    decoration: const InputDecoration(
                      labelText: 'Correo registrado',
                      prefixIcon: Icon(Icons.email_outlined, size: 18),
                    ),
                  ),
                  if (codeSent) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: codeCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppColors.textWhite, letterSpacing: 2),
                      decoration: const InputDecoration(
                        labelText: 'Código (6 dígitos)',
                        prefixIcon: Icon(Icons.pin_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: newPassCtrl,
                      obscureText: true,
                      style: const TextStyle(color: AppColors.textWhite),
                      decoration: const InputDecoration(
                        labelText: 'Nueva contraseña (mín. 6)',
                        prefixIcon: Icon(Icons.lock_reset_rounded, size: 18),
                      ),
                    ),
                  ],
                  if (infoText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      infoText!,
                      style: const TextStyle(color: AppColors.statusGreen, fontSize: 12.5),
                    ),
                  ],
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: const TextStyle(color: AppColors.statusRed, fontSize: 12.5),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.black,
                ),
                onPressed: busy
                    ? null
                    : () async {
                        final email = resetEmailCtrl.text.trim();
                        if (email.isEmpty || !email.contains('@')) {
                          setDialogState(() => errorText = 'Ingresa un correo válido.');
                          return;
                        }
                        setDialogState(() {
                          busy = true;
                          errorText = null;
                        });
                        final state = context.read<AppState>();
                        if (!codeSent) {
                          final res = await state.requestPasswordReset(email);
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            busy = false;
                            if (res.error != null) {
                              errorText = res.error;
                            } else {
                              codeSent = true;
                              if (res.devCode != null) {
                                codeCtrl.text = res.devCode!;
                                infoText = '${res.message} (Código local: ${res.devCode})';
                              } else {
                                infoText = res.message;
                              }
                            }
                          });
                        } else {
                          final err = await state.confirmPasswordReset(
                            email: email,
                            code: codeCtrl.text.trim(),
                            newPassword: newPassCtrl.text,
                          );
                          if (!ctx.mounted) return;
                          if (err != null) {
                            setDialogState(() {
                              busy = false;
                              errorText = err;
                            });
                            return;
                          }
                          Navigator.of(ctx).pop();
                          if (!mounted) return;
                          _emailController.text = email;
                          _passwordController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Contraseña actualizada. Ya puedes ingresar.'),
                              backgroundColor: AppColors.statusGreen,
                            ),
                          );
                        }
                      },
                child: Text(busy
                    ? 'Procesando...'
                    : (codeSent ? 'Cambiar contraseña' : 'Enviar código')),
              ),
            ],
          );
        },
      ),
    );

    resetEmailCtrl.dispose();
    codeCtrl.dispose();
    newPassCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),
              // Logo
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.orangeGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentOrange.withValues(alpha: 0.4),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.two_wheeler,
                  size: 40,
                  color: Color(0xFF160B00),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'MOTOKM',
                style: TextStyle(
                  color: AppColors.accentOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bienvenido de vuelta',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Inicia sesión para cuidar tu moto',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),

              // Correo
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Correo',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'tucorreo@ejemplo.com',
                      prefixIcon: Icon(Icons.mail_outline, color: AppColors.accentOrange, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Contraseña
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contraseña',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.accentOrange, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : _showForgotPasswordDialog,
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _fillDemo,
                    child: const Text(
                      'Cuenta demo',
                      style: TextStyle(
                        color: AppColors.accentOrange,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              GlowingGradientButton(
                text: _submitting ? 'Ingresando...' : 'Ingresar',
                onPressed: _submitting ? () {} : _handleLogin,
              ),
              const SizedBox(height: 28),

              // Divider
              Row(
                children: [
                  Expanded(child: Container(height: 1, color: AppColors.cardBorder)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('O', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ),
                  Expanded(child: Container(height: 1, color: AppColors.cardBorder)),
                ],
              ),
              const SizedBox(height: 28),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 14),
                    children: [
                      TextSpan(
                        text: '¿No tienes cuenta? ',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      TextSpan(
                        text: 'Regístrate',
                        style: TextStyle(
                          color: AppColors.accentOrange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
