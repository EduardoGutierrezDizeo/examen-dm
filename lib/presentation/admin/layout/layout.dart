import 'package:cuenta/presentation/admin/layout/drawer_widget.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Layout extends StatelessWidget {
  final Widget child;
  final String title;
  final String location;

  const Layout({
    super.key,
    required this.child,
    required this.title,
    this.location = '',
  });

  static const String rutaVideojuegos = '/admin/videojuegos';
  static const String rutaAgregar = '/admin/agregar';

  bool get _mostrarBarra =>
      location.startsWith(rutaVideojuegos) || location == rutaAgregar;

  int get _indiceActual => location == rutaAgregar ? 1 : 0;

  String? get _rutaAtras {
    if (location.isEmpty || location == rutaVideojuegos) return null;
    if (location.endsWith('/editar')) {
      return location.substring(0, location.length - '/editar'.length);
    }
    return rutaVideojuegos;
  }

  @override
  Widget build(BuildContext context) {
    final atras = _rutaAtras;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: atras == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Volver',
                onPressed: () => context.go(atras),
              ),
        actions: atras == null
            ? null
            : [
                Builder(
                  builder: (innerContext) => IconButton(
                    icon: const Icon(Icons.menu),
                    tooltip: 'Menú',
                    onPressed: () => Scaffold.of(innerContext).openDrawer(),
                  ),
                ),
              ],
      ),
      drawer: DrawerWidget(),
      body: child,
      bottomNavigationBar: _mostrarBarra
          ? NavigationBar(
              selectedIndex: _indiceActual,
              onDestinationSelected: (index) {
                final destino = index == 0 ? rutaVideojuegos : rutaAgregar;
                if (location != destino) context.go(destino);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports),
                  label: 'VideoJuegos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: 'Agregar',
                ),
              ],
            )
          : null,
    );
  }
}
