import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_event.dart';
import '../../auth/presentation/bloc/auth_state.dart';

/// Splash screen shown at app start. Checks auth, then routes onward.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();

    // Show the splash for 1.5s, then ask AuthBloc to check for a saved login.
    // `mounted` guards against the page being disposed during the delay.
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) context.read<AuthBloc>().add(const AuthCheckRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    // Navigate once the auth check finishes
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) context.go('/dashboard');
        if (state is Unauthenticated) context.go('/login');
      },
      child: const Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Placeholder logo text
              Text('LOGO',
                  style: TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 24),
              // Loading spinner while the auth check runs
              CircularProgressIndicator(color: AppColors.primaryLight),
            ],
          ),
        ),
      ),
    );
  }
}
