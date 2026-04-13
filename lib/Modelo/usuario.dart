import 'package:hive/hive.dart';
part 'usuario.g.dart';

@HiveType(typeId: 1)
class Usuario extends HiveObject {
  @HiveField(0)
  String nombre;

  @HiveField(1)
  String username;

  @HiveField(2)
  String password;

  @HiveField(3)
  bool esAdmin;

  Usuario({
    required this.nombre,
    required this.username,
    required this.password,
    this.esAdmin = false,
  });
}
