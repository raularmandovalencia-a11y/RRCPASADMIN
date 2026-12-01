import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // NUEVO
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gorra.dart';
import '../providers/gorras_provider.dart';
import '../widgets/gorra_card.dart';
import 'formulario_gorra_screen.dart';

class ListaGorrasScreen extends ConsumerWidget {
  const ListaGorrasScreen({super.key});

  // Abre el formulario (vacío para agregar, o con datos para editar)
  void _abrirFormulario(BuildContext context, {Gorra? gorra}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => FormularioGorraScreen(gorra: gorra),
      ),
    );
  }

  // NUEVO: si está disponible la marca agotada (con confirmación);
  // si ya está agotada, pregunta cuántas unidades llegaron y la repone
  Future<void> _alternarAgotada(
    BuildContext context,
    WidgetRef ref,
    Gorra gorra,
  ) async {
    try {
      if (gorra.disponible) {
        final bool? confirmado = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Marcar como agotada'),
            content: Text('"${gorra.nombre}" quedará agotada y su stock '
                'pasará de ${gorra.stock} a 0.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Marcar agotada'),
              ),
            ],
          ),
        );

        if (confirmado != true) return;
        await ref.read(gorrasProvider.notifier).marcarAgotada(gorra);
      } else {
        final TextEditingController cantidad = TextEditingController();

        final bool? confirmado = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Reponer gorra'),
            content: TextField(
              controller: cantidad,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: '¿Cuántas unidades llegaron?',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Reponer'),
              ),
            ],
          ),
        );

        if (confirmado != true) return;

        final int? unidades = int.tryParse(cantidad.text.trim());
        if (unidades == null || unidades <= 0) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Escribe una cantidad mayor a 0')),
            );
          }
          return;
        }

        await ref.read(gorrasProvider.notifier).reponer(gorra, unidades);
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo actualizar: $error')),
        );
      }
    }
  }

  // Pregunta antes de eliminar, para evitar borrar por accidente
  Future<void> _confirmarEliminar(
    BuildContext context,
    WidgetRef ref,
    Gorra gorra,
  ) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Eliminar gorra'),
        content: Text('¿Seguro que quieres eliminar "${gorra.nombre}"? '
            'Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    try {
      await ref.read(gorrasProvider.notifier).eliminar(gorra.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo eliminar: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Gorra>> gorrasAsync = ref.watch(gorrasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RR Caps',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(gorrasProvider);
            },
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva gorra'),
      ),
      body: gorrasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 12),
                Text('No se pudieron cargar las gorras\n$error',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(gorrasProvider);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        data: (List<Gorra> gorras) {
          final int disponibles =
              gorras.where((Gorra g) => g.disponible).length;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      '${gorras.length} gorras · $disponibles disponibles',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 300,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.72, // NUEVO: antes 0.8, más alto para el botón
                        ),
                        itemCount: gorras.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Gorra gorra = gorras[index];
                          return GorraCard(
                            gorra: gorra,
                            // NUEVO: reemplaza a onCambiarEstado
                            onAlternarAgotada: () =>
                                _alternarAgotada(context, ref, gorra),
                            onEditar: () =>
                                _abrirFormulario(context, gorra: gorra),
                            onEliminar: () =>
                                _confirmarEliminar(context, ref, gorra),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}