import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/features/auth/presentation/bloc/forgot_password_cubit.dart';
import '../../../../core/widgets/gradient_button.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ForgotPasswordCubit>();
    if (cubit.state.status == ForgotStatus.loading) return; // already sending
    cubit.submit(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
        listener: (context, state) {
          if (state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }
          if (state.status == ForgotStatus.success) context.pop();
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Forgot password?',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  const Text(
                    "Enter your email and we'll send you instructions to reset your password",
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 32),
                  const Text('Email', style: TextStyle(fontSize: 13)),
                  TextFormField(
                    controller: _email,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        (v == null || !_emailRegex.hasMatch(v.trim()))
                            ? 'Enter a valid email'
                            : null,
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: FractionallySizedBox(
                      child: GradientButton(
                        label: 'Submit',
                        loading: state.status == ForgotStatus.loading,
                        onPressed: _submit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
