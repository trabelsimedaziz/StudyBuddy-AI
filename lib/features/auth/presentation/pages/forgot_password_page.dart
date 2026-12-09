import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/auth_form_status.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';
import '../widgets/auth_scaffold.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/show_message.dart';

/// `/forgot-password` (AC9).
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  /// Same text whether or not the account exists.
  static const String sentMessage =
      'If an account exists, a reset email was sent';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ForgotPasswordCubit>(),
      child: const _ForgotPasswordForm(),
    );
  }
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordCubit>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) =>
          current.status == AuthFormStatus.failure,
      listener: (context, state) =>
          showMessage(context, state.errorMessage ?? 'Could not send link'),
      builder: (context, state) => AuthScaffold(
        title: 'Forgot password',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Enter your email and we will send you a link.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => AuthValidators.validateEmail(value ?? ''),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                label: 'Send link',
                loading: state.status == AuthFormStatus.loading,
                onPressed: _submit,
              ),
              if (state.status == AuthFormStatus.success) ...[
                const SizedBox(height: 16),
                Text(
                  ForgotPasswordPage.sentMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
