import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xchat/features/authentication/domain/usecases/auth_usecases.dart';
import 'package:xchat/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:xchat/features/authentication/presentation/bloc/auth_event.dart';
import 'package:xchat/features/authentication/presentation/bloc/auth_state.dart';

/// Email + password sign-in / sign-up. Only presentation state lives here
/// (text controllers, which tab is shown); everything else is the AuthBloc's.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _isSignUp = false;
  var _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    bloc.add(
      _isSignUp
          ? AuthEvent.emailSignUpRequested(email: _email.text, password: _password.text)
          : AuthEvent.emailSignInRequested(email: _email.text, password: _password.text),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              current is AuthUnauthenticated &&
              ((current.failure != null &&
                      (previous is! AuthUnauthenticated || previous.failure != current.failure)) ||
                  (current.notice != null &&
                      (previous is! AuthUnauthenticated || previous.notice != current.notice))),
          listener: (context, state) {
            final bloc = context.read<AuthBloc>();
            final unauthenticated = state as AuthUnauthenticated;
            final failure = unauthenticated.failure;
            if (failure != null) {
              _showMessage(failure.message);
              bloc.add(const AuthEvent.failureDismissed());
            }
            if (unauthenticated.notice == AuthNotice.confirmEmail) {
              _showMessage('We sent you a confirmation link. Confirm your email, then sign in.');
              setState(() => _isSignUp = false);
              bloc.add(const AuthEvent.noticeDismissed());
            }
          },
          builder: (context, state) {
            final busy = state is AuthUnauthenticated && state.isBusy;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isSignUp ? 'Create your account' : 'Welcome back',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _password,
                          obscureText: _hidePassword,
                          autofillHints: [
                            _isSignUp ? AutofillHints.newPassword : AutofillHints.password,
                          ],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => busy ? null : _submit(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            helperText: _isSignUp ? 'At least $minPasswordLength characters' : null,
                            suffixIcon: IconButton(
                              tooltip: _hidePassword ? 'Show password' : 'Hide password',
                              icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
                              onPressed: () => setState(() => _hidePassword = !_hidePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: busy ? null : _submit,
                          child: busy
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(_isSignUp ? 'Create account' : 'Sign in'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: busy ? null : () => setState(() => _isSignUp = !_isSignUp),
                          child: Text(
                            _isSignUp ? 'I already have an account' : 'New here? Create an account',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
