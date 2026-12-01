import 'package:flutter/material.dart';
import '../models/gorra.dart';

// Convierte 60000 en $60.000
String formatearPrecio(int precio) {
  final String texto = precio.toString().replaceAll(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        '.',
      );
  return '\$$texto';
}

class GorraCard extends StatelessWidget {
  const GorraCard({
    super.key,
    required this.gorra,
    required this.onAlternarAgotada, // NUEVO: reemplaza a onCambiarEstado
    required this.onEditar,
    required this.onEliminar,
  });

  final Gorra gorra;
  final VoidCallback onAlternarAgotada; // NUEVO
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;
    final TextTheme textos = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colores.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _FotoGorra(gorra: gorra)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gorra.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textos.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatearPrecio(gorra.precio),
                  style: textos.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _EtiquetaEstado(disponible: gorra.disponible),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Stock: ${gorra.stock}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textos.bodySmall?.copyWith(
                          color: colores.onSurfaceVariant,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Más opciones',
                      onSelected: (String opcion) {
                        if (opcion == 'editar') onEditar();
                        if (opcion == 'eliminar') onEliminar();
                      },
                      itemBuilder: (BuildContext context) => const [
                        PopupMenuItem<String>(
                          value: 'editar',
                          child: Text('Editar'),
                        ),
                        PopupMenuItem<String>(
                          value: 'eliminar',
                          child: Text('Eliminar'),
                        ),
                      ],
                    ),
                  ],
                ),
                // NUEVO: botón de agotada / reponer (reemplaza al interruptor)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: gorra.disponible
                        ? OutlinedButton.icon(
                            onPressed: onAlternarAgotada,
                            icon: const Icon(Icons.block, size: 18),
                            label: const Text('Marcar agotada'),
                          )
                        : FilledButton.tonalIcon(
                            onPressed: onAlternarAgotada,
                            icon: const Icon(Icons.add_box_outlined, size: 18),
                            label: const Text('Reponer'),
                          ),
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

class _FotoGorra extends StatelessWidget {
  const _FotoGorra({required this.gorra});

  final Gorra gorra;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;

    final Widget marcador = Container(
      color: colores.surfaceContainerHighest,
      child: Icon(
        Icons.checkroom_outlined,
        size: 48,
        color: colores.onSurfaceVariant,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        gorra.imagen1.isEmpty
            ? marcador
            : Image.network(
                gorra.imagen1,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) =>
                    marcador,
              ),
        if (!gorra.disponible)
          Container(
            color: Colors.black.withValues(alpha: 0.4),
            alignment: Alignment.center,
            child: const Text(
              'AGOTADA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
        if (gorra.promocion.isNotEmpty)
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colores.tertiary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                gorra.promocion,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colores.onTertiary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EtiquetaEstado extends StatelessWidget {
  const _EtiquetaEstado({required this.disponible});

  final bool disponible;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colores = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: disponible ? colores.primaryContainer : colores.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        disponible ? 'Disponible' : 'Agotada',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: disponible
              ? colores.onPrimaryContainer
              : colores.onErrorContainer,
        ),
      ),
    );
  }
}