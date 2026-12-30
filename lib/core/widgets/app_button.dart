import 'package:material_ui/material_ui.dart';

enum AppButtonType { primary, secondary, text }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final AppButtonType type;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.type = AppButtonType.primary,
  });

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon != null)
          Icon(icon, size: 20),

        if (isLoading || icon != null) const SizedBox(width: 10),

        Flexible(
          child: Text(
            isLoading ? 'Memproses...' : label,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );

    Widget button;

    switch (type) {
      case AppButtonType.primary:
        button = FilledButton(
          onPressed: callback,
          style: style,
          child: content,
        );
        break;

      case AppButtonType.secondary:
        button = OutlinedButton(
          onPressed: callback,
          style: style,
          child: content,
        );
        break;

      case AppButtonType.text:
        button = TextButton(onPressed: callback, style: style, child: content);
        break;
    }

    return SizedBox(width: fullWidth ? double.infinity : null, child: button);
  }
}
