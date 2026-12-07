import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Registro de transacciones de puntos (ganados y canjeados) por usuario
class PointsTransactionsRecord extends FirestoreRecord {
  PointsTransactionsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "user_ref" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "tipo" field.
  String? _tipo;
  String get tipo => _tipo ?? '';
  bool hasTipo() => _tipo != null;

  // "puntos" field.
  int? _puntos;
  int get puntos => _puntos ?? 0;
  bool hasPuntos() => _puntos != null;

  // "descripcion" field.
  String? _descripcion;
  String get descripcion => _descripcion ?? '';
  bool hasDescripcion() => _descripcion != null;

  // "fecha" field.
  DateTime? _fecha;
  DateTime? get fecha => _fecha;
  bool hasFecha() => _fecha != null;

  void _initializeFields() {
    _userRef = snapshotData['user_ref'] as DocumentReference?;
    _tipo = snapshotData['tipo'] as String?;
    _puntos = castToType<int>(snapshotData['puntos']);
    _descripcion = snapshotData['descripcion'] as String?;
    _fecha = snapshotData['fecha'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('points_transactions');

  static Stream<PointsTransactionsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => PointsTransactionsRecord.fromSnapshot(s));

  static Future<PointsTransactionsRecord> getDocumentOnce(
          DocumentReference ref) =>
      ref.get().then((s) => PointsTransactionsRecord.fromSnapshot(s));

  static PointsTransactionsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      PointsTransactionsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static PointsTransactionsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      PointsTransactionsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'PointsTransactionsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is PointsTransactionsRecord &&
      reference.path == other.reference.path;
}

Map<String, dynamic> createPointsTransactionsRecordData({
  DocumentReference? userRef,
  String? tipo,
  int? puntos,
  String? descripcion,
  DateTime? fecha,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'user_ref': userRef,
      'tipo': tipo,
      'puntos': puntos,
      'descripcion': descripcion,
      'fecha': fecha,
    }.withoutNulls,
  );

  return firestoreData;
}

class PointsTransactionsRecordDocumentEquality
    implements Equality<PointsTransactionsRecord> {
  const PointsTransactionsRecordDocumentEquality();

  @override
  bool equals(PointsTransactionsRecord? e1, PointsTransactionsRecord? e2) {
    return e1?.userRef == e2?.userRef &&
        e1?.tipo == e2?.tipo &&
        e1?.puntos == e2?.puntos &&
        e1?.descripcion == e2?.descripcion &&
        e1?.fecha == e2?.fecha;
  }

  @override
  int hash(PointsTransactionsRecord? e) => const ListEquality()
      .hash([e?.userRef, e?.tipo, e?.puntos, e?.descripcion, e?.fecha]);

  @override
  bool isValidKey(Object? o) => o is PointsTransactionsRecord;
}
