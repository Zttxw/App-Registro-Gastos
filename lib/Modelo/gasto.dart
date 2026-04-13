import 'package:hive/hive.dart';

part 'gasto.g.dart';

@HiveType(typeId: 0)
class Gasto extends HiveObject {
  @HiveField(0)
  String concepto;

  @HiveField(1)
  double monto;

  @HiveField(2)
  String categoria;

  @HiveField(3)
  DateTime fecha;

  @HiveField(4)
  String idUsuario;

  Gasto({
    required this.concepto,
    required this.monto,
    required this.categoria,
    required this.fecha,
    required this.idUsuario,
  });
}
