import 'package:material_ui/material_ui.dart';

import 'friendly_error.dart';
import 'midnight.dart';

/// Full-area failure state: the message and a retry button. Screens show
/// this wherever a load can fail, so a user is never left with only text.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: Midnight.muted),
            const SizedBox(height: 10),
            Text(
              friendlyError(message),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Midnight.muted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const Key('error-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Midnight.ink,
                side: BorderSide(color: Midnight.line),
                shape: const StadiumBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
