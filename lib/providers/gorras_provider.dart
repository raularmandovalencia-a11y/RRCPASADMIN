import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gorra.dart';

class GorrasNotifier extends AsyncNotifier<List<Gorra>> {
  // Al arrancar, trae las gorras de Supabase
  @override
  Future<List<Gorra>> build() => _traerGorras();

  Future<List<Gorra>> _traerGorras() async {
    final List<Map<String, dynamic>> filas = await Supabase.instance.client
        .from('productos')
        .select()
        .order('id');

    return filas.map((Map<String, dynamic> fila) => Gorra.fromMap(fila)).toList();
  }

  // NUEVO: marca la gorra como agotada y deja el stock en 0
  // (reemplaza al antiguo cambiarEstado)
  Future<void> marcarAgotada(Gorra gorra) async {
    await Supabase.instance.client
        .from('productos')
        .update({'disponible': false, 'stock': 0})
        .eq('id', gorra.id);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id == gorra.id) g.copyWith(disponible: false, stock: 0) else g,
    ]);
  }

  // NUEVO: vuelve a poner la gorra disponible con el stock que llegó
  Future<void> reponer(Gorra gorra, int stock) async {
    await Supabase.instance.client
        .from('productos')
        .update({'disponible': true, 'stock': stock})
        .eq('id', gorra.id);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id == gorra.id) g.copyWith(disponible: true, stock: stock) else g,
    ]);
  }

  // Agrega una gorra nueva
  Future<void> agregar({
    required String nombre,
    required int precio,
    required int stock,
    required String categoria,
    required String descripcion,
    required String promocion,
    required bool disponible,
  }) async {
    await Supabase.instance.client.from('productos').insert({
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'descripcion': descripcion,
      'promocion': promocion,
      'disponible': disponible,
    });

    state = AsyncData(await _traerGorras());
  }

  // Edita una gorra que ya existe
  Future<void> editar({
    required int id,
    required String nombre,
    required int precio,
    required int stock,
    required String categoria,
    required String descripcion,
    required String promocion,
    required bool disponible,
  }) async {
    await Supabase.instance.client.from('productos').update({
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'descripcion': descripcion,
      'promocion': promocion,
      'disponible': disponible,
    }).eq('id', id);

    state = AsyncData(await _traerGorras());
  }

  // Elimina una gorra
  Future<void> eliminar(int id) async {
    await Supabase.instance.client.from('productos').delete().eq('id', id);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id != id) g,
    ]);
  }
}

final gorrasProvider =
    AsyncNotifierProvider<GorrasNotifier, List<Gorra>>(GorrasNotifier.new);