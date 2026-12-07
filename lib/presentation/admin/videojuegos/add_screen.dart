import 'package:cuenta/helpers/api_exception.dart';
import 'package:cuenta/presentation/shared/error_retry_widget.dart';
import 'package:cuenta/services/admin/videojuegos/videojuegos_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AddScreen extends StatefulWidget {
  final String? id;

  const AddScreen({super.key, this.id});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombre = TextEditingController();
  final _genero = TextEditingController();
  final _plataforma = TextEditingController();
  final _calificacion = TextEditingController();
  final _precio = TextEditingController();
  final _desarrolladora = TextEditingController();
  final _paisOrigen = TextEditingController();
  final _descripcion = TextEditingController();
  final _imagen = TextEditingController();

  final List<TextEditingController> _imagenes = [];

  bool saving = false;
  String? error;

  bool loading = false;
  String? loadError;

  bool get _editando => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_editando) _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      loading = true;
      loadError = null;
    });

    try {
      final juego = await VideojuegosService.getDetail(widget.id!);
      if (!mounted) return;

      for (final controller in _imagenes) {
        controller.dispose();
      }

      setState(() {
        _nombre.text = juego.nombre;
        _genero.text = juego.genero;
        _plataforma.text = juego.plataforma;
        _calificacion.text = juego.calificacion;
        _precio.text = juego.precio;
        _desarrolladora.text = juego.desarrolladora;
        _paisOrigen.text = juego.paisOrigen;
        _descripcion.text = juego.descripcion;
        _imagen.text = juego.imagen;
        _imagenes
          ..clear()
          ..addAll(juego.imagenes.map((url) => TextEditingController(text: url)));
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = e.message;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loadError = 'Ocurrió un error inesperado.';
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _genero.dispose();
    _plataforma.dispose();
    _calificacion.dispose();
    _precio.dispose();
    _desarrolladora.dispose();
    _paisOrigen.dispose();
    _descripcion.dispose();
    _imagen.dispose();
    for (final controller in _imagenes) {
      controller.dispose();
    }
    super.dispose();
  }

  String _normalizar(String value) => value.trim().replaceAll(',', '.');

  String? _requerido(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
    return null;
  }

  String? _validarCalificacion(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
    final numero = double.tryParse(_normalizar(value));
    if (numero == null) return 'Ingresa un número válido (ej. 9.5)';
    if (numero < 0 || numero > 10) return 'Debe estar entre 0 y 10';
    return null;
  }

  String? _validarPrecio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
    final numero = double.tryParse(_normalizar(value));
    if (numero == null) return 'Ingresa un número válido (ej. 59.99)';
    if (numero < 0) return 'No puede ser negativo';
    if (numero > 999999.99) return 'El precio es demasiado alto';
    return null;
  }

  String? _validarImagenExtra(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa la URL o quita este campo';
    }
    return _validarImagen(value);
  }

  void _agregarImagen() {
    setState(() => _imagenes.add(TextEditingController()));
  }

  void _quitarImagen(int index) {
    setState(() => _imagenes.removeAt(index).dispose());
  }

  String? _validarImagen(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return null;
    final uri = Uri.tryParse(texto);
    final valida =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
    if (!valida) return 'Debe ser una URL que empiece por http:// o https://';
    return null;
  }

  Future<void> _guardar() async {
    if (saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final nombre = _nombre.text.trim();
      final imagenes = _imagenes.map((c) => c.text.trim()).toList();

      if (_editando) {
        await VideojuegosService.updateVideojuego(
          id: int.parse(widget.id!),
          nombre: nombre,
          genero: _genero.text.trim(),
          plataforma: _plataforma.text.trim(),
          calificacion: _normalizar(_calificacion.text),
          precio: _normalizar(_precio.text),
          desarrolladora: _desarrolladora.text.trim(),
          paisOrigen: _paisOrigen.text.trim(),
          descripcion: _descripcion.text.trim(),
          imagen: _imagen.text.trim(),
          imagenes: imagenes,
        );
      } else {
        await VideojuegosService.addVideojuego(
          nombre: nombre,
          genero: _genero.text.trim(),
          plataforma: _plataforma.text.trim(),
          calificacion: _normalizar(_calificacion.text),
          precio: _normalizar(_precio.text),
          desarrolladora: _desarrolladora.text.trim(),
          paisOrigen: _paisOrigen.text.trim(),
          descripcion: _descripcion.text.trim(),
          imagen: _imagen.text.trim(),
          imagenes: imagenes,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando
                ? '"$nombre" se actualizó con éxito'
                : '"$nombre" se agregó con éxito',
          ),
        ),
      );
      context.go(
        _editando ? '/admin/videojuegos/${widget.id}' : '/admin/videojuegos',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        saving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Ocurrió un error inesperado.';
        saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (loadError != null) {
      return Scaffold(
        body: ErrorRetryWidget(message: loadError!, onRetry: _cargar),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _campo(
                      controller: _nombre,
                      label: 'Nombre',
                      icon: Icons.sports_esports,
                      maxLength: 120,
                      validator: _requerido,
                    ),
                    _campo(
                      controller: _genero,
                      label: 'Género',
                      icon: Icons.category,
                      maxLength: 60,
                      validator: _requerido,
                    ),
                    _campo(
                      controller: _plataforma,
                      label: 'Plataforma',
                      icon: Icons.devices,
                      maxLength: 80,
                      validator: _requerido,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _campo(
                            controller: _calificacion,
                            label: 'Calificación (0 - 10)',
                            icon: Icons.star,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: _validarCalificacion,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _campo(
                            controller: _precio,
                            label: 'Precio (USD)',
                            icon: Icons.attach_money,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: _validarPrecio,
                          ),
                        ),
                      ],
                    ),
                    _campo(
                      controller: _desarrolladora,
                      label: 'Desarrolladora',
                      icon: Icons.business,
                      maxLength: 100,
                      validator: _requerido,
                    ),
                    _campo(
                      controller: _paisOrigen,
                      label: 'País de origen',
                      icon: Icons.public,
                      maxLength: 60,
                      validator: _requerido,
                    ),
                    _campo(
                      controller: _descripcion,
                      label: 'Descripción',
                      icon: Icons.description,
                      maxLines: 5,
                      validator: _requerido,
                    ),
                    _campo(
                      controller: _imagen,
                      label: 'Imagen (URL, opcional)',
                      icon: Icons.image,
                      maxLength: 255,
                      keyboardType: TextInputType.url,
                      validator: _validarImagen,
                    ),
                    for (var i = 0; i < _imagenes.length; i++)
                      _imagenExtra(i),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: saving ? null : _agregarImagen,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('Agregar más imágenes'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: saving ? null : _guardar,
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        saving
                            ? 'Guardando...'
                            : (_editando ? 'Guardar cambios' : 'Guardar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagenExtra(int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _campo(
            controller: _imagenes[index],
            label: 'Imagen ${index + 2} (URL)',
            icon: Icons.image,
            maxLength: 255,
            keyboardType: TextInputType.url,
            validator: _validarImagenExtra,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: IconButton(
            tooltip: 'Quitar imagen',
            onPressed: saving ? null : () => _quitarImagen(index),
            icon: const Icon(Icons.delete_outline),
          ),
        ),
      ],
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    int? maxLength,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !saving,
        maxLength: maxLength,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          counterText: '',
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}
