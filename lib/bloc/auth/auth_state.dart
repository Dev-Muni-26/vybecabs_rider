
import 'package:equatable/equatable.dart';
import 'package:vybecabs_rider/main.dart';


class AuthState extends Equatable {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState._({required this.status, this.errorMessage});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);
  const AuthState.authenticated() : this._(status: AuthStatus.authenticated);
  const AuthState.unauthenticated()
      : this._(status: AuthStatus.unauthenticated);
  const AuthState.loading() : this._(status: AuthStatus.loading);
  const AuthState.error(String message)
      : this._(status: AuthStatus.error, errorMessage: message);

  @override
  List<Object?> get props => [status, errorMessage];
}
