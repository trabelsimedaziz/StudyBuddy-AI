import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_status.dart';
import '../cubit/auth_state.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/show_message.dart';

/// `/profile` (AC10–AC12). Sign-out goes through [AuthCubit]; the router
/// then replaces the whole stack with `/login`.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: BlocConsumer<AuthCubit, AuthState>(
          listenWhen: (previous, current) => current.errorMessage != null,
          listener: (context, state) =>
              showMessage(context, state.errorMessage!),
          buildWhen: (previous, current) =>
              previous.user?.id != current.user?.id,
          builder: (context, state) {
            final user = state.user;
            if (user == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _ProfileForm(key: ValueKey(user.id), user: user);
          },
        ),
      ),
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({super.key, required this.user});

  final AppUser user;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.user.displayName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProfileCubit>().save(_name.text);
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    switch (state.status) {
      case AuthFormStatus.success:
        final name = state.savedDisplayName ?? _name.text.trim();
        context.read<AuthCubit>().userUpdated(
          AppUser(
            id: widget.user.id,
            email: widget.user.email,
            displayName: name,
          ),
        );
        showMessage(context, 'Profile saved');
      case AuthFormStatus.failure:
        showMessage(context, state.errorMessage ?? 'Could not save');
      case AuthFormStatus.initial:
      case AuthFormStatus.loading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: _onStateChanged,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _name,
                  builder: (context, value, _) => CircleAvatar(
                    radius: 36,
                    child: Text(
                      _initial(value.text, widget.user.email),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => AuthValidators.validateName(value ?? ''),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.user.email,
                readOnly: true,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) => LoadingButton(
                  label: 'Save',
                  loading: state.status == AuthFormStatus.loading,
                  onPressed: _save,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.read<AuthCubit>().signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _initial(String name, String email) {
    final source = name.trim().isNotEmpty ? name.trim() : email.trim();
    return source.isEmpty ? '?' : source[0].toUpperCase();
  }
}
