// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// HU-21: muestra el nivel de fidelidad del cliente (Bronce, Plata u Oro)
// segun sus puntos, con una barra de progreso hacia el siguiente nivel.
class NivelFidelidad extends StatefulWidget {
  const NivelFidelidad({
    super.key,
    this.width,
    this.height,
    required this.puntos,
    this.compacto,
    this.onTap,
  });

  final double? width;
  final double? height;
  final int puntos;
  final bool? compacto;
  final Future Function()? onTap;

  @override
  State<NivelFidelidad> createState() => _NivelFidelidadState();
}

class _NivelFidelidadState extends State<NivelFidelidad> {
  @override
  Widget build(BuildContext context) {
    final int puntos = widget.puntos < 0 ? 0 : widget.puntos;

    // 1. Elegir el nivel segun los puntos.
    String nivel = 'Bronce';
    Color color = const Color(0xFFCD7F32);
    int meta = 200;
    String siguiente = 'Plata';
    if (puntos >= 500) {
      nivel = 'Oro';
      color = const Color(0xFFD4AF37);
      meta = 500;
      siguiente = '';
    } else if (puntos >= 200) {
      nivel = 'Plata';
      color = const Color(0xFFC0C0C0);
      meta = 500;
      siguiente = 'Oro';
    }

    // 2. Calcular cuanto falta para el siguiente nivel.
    final double progreso = (puntos / meta).clamp(0.0, 1.0);
    final int faltan = siguiente.isEmpty ? 0 : meta - puntos;
    final String texto = siguiente.isEmpty
        ? 'Nivel maximo alcanzado'
        : 'Te faltan ' + faltan.toString() + ' pts para ' + siguiente;

    return InkWell(
      onTap: widget.onTap == null ? null : () => widget.onTap!(),
      child: Container(
        width: widget.width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.workspace_premium, color: color, size: 26),
                const SizedBox(width: 8),
                Text(
                  'Nivel ' + nivel,
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 8,
                backgroundColor: const Color(0xFF2C2C2C),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              texto,
              style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
