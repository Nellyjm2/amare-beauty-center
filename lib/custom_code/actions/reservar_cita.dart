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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> reservarCita(
  String dateKey,
  String timeStr,
  DocumentReference servicioRef,
  DocumentReference usuarioRef,
  String nombreUsuario,
) async {
  final db = FirebaseFirestore.instance;

  // CONFIGURACION DEL SALON
  const int blockMinutes = 30;
  const int horaApertura = 9 * 60;
  const int horaCierre = 17 * 60;

  String dosDigitos(int numero) {
    return numero.toString().padLeft(2, '0');
  }

  // 1. VERIFICAR USUARIO AUTENTICADO

  final usuario = FirebaseAuth.instance.currentUser;

  if (usuario == null) {
    return 'ERROR_USUARIO';
  }

  // Se asume que el ID del documento users
  // coincide con el UID de Firebase Auth.
  if (usuarioRef.id != usuario.uid) {
    return 'ERROR_USUARIO';
  }

  // 2. VALIDAR FECHA

  final formatoFecha = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  if (!formatoFecha.hasMatch(dateKey)) {
    return 'FECHA_INVALIDA';
  }

  final fecha = DateTime.tryParse(
    '${dateKey}T12:00:00Z',
  );

  if (fecha == null) {
    return 'FECHA_INVALIDA';
  }

  final fechaValidada = '${fecha.year}-'
      '${dosDigitos(fecha.month)}-'
      '${dosDigitos(fecha.day)}';

  if (fechaValidada != dateKey) {
    return 'FECHA_INVALIDA';
  }

  // 3. VALIDAR HORA

  final formatoHora = RegExp(
    r'^([01]\d|2[0-3]):(00|30)$',
  );

  if (!formatoHora.hasMatch(timeStr)) {
    return 'HORA_INVALIDA';
  }

  final partesHora = timeStr.split(':');

  final startMinute = int.parse(partesHora[0]) * 60 + int.parse(partesHora[1]);

  // 4. OBTENER FECHA Y HORA DE COSTA RICA

  final ahoraCR = DateTime.now().toUtc().subtract(const Duration(hours: 6));

  final hoy = '${ahoraCR.year}-'
      '${dosDigitos(ahoraCR.month)}-'
      '${dosDigitos(ahoraCR.day)}';

  final minutoActual = ahoraCR.hour * 60 + ahoraCR.minute;

  // Impedir reservaciones en el pasado.
  if (dateKey.compareTo(hoy) < 0 ||
      (dateKey == hoy && startMinute <= minutoActual)) {
    return 'HORARIO_PASADO';
  }

  // 5. CREAR REFERENCIA DE LA CITA

  final citaRef = db.collection('appointments').doc();

  try {
    // 6. INICIAR TRANSACCION DE FIRESTORE

    return await db.runTransaction<String>(
      (transaction) async {
        // CONSULTAR SERVICIO

        final servicioDoc = await transaction.get(servicioRef);

        if (!servicioDoc.exists) {
          throw StateError('SERVICIO_INVALIDO');
        }

        final servicio = servicioDoc.data();

        if (servicio is! Map<String, dynamic>) {
          throw StateError('SERVICIO_INVALIDO');
        }

        if (servicio['is_active'] != true) {
          throw StateError('SERVICIO_INVALIDO');
        }

        // OBTENER DURACION

        final duracion = servicio['duration_minutes'];

        if (duracion is! int || duracion <= 0 || duracion % blockMinutes != 0) {
          throw StateError('DURACION_INVALIDA');
        }

        // 7. VALIDAR HORARIO DE ATENCION

        if (startMinute < horaApertura || startMinute + duracion > horaCierre) {
          throw StateError('HORARIO_INVALIDO');
        }

        // 8. CALCULAR BLOQUES NECESARIOS

        final cantidadBloques = duracion ~/ blockMinutes;

        final referencias = <DocumentReference>[];
        final documentos = <DocumentSnapshot>[];
        final slotIds = <String>[];

        // 9. LEER TODOS LOS BLOQUES

        for (int i = 0; i < cantidadBloques; i++) {
          final minuto = startMinute + (i * blockMinutes);

          final slotId = '${dateKey}_$minuto';

          final referencia = db.collection('slots').doc(slotId);

          final documento = await transaction.get(referencia);

          referencias.add(referencia);
          documentos.add(documento);
          slotIds.add(slotId);
        }

        // 10. COMPROBAR DISPONIBILIDAD

        for (int i = 0; i < documentos.length; i++) {
          final documento = documentos[i];

          // Si no existe, el bloque esta libre.
          if (!documento.exists) {
            continue;
          }

          final slot = documento.data();

          if (slot is! Map<String, dynamic>) {
            throw StateError('OCUPADO');
          }

          final minutoEsperado = startMinute + (i * blockMinutes);

          // Si esta deshabilitado u ocupado,
          // rechazar la reservacion.
          if (slot['is_enabled'] != true ||
              slot['appointment_ref'] != null ||
              slot['date_key'] != dateKey ||
              slot['start_minute'] != minutoEsperado) {
            throw StateError('OCUPADO');
          }
        }

        // 11. PREPARAR DATOS DE LA CITA

        // Medianoche en Costa Rica equivale
        // a las 06:00 UTC.
        final fechaCita = DateTime.utc(
          fecha.year,
          fecha.month,
          fecha.day,
          6,
        );

        // 12. CREAR DOCUMENTO DE LA CITA

        transaction.set(citaRef, {
          'user_ref': usuarioRef,
          'service_ref': servicioRef,
          'user_name': nombreUsuario,
          'service_name': servicio['name'] ?? '',
          'price_snapshot': servicio['price'] ?? 0,
          'date': Timestamp.fromDate(fechaCita),
          'time_slot': timeStr,
          'status': 'confirmada',
          'created_at': FieldValue.serverTimestamp(),

          // Datos para controlar la agenda.
          'date_key': dateKey,
          'start_minute': startMinute,
          'duration_minutes_snapshot': duracion,
          'slot_ids': slotIds,
        });

        // 13. BLOQUEAR LOS HORARIOS RESERVADOS

        for (int i = 0; i < referencias.length; i++) {
          final referencia = referencias[i];
          final documento = documentos[i];

          final minuto = startMinute + (i * blockMinutes);

          if (documento.exists) {
            // Si el bloque existe, actualizarlo.
            transaction.update(referencia, {
              'appointment_ref': citaRef,
            });
          } else {
            // Si no existe, crearlo ocupado.
            transaction.set(referencia, {
              'date_key': dateKey,
              'start_minute': minuto,
              'is_enabled': true,
              'appointment_ref': citaRef,
            });
          }
        }

        // 14. CONFIRMAR RESULTADO

        return 'OK:${citaRef.id}';
      },
    );
  } on FirebaseException catch (error) {
    if (error.code == 'permission-denied') {
      return 'SIN_PERMISOS';
    }

    if (error.code == 'unavailable') {
      return 'SIN_CONEXION';
    }

    return 'ERROR_FIRESTORE:${error.code}';
  } on StateError catch (error) {
    return error.message.toString();
  } catch (error) {
    return 'ERROR_RESERVA';
  }
}
