part of 'store_support_cubit.dart';

enum StoreSupportStatus { loading, ready, sending, failure }

/// Immutable view model for the store support chat screen.
final class StoreSupportState {
  const StoreSupportState({
    this.status = StoreSupportStatus.loading,
    this.messages = const [],
    this.errorMessage,
  });

  final StoreSupportStatus status;
  final List<StoreSupportMessage> messages;
  final String? errorMessage;

  StoreSupportState copyWith({
    StoreSupportStatus? status,
    List<StoreSupportMessage>? messages,
    String? Function()? errorMessage,
  }) =>
      StoreSupportState(
        status: status ?? this.status,
        messages: messages ?? this.messages,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
