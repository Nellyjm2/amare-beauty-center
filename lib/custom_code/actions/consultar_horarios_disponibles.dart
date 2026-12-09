// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the `</>` button on the right!

import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<String>> consultarHorariosDisponibles(
  String dateKey,
  DocumentReference servicioRef,
) async {
  final db = FirebaseFirestore.instance;

  // CONFIGURACION DEL SALON
  const int blockMinutes = 30;
  const int horaApertura = 9 * 60;
  const int horaCierre = 17 * 60;

  String dosDigitos(int numero) {
    return numero.toString().padLeft(2, '0');
  }

  // 1. VALIDAR LA FECHA

  final formatoFecha = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  if (!formatoFecha.hasMatch(dateKey)) {
    return [];
  }

  final fecha = DateTime.tryParse(
    '${dateKey}T12:00:00Z',
  );

  if (fecha == null) {
    return [];
  }

  final fechaValidada = '${fecha.year}-'
      '${dosDigitos(fecha.month)}-'
      '${dosDigitos(fecha.day)}';

  if (fechaValidada != dateKey) {
    return [];
  }

  // 2. OBTENER FECHA Y HORA ACTUAL DE COSTA RICA

  final ahoraCR = DateTime.now().toUtc().subtract(const Duration(hours: 6));

  final hoy = '${ahoraCR.year}-'
      '${dosDigitos(ahoraCR.month)}-'
      '${dosDigitos(ahoraCR.day)}';

  final minutoActual = ahoraCR.hour * 60 + ahoraCR.minute;

  // No permitir fechas anteriores.
  if (dateKey.compareTo(hoy) < 0) {
    return [];
  }

  // 3. CONSULTAR EL SERVICIO

  final servicioDoc = await servicioRef.get();

  if (!servicioDoc.exists) {
    return [];
  }

  final servicio = servicioDoc.data();

  if (servicio is! Map<String, dynamic>) {
    return [];
  }

  // Verificar que el servicio este activo.
  if (servicio['is_active'] != true) {
    return [];
  }

  final duracion = servicio['duration_minutes'];

  // La duracion debe ser multiplo de 30.
  if (duracion is! int || duracion <= 0 || duracion % blockMinutes != 0) {
    return [];
  }

  final bloquesNecesarios = duracion ~/ blockMinutes;

  // 4. CONSULTAR BLOQUES OCUPADOS EN FIRESTORE

  final resultado =
      await db.collection('slots').where('date_key', isEqualTo: dateKey).get();

  final bloquesOcupados = <int>{};

  for (final documento in resultado.docs) {
    final slot = documento.data();

    final minuto = slot['start_minute'];

    if (minuto is! int) {
      continue;
    }

    // Comprobar el identificador del documento.
    final idEsperado = '${dateKey}_$minuto';

    if (documento.id != idEsperado) {
      continue;
    }

    // Determinar si el bloque esta ocupado
    // o deshabilitado por administracion.
    final habilitado = slot['is_enabled'] == true;

    final reservado = slot['appointment_ref'] != null;

    if (!habilitado || reservado) {
      bloquesOcupados.add(minuto);
    }
  }

  // 5. GENERAR AUTOMATICAMENTE LOS HORARIOS

  final disponibles = <String>[];

  for (int inicio = horaApertura;
      inicio + duracion <= horaCierre;
      inicio += blockMinutes) {
    // No mostrar horas que ya pasaron.
    if (dateKey == hoy && inicio <= minutoActual) {
      continue;
    }

    bool horarioLibre = true;

    // 6. VERIFICAR BLOQUES CONSECUTIVOS

    for (int i = 0; i < bloquesNecesarios; i++) {
      final minuto = inicio + (i * blockMinutes);

      if (bloquesOcupados.contains(minuto)) {
        horarioLibre = false;
        break;
      }
    }

    // 7. AGREGAR HORARIO DISPONIBLE

    if (horarioLibre) {
      final horas = dosDigitos(inicio ~/ 60);
      final minutos = dosDigitos(inicio % 60);

      disponibles.add('$horas:$minutos');
    }
  }

  // 8. DEVOLVER LA LISTA DE HORARIOS

  return disponibles;
}
