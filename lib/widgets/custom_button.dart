import 'package:flutter/material.dart';

/// Widget reutilizable para botones principales de ancho completo en LilaPet.
/// Soporta estados habilitado/deshabilitado (onPressed null), ícono opcional
/// y personalización de color de fondo (como el rojo de cierre de sesión).
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        // Aplica color personalizado si se recibe; de lo contrario usa el tema global (AppTheme)
        style: backgroundColor != null
            ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
            : null,
        icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
        label: Text(text),
      ),
    );
  }
}