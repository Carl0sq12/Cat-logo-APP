import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import '../widgets/barra_navegacion.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceNavegacion = 0;
  String _categoriaSeleccionada = 'Todos';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(context),
      // COLUMN: Estructura principal vertical (sin cambios)
      body: Column(
        children: [
          // Contenido principal (se expande)
          Expanded(
            child: _buildContenidoPrincipal(),
          ),
          // Barra de navegación (altura fija, sin cambios)
          BarraNavegacion(
            indiceActual: _indiceNavegacion,
            onTap: (indice) {
              setState(() {
                _indiceNavegacion = indice;
              });
            },
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    // MEDIAQUERY: Obtener información del dispositivo (sin cambios)
    final screenWidth = MediaQuery.of(context).size.width;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          const Icon(Icons.store, color: Colors.blue),
          const SizedBox(width: 8),
          const Text(
            'Mi Tienda',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${screenWidth.toInt()}px',
              style: TextStyle(
                color: Colors.blue[700],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.black),
          onPressed: () {},
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // MODIFICADO: _buildContenidoPrincipal ahora usa LayoutBuilder
  // para decidir entre layout desktop (≥900px) y móvil (<900px)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildContenidoPrincipal() {
    // PASO 1: LayoutBuilder nos da las constraints (restricciones de tamaño)
    // del espacio disponible para este widget.
    return LayoutBuilder(
      builder: (context, constraints) {
        // PASO 2: Leemos el ancho máximo disponible
        final esDesktop = constraints.maxWidth >= 900;

        if (esDesktop) {
          // ── LAYOUT DESKTOP (≥ 900px) ─────────────────────────────────────
          // ROW con dos hijos:
          //   1. Sidebar (ancho fijo 250px)
          //   2. Contenido principal (ocupa el resto con Expanded)
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HIJO 1: Sidebar con categorías verticales
              _buildSidebar(),

              // Línea divisoria visual entre sidebar y contenido
              const VerticalDivider(width: 1),

              // HIJO 2: Expanded hace que este hijo ocupe TODO el espacio
              // que el Row tiene disponible después del sidebar (250px)
              Expanded(
                child: _buildScrollContenido(mostrarCategorias: false),
                // mostrarCategorias: false porque el sidebar ya las muestra
              ),
            ],
          );
        }

        // ── LAYOUT MÓVIL (< 900px) ────────────────────────────────────────
        // Exactamente igual que antes: scroll vertical con categorías
        // horizontales incluidas
        return _buildScrollContenido(mostrarCategorias: true);
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // NUEVO: _buildSidebar
  // Retorna el panel lateral de 250px con categorías en formato vertical.
  // Solo se muestra en desktop (≥ 900px).
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSidebar() {
    final categorias = [
      {'icono': Icons.apps_rounded,       'nombre': 'Todos'},
      {'icono': Icons.devices_rounded,    'nombre': 'Electrónica'},
      {'icono': Icons.camera_alt_rounded, 'nombre': 'Fotografía'},
      {'icono': Icons.watch_rounded,      'nombre': 'Accesorios'},
    ];

    return SizedBox(
      width: 250,           // Ancho fijo: el sidebar siempre mide 250px
      child: Material(
        color: Colors.white,  // Fondo blanco en widget Material para que los ink splashes sean visibles
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título del sidebar
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Categorías',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Una ListTile por categoría, formateada de manera moderna
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: categorias.map((cat) {
                  final name = cat['nombre'] as String;
                  final esSeleccionado = name == _categoriaSeleccionada;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Icon(
                        cat['icono'] as IconData,
                        color: esSeleccionado ? Colors.blue : Colors.grey[600],
                        size: 22,
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: esSeleccionado ? FontWeight.bold : FontWeight.w500,
                          color: esSeleccionado ? Colors.blue : Colors.black87,
                        ),
                      ),
                      selected: esSeleccionado,
                      selectedTileColor: Colors.blue.withOpacity(0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () {
                        setState(() {
                          _categoriaSeleccionada = name;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // EXTRAÍDO: El SingleChildScrollView ahora es su propio método.
  // Recibe mostrarCategorias para saber si incluir o no las chips
  // horizontales (en desktop el sidebar ya las tiene, no hace falta).
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildScrollContenido({required bool mostrarCategorias}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado (banners)
          _buildEncabezado(),
          const SizedBox(height: 20),

          // Categorías horizontales: solo en móvil
          if (mostrarCategorias) ...[
            _buildCategorias(),
            const SizedBox(height: 20),
          ],

          // Título de sección
          const Text(
            'Productos Destacados',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Grid de productos (responsivo, sin cambios)
          _buildGridProductos(),
        ],
      ),
    );
  }

  Widget _buildEncabezado() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(child: _buildBannerPrincipal()),
              const SizedBox(width: 16),
              Expanded(child: _buildBannerSecundario()),
            ],
          );
        }
        return Column(
          children: [
            _buildBannerPrincipal(),
            const SizedBox(height: 16),
            _buildBannerSecundario(),
          ],
        );
      },
    );
  }

  Widget _buildBannerPrincipal() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF3B82F6), Color(0xFF06B6D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      // STACK: Texto superpuesto sobre el fondo
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '¡Ofertas de Temporada!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Hasta 50% de descuento',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4F46E5),
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'Ver ofertas',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Icono decorativo posicionado
          Positioned(
            right: 20,
            bottom: 20,
            child: Icon(
              Icons.local_offer_rounded,
              size: 80,
              color: Colors.white.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSecundario() {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange[50]!, Colors.orange[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange[200]!, width: 1),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[500]!.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.local_shipping_rounded, size: 36, color: Colors.orange[800]),
            ),
            const SizedBox(height: 12),
            Text(
              'Envío Gratis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.orange[950],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'En compras +\$50',
              style: TextStyle(
                color: Colors.orange[800],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorias() {
    final categorias = ['Todos', 'Electrónica', 'Fotografía', 'Accesorios'];
    
    return SizedBox(
      height: 40,
      // ROW con scroll horizontal
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categorias.length,
        itemBuilder: (context, index) {
          final esSeleccionado = categorias[index] == _categoriaSeleccionada;
          return GestureDetector(
            onTap: () {
              setState(() {
                _categoriaSeleccionada = categorias[index];
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                gradient: esSeleccionado
                    ? const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: esSeleccionado ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: esSeleccionado
                    ? [
                        BoxShadow(
                          color: const Color(0xFF3B82F6).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                border: Border.all(
                  color: esSeleccionado ? Colors.transparent : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  categorias[index],
                  style: TextStyle(
                    color: esSeleccionado ? Colors.white : Colors.black87,
                    fontWeight: esSeleccionado ? FontWeight.bold : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridProductos() {
    final productosFiltrados = _categoriaSeleccionada == 'Todos'
        ? productosEjemplo
        : productosEjemplo.where((p) => p.categoria == _categoriaSeleccionada).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        int columnas;
        double childAspectRatio;
        
        if (constraints.maxWidth >= 1200) {
          columnas = 4;
          childAspectRatio = 0.75;
        } else if (constraints.maxWidth >= 900) {
          columnas = 3;
          childAspectRatio = 0.75;
        } else if (constraints.maxWidth >= 600) {
          columnas = 3;
          childAspectRatio = 0.7;
        } else {
          columnas = 2;
          childAspectRatio = 0.65;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: productosFiltrados.length,
          itemBuilder: (context, index) {
            return ProductoCard(producto: productosFiltrados[index]);
          },
        );
      },
    );
  }
}