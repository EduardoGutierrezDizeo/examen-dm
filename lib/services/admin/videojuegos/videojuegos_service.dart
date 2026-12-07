import 'package:cuenta/helpers/api_exception.dart';
import 'package:cuenta/model/admin/videojuego_model.dart';
import 'package:cuenta/repository/videojuego_repositorio.dart';

class VideojuegosService {
  static Future<List<VideojuegoModel>> getVideojuegos() async {
    try {
      return await VideojuegoRepositorio().getVideojuegos();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.fromDb(e);
    }
  }

  static Future<VideojuegoModel> getDetail(String id) async {
    final videojuegoId = int.tryParse(id);

    if (videojuegoId == null) {
      throw const ApiException('Videojuego no encontrado', statusCode: 404);
    }

    try {
      final videojuego = await VideojuegoRepositorio().getVideojuego(
        videojuegoId,
      );

      if (videojuego == null) {
        throw const ApiException('Videojuego no encontrado', statusCode: 404);
      }

      return videojuego;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.fromDb(e);
    }
  }

  static Future<void> addVideojuego({
    required String nombre,
    required String genero,
    required String plataforma,
    required String calificacion,
    required String precio,
    required String desarrolladora,
    required String paisOrigen,
    required String descripcion,
    required String imagen,
    List<String> imagenes = const [],
  }) async {
    try {
      await VideojuegoRepositorio().insertVideojuego(
        nombre: nombre,
        genero: genero,
        plataforma: plataforma,
        calificacion: calificacion,
        precio: precio,
        desarrolladora: desarrolladora,
        paisOrigen: paisOrigen,
        descripcion: descripcion,
        imagen: imagen,
        imagenes: imagenes,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.fromDb(e);
    }
  }

  static Future<void> updateVideojuego({
    required int id,
    required String nombre,
    required String genero,
    required String plataforma,
    required String calificacion,
    required String precio,
    required String desarrolladora,
    required String paisOrigen,
    required String descripcion,
    required String imagen,
    List<String> imagenes = const [],
  }) async {
    try {
      await VideojuegoRepositorio().updateVideojuego(
        id: id,
        nombre: nombre,
        genero: genero,
        plataforma: plataforma,
        calificacion: calificacion,
        precio: precio,
        desarrolladora: desarrolladora,
        paisOrigen: paisOrigen,
        descripcion: descripcion,
        imagen: imagen,
        imagenes: imagenes,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.fromDb(e);
    }
  }

  static Future<void> deleteVideojuego(int id) async {
    try {
      await VideojuegoRepositorio().deleteVideojuego(id);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.fromDb(e);
    }
  }
}
