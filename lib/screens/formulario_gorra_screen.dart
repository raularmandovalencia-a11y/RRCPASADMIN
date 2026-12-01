import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/gorra.dart';
import '../providers/gorras_provider.dart';

// NUEVO: todo este archivo es nuevo
// Sirve para agregar una gorra (gorra == null) o para editarla (gorra != null)
class FormularioGorraScreen extends ConsumerStatefulWidget {
  const FormularioGorraScreen({super.key, this.gorra});

  final Gorra? gorra;

  @override
  ConsumerState<FormularioGorraScreen> createState() =>
      _FormularioGorraScreenState();
}

class _FormularioGorraScreenState extends ConsumerState<FormularioGorraScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _stock;
  late final TextEditingController _categoria;
  late final TextEditingController _descripcion;
  late final TextEditingController _promocion;
  late bool _disponible;
  bool _guardando = false;

  bool get _esEdicion => widget.gorra != null;

  @override
  void initState() {
    super.initState();
    final Gorra? g = widget.gorra;
    _nombre = TextEditingController(text: g?.nombre ?? '');
    _precio = TextEditingController(text: g?.precio.toString() ?? '');
    _stock = TextEditingController(text: g?.stock.toString() ?? '');
    _categoria = TextEditingController(text: g?.categoria ?? '');
    _descripcion = TextEditingController(text: g?.descripcion ?? '');
    _promocion = TextEditingController(text: g?.promocion ?? '');
    _disponible = g?.disponible ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _stock.dispose();
    _categoria.dispose();
    _descripcion.dispose();
    _promocion.dispose();
    super.dispose();
  }

  String? _obligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Este campo es obligatorio';
    return null;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final GorrasNotifier notifier = ref.read(gorrasProvider.notifier);

      if (_esEdicion) {
        await notifier.editar(
          id: widget.gorra!.id,
          nombre: _nombre.text.trim(),
          precio: int.parse(_precio.text.trim()),
          stock: int.parse(_stock.text.trim()),
          categoria: _categoria.text.trim(),
          descripcion: _descripcion.text.trim(),
          promocion: _promocion.text.trim(),
          disponible: _disponible,
        );
      } else {
        await notifier.agregar(
          nombre: _nombre.text.trim(),
          precio: int.parse(_precio.text.trim()),
          stock: int.parse(_stock.text.trim()),
          categoria: _categoria.text.trim(),
          descripcion: _descripcion.text.trim(),
          promocion: _promocion.text.trim(),
          disponible: _disponible,
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _esEdicion ? 'Editar gorra' : 'Nueva gorra',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _nombre,
                  validator: _obligatorio,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _precio,
                        validator: _obligatorio,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Precio',
                          prefixText: '\$ ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _stock,
                        validator: _obligatorio,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Stock',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descripcion,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _promocion,
                  decoration: const InputDecoration(
                    labelText: 'Etiqueta de promoción (opcional)',
                    hintText: 'Ejemplo: -20% u Oferta',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Disponible'),
                  subtitle: const Text('Si lo apagas, la gorra sale como agotada'),
                  value: _disponible,
                  onChanged: (bool valor) {
                    setState(() => _disponible = valor);
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_esEdicion ? 'Guardar cambios' : 'Agregar gorra'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}