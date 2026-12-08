import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_status.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_scaffold.dart';
import '../../../../core/widgets/loading_button.dart';
import '../widgets/password_field.dart';
import '../../../../core/widgets/show_message.dart';

/// `/register`. The page navigates on success itself: the router leaves a
/// signed-in user here until the profile write is done, so a failed write
/// can still be shown (spec § 7).
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<RegisterCubit>().submit(
      displayName: _name.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirm.text,
    );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    switch (state.status) {
      case AuthFormStatus.success:
        final user = state.user;
        if (user != null) context.read<AuthCubit>().userUpdated(user);
        context.go(AppRoutes.subjects);
      case AuthFormStatus.failure:
        showMessage(context, state.errorMessage ?? 'Registration failed');
      case AuthFormStatus.initial:
      case AuthFormStatus.loading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listener: _onStateChanged,
      child: AuthScaffold(
        title: 'Create account',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => AuthValidators.validateName(value ?? ''),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => AuthValidators.validateEmail(value ?? ''),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Password',
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    AuthValidators.validatePassword(value ?? ''),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: 'Confirm password',
                validator: (value) =>
                    AuthValidators.validatePasswordConfirmation(
                      _password.text,
                      value ?? '',
                    ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              BlocBuilder<RegisterCubit, RegisterState>(
                builder: (context, state) => LoadingButton(
                  label: 'Create account',
                  loading: state.status == AuthFormStatus.loading,
                  onPressed: _submit,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('Already have an account? Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
