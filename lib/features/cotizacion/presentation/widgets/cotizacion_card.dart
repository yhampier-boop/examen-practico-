import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/entities/cotizacion_entity.dart';

class CotizacionCard extends StatelessWidget {
  final CotizacionEntity cotizacion;
  final VoidCallback? onTap;

  const CotizacionCard({
    super.key,
    required this.cotizacion,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cotizacion.imagePath.isNotEmpty &&
                File(cotizacion.imagePath).existsSync())
              Image.file(
                File(cotizacion.imagePath),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cotizacion.resumen,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (cotizacion.tecnica != null)
                    _InfoRow(
                      icon: Icons.handyman,
                      text: 'Técnica: ${cotizacion.tecnica}',
                    ),
                  if (cotizacion.material != null)
                    _InfoRow(
                      icon: Icons.category,
                      text: 'Material: ${cotizacion.material}',
                    ),
                  if (cotizacion.tienePrecio)
                    _InfoRow(
                      icon: Icons.attach_money,
                      text: _precioTexto(),
                    ),
                  if (cotizacion.tieneUbicacion)
                    _InfoRow(
                      icon: Icons.location_on,
                      text:
                          'GPS: ${cotizacion.ubicacion!.latitude.toStringAsFixed(5)}, ${cotizacion.ubicacion!.longitude.toStringAsFixed(5)}',
                    ),
                  const SizedBox(height: 8),
                  Text(
                    _fechaTexto(cotizacion.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _precioTexto() {
    final partes = <String>[];

    if (cotizacion.precioEstimadoUsd != null) {
      partes.add('USD ${cotizacion.precioEstimadoUsd!.toStringAsFixed(2)}');
    }

    if (cotizacion.precioEstimadoSoles != null) {
      partes.add('S/ ${cotizacion.precioEstimadoSoles!.toStringAsFixed(2)}');
    }

    if (partes.isEmpty) return 'Precio no detectado';

    return 'Precio estimado: ${partes.join(' | ')}';
  }

  String _fechaTexto(DateTime date) {
    final dia = date.day.toString().padLeft(2, '0');
    final mes = date.month.toString().padLeft(2, '0');
    final anio = date.year.toString();
    final hora = date.hour.toString().padLeft(2, '0');
    final minuto = date.minute.toString().padLeft(2, '0');

    return 'Registrado: $dia/$mes/$anio $hora:$minuto';
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
