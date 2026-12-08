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

import 'package:google_fonts/google_fonts.dart';

const Color _kGold = Color(0xFFD4AF37);
const Color _kBlack = Color(0xFF0F0F10);
const Color _kCharcoal = Color(0xFF1A1A1A);
const Color _kGrayDark = Color(0xFF2C2C2C);
const Color _kGrayLight = Color(0xFFE0E0E0);

class IndicadorPuntos extends StatefulWidget {
  const IndicadorPuntos({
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
  State<IndicadorPuntos> createState() => _IndicadorPuntosState();
}

class _IndicadorPuntosState extends State<IndicadorPuntos> {
  @override
  Widget build(BuildContext context) {
    final puntos = widget.puntos < 0 ? 0 : widget.puntos;

    final contenido =
        (widget.compacto ?? false) ? _chip(puntos) : _tarjeta(puntos);

    return Semantics(
      label: 'Puntos acumulados: $puntos',
      button: widget.onTap != null,
      child: GestureDetector(
        onTap: widget.onTap == null ? null : () => widget.onTap!(),
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: contenido,
        ),
      ),
    );
  }

  Widget _numero(int puntos, TextStyle style) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: puntos.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) =>
          Text(value.round().toString(), style: style),
    );
  }

  Widget _chip(int puntos) {
    return Container(
      decoration: BoxDecoration(
        color: _kCharcoal,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kGold),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(width: 8),
          const Icon(Icons.star, color: _kGold, size: 16),
          Text(
            puntos.toString(),
            style: GoogleFonts.inter(
              color: _kGold,
              fontSize: 16,
              letterSpacing: 0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _tarjeta(int puntos) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_kCharcoal, _kBlack],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x66D4AF37)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AD4AF37),
            blurRadius: 25,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'PUNTOS ACUMULADOS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _kGrayLight,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 16),
          _numero(
            puntos,
            const TextStyle(
              color: _kGold,
              fontSize: 72,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x990F0F10),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _kGrayDark),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 14, color: _kGold),
                SizedBox(width: 8),
                Text(
                  '+20 pts por cita completada',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
