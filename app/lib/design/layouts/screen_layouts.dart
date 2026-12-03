// DESIGN-LAYER
// Reusable presentation widgets for feature screens; no feature behavior.

import 'package:material_ui/material_ui.dart';

import '../tokens/design_tokens.dart';

/// Width at which a web preview may switch to a wide layout.
const double wideLayoutMinWidth = 720;

class DesignCard extends StatelessWidget {
  const DesignCard({required this.child, this.padding, this.onTap, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignRadius.large),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(DesignSpacing.x4),
        child: child,
      ),
    ),
  );
}

class DesignPrimaryButton extends StatelessWidget {
  const DesignPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class DesignSecondaryButton extends StatelessWidget {
  const DesignSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => icon == null
      ? OutlinedButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        );
}

class DesignTextField extends StatelessWidget {
  const DesignTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.textDirection,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    textDirection: textDirection,
    obscureText: obscureText,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      errorText: errorText,
    ),
  );
}

/// Displays prices and other numeric values in a stable left-to-right run.
class DesignNumericText extends StatelessWidget {
  const DesignNumericText(
    this.value, {
    this.style,
    this.textAlign = TextAlign.end,
    super.key,
  });

  final String value;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text(
    value,
    textDirection: TextDirection.ltr,
    textAlign: textAlign,
    style: style,
  );
}

class DesignLoadingState extends StatelessWidget {
  const DesignLoadingState({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(DesignSpacing.x8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          if (label != null) ...[
            const SizedBox(height: DesignSpacing.x3),
            Text(label!, textAlign: TextAlign.center),
          ],
        ],
      ),
    ),
  );
}

class DesignEmptyState extends StatelessWidget {
  const DesignEmptyState({
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(DesignSpacing.x8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: DesignSpacing.x4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (message != null) ...[
            const SizedBox(height: DesignSpacing.x2),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: DesignSpacing.x6),
            action!,
          ],
        ],
      ),
    ),
  );
}
