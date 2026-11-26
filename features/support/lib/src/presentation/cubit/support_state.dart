part of 'support_cubit.dart';

enum SupportStatus { loading, ready, sending, failure }

/// Immutable view model for the support chat screen.
final class SupportState {
  const SupportState({
    this.status = SupportStatus.loading,
    this.messages = const [],
    this.errorMessage,
  });

  final SupportStatus status;
  final List<SupportMessage> messages;
  final String? errorMessage;

  SupportState copyWith({
    SupportStatus? status,
    List<SupportMessage>? messages,
    String? Function()? errorMessage,
  }) =>
      SupportState(
        status: status ?? this.status,
        messages: messages ?? this.messages,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
