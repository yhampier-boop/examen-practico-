import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProductDetailPage extends StatelessWidget {
  final int productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    final productName = 'Producto $productId';

    final productContext = '''
Producto ID: $productId
Nombre: $productName
Contexto: El usuario está viendo el detalle de este producto artesanal.
''';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle Producto'),
      ),

      body: Center(
        child: Text('Producto ID: $productId'),
      ),

      // LAB 19 - Botón Tupac
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Tupac'),
        onPressed: () {
          context.push(
            '/chat',
            extra: {
              'productName': productName,
              'productContext': productContext,
            },
          );
        },
      ),
    );
  }
}