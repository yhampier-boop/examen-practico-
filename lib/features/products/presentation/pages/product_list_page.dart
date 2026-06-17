import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../../../auth/presentation/controllers/firebase_auth_controller.dart';
import '../../../camera/presentation/pages/camera_page.dart';
import '../../../location/presentation/pages/location_page.dart';
import '../../../ai_chat/presentation/pages/chat_page.dart';
import '../../../cotizacion/presentation/pages/cotizacion_page.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  String _categoriaSeleccionada = 'Todos';

  final List<String> _categorias = const [
    'Todos',
    'Ropa',
    'Chullos',
    'Anillos',
    'Mantas',
    'Cerámica',
    'Otros',
  ];

  Stream<QuerySnapshot<Map<String, dynamic>>> _productosStream() {
    return FirebaseFirestore.instance.collection('productos').snapshots();
  }

  Future<void> _agregarProductoDemo(BuildContext context) async {
    await FirebaseFirestore.instance.collection('productos').add({
      'nombre': 'Chullo andino',
      'categoria': 'Chullos',
      'precio': 85.50,
      'stock': 12,
      'artesano': 'María Quispe',
      'origen': 'Cusco',
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto agregado a Firestore'),
        ),
      );
    }
  }

  void _abrirTupacIA(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ChatPage(),
      ),
    );
  }

  void _abrirCotizacion(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CotizacionPage(),
      ),
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filtrarProductos(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> productos,
  ) {
    if (_categoriaSeleccionada == 'Todos') {
      return productos;
    }

    return productos.where((doc) {
      final data = doc.data();
      final categoria = data['categoria']?.toString().toLowerCase() ?? '';
      return categoria == _categoriaSeleccionada.toLowerCase();
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentFirebaseUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.smart_toy_outlined),
        label: const Text('Tupac IA'),
        onPressed: () => _abrirTupacIA(context),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
        title: const Text('Artesanías Andinas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.price_check),
            tooltip: 'Cotizar artesanía',
            onPressed: () => _abrirCotizacion(context),
          ),
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined),
            tooltip: 'Abrir asistente Tupac',
            onPressed: () => _abrirTupacIA(context),
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            tooltip: 'Tomar foto de artesanía',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CameraPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Abrir mapa GPS',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LocationPage(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Agregar producto demo',
            onPressed: () => _agregarProductoDemo(context),
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await ref.read(firebaseAuthControllerProvider.notifier).signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _productosStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorCard(error: snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final productos = snapshot.data?.docs ?? [];
          final productosFiltrados = _filtrarProductos(productos);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _UserHeader(
                name: user?.displayName ?? 'Usuario autenticado',
                email: user?.email ?? 'Sin correo',
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B4513),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _abrirTupacIA(context),
                  icon: const Icon(Icons.smart_toy_outlined),
                  label: const Text(
                    'Abrir Tupac IA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _abrirCotizacion(context),
                  icon: const Icon(Icons.price_check),
                  label: const Text(
                    'Crear cotización con IA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Explora productos',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A2C16),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${productosFiltrados.length} producto(s) encontrados',
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              _CategorySection(
                categorias: _categorias,
                seleccionada: _categoriaSeleccionada,
                onSelected: (categoria) {
                  setState(() {
                    _categoriaSeleccionada = categoria;
                  });
                },
              ),
              const SizedBox(height: 22),
              if (productos.isEmpty)
                _EmptyProductsCard(
                  onAdd: () => _agregarProductoDemo(context),
                )
              else if (productosFiltrados.isEmpty)
                _NoCategoryProductsCard(
                  categoria: _categoriaSeleccionada,
                )
              else
                ...productosFiltrados.map((doc) {
                  final data = doc.data();

                  return _ProductCard(
                    nombre: data['nombre']?.toString() ?? 'Sin nombre',
                    categoria: data['categoria']?.toString() ?? 'Sin categoría',
                    artesano: data['artesano']?.toString() ?? 'Sin artesano',
                    origen: data['origen']?.toString() ?? 'Sin origen',
                    stock: data['stock']?.toString() ?? '0',
                    precio: data['precio']?.toString() ?? '0',
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF8B4513),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              color: Color(0xFF8B4513),
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bienvenido',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.categorias,
    required this.seleccionada,
    required this.onSelected,
  });

  final List<String> categorias;
  final String seleccionada;
  final ValueChanged<String> onSelected;

  IconData _iconForCategory(String categoria) {
    switch (categoria) {
      case 'Ropa':
        return Icons.checkroom;
      case 'Chullos':
        return Icons.hiking;
      case 'Anillos':
        return Icons.diamond_outlined;
      case 'Mantas':
        return Icons.bed_outlined;
      case 'Cerámica':
        return Icons.local_florist_outlined;
      case 'Otros':
        return Icons.category_outlined;
      default:
        return Icons.apps;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categorias.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final categoria = categorias[index];
          final selected = categoria == seleccionada;

          return ChoiceChip(
            selected: selected,
            avatar: Icon(
              _iconForCategory(categoria),
              size: 18,
              color: selected ? Colors.white : const Color(0xFF8B4513),
            ),
            label: Text(categoria),
            selectedColor: const Color(0xFF8B4513),
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF8B4513),
              fontWeight: FontWeight.w600,
            ),
            side: const BorderSide(
              color: Color(0xFF8B4513),
            ),
            onSelected: (_) => onSelected(categoria),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.nombre,
    required this.categoria,
    required this.artesano,
    required this.origen,
    required this.stock,
    required this.precio,
  });

  final String nombre;
  final String categoria;
  final String artesano;
  final String origen;
  final String stock;
  final String precio;

  IconData _iconForCategory(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'ropa':
        return Icons.checkroom;
      case 'chullos':
        return Icons.hiking;
      case 'anillos':
        return Icons.diamond_outlined;
      case 'mantas':
        return Icons.bed_outlined;
      case 'cerámica':
      case 'ceramica':
        return Icons.local_florist_outlined;
      default:
        return Icons.shopping_bag;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE8D6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                _iconForCategory(categoria),
                color: const Color(0xFF8B4513),
                size: 34,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3D2412),
                    ),
                  ),
                  const SizedBox(height: 5),
                  _InfoLine(
                    icon: Icons.category_outlined,
                    text: categoria,
                  ),
                  _InfoLine(
                    icon: Icons.person_outline,
                    text: artesano,
                  ),
                  _InfoLine(
                    icon: Icons.location_on_outlined,
                    text: origen,
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Stock: $stock',
                          style: const TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'S/. $precio',
                        style: const TextStyle(
                          color: Color(0xFF8B4513),
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: Colors.grey,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProductsCard extends StatelessWidget {
  const _EmptyProductsCard({
    required this.onAdd,
  });

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 50,
              color: Color(0xFF8B4513),
            ),
            const SizedBox(height: 12),
            const Text(
              'No hay productos registrados en Firestore.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Agregar producto demo'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoCategoryProductsCard extends StatelessWidget {
  const _NoCategoryProductsCard({
    required this.categoria,
  });

  final String categoria;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(
              Icons.search_off,
              size: 50,
              color: Color(0xFF8B4513),
            ),
            const SizedBox(height: 12),
            Text(
              'No hay productos en la categoría "$categoria".',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.error,
  });

  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Error al cargar productos: $error',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
