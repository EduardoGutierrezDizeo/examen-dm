import 'package:cuenta/database/database_helper.dart';
import 'package:cuenta/model/admin/videojuego_model.dart';

class VideojuegoRepositorio {
  // Crea la tabla de imágenes adicionales si todavía no existe.
  Future<void> _asegurarTablaImagenes(dynamic db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS videojuego_imagen ('
      'id INT AUTO_INCREMENT PRIMARY KEY, '
      'videojuego_id INT NOT NULL, '
      'url VARCHAR(255) NOT NULL, '
      'INDEX idx_videojuego_imagen (videojuego_id)'
      ') ENGINE=InnoDB DEFAULT CHARSET=utf8mb4',
    );
  }

  Future<List<VideojuegoModel>> getVideojuegos() async {
    final db = await DatabaseHelper().database;
    final result = await db.execute('SELECT * FROM videojuego ORDER BY nombre');

    return result.rows.map((row) => VideojuegoModel.fromJson(row.assoc())).toList();
  }

  Future<VideojuegoModel?> getVideojuego(int id) async {
    final db = await DatabaseHelper().database;
    final result = await db.execute(
      'SELECT * FROM videojuego WHERE id = :id',
      {'id': id},
    );

    if (result.rows.isEmpty) return null;

    final fila = Map<String, dynamic>.from(result.rows.first.assoc());
    final dlcs = await db.execute(
      'SELECT nombre, imagen FROM dlc WHERE videojuego_id = :id ORDER BY id',
      {'id': id},
    );
    fila['dlcs'] = dlcs.rows.map((row) => row.assoc()).toList();

    await _asegurarTablaImagenes(db);
    final imagenes = await db.execute(
      'SELECT url FROM videojuego_imagen WHERE videojuego_id = :id ORDER BY id',
      {'id': id},
    );
    fila['imagenes'] = imagenes.rows.map((row) => row.assoc()).toList();

    return VideojuegoModel.fromJson(fila);
  }

  Future<void> insertVideojuego({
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
    final db = await DatabaseHelper().database;

    // Antes de la transacción: CREATE TABLE confirma cualquier transacción abierta.
    await _asegurarTablaImagenes(db);

    // O se guarda el juego con todas sus imágenes, o no se guarda nada.
    await db.transactional((conn) async {
      final result = await conn.execute(
        'INSERT INTO videojuego '
        '(nombre, genero, plataforma, calificacion, precio, desarrolladora, '
        'pais_origen, descripcion, imagen) '
        'VALUES (:nombre, :genero, :plataforma, :calificacion, :precio, '
        ':desarrolladora, :pais_origen, :descripcion, :imagen)',
        {
          'nombre': nombre,
          'genero': genero,
          'plataforma': plataforma,
          'calificacion': calificacion,
          'precio': precio,
          'desarrolladora': desarrolladora,
          'pais_origen': paisOrigen,
          'descripcion': descripcion,
          'imagen': imagen,
        },
      );

      final videojuegoId = result.lastInsertID.toInt();

      for (final url in imagenes) {
        await conn.execute(
          'INSERT INTO videojuego_imagen (videojuego_id, url) '
          'VALUES (:videojuego_id, :url)',
          {'videojuego_id': videojuegoId, 'url': url},
        );
      }
    });
  }
}
