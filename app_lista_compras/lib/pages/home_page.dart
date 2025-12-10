import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item.dart';
import '../services/local_storage.dart';
import '../widgets/item_tile.dart';

enum Filtro { todos, activos, comprados }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const double _isv = 0.15;
  final NumberFormat _fmt =
      NumberFormat.currency(locale: 'es_HN', symbol: 'L ');

  final TextEditingController _controller = TextEditingController();
  final TextEditingController _precioCtrl = TextEditingController();
  final FocusNode _focusNombre = FocusNode();
  final FocusNode _focusPrecio = FocusNode();

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  List<Item> _items = [];
  Filtro _filtro = Filtro.todos;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final data = await LocalStorage.loadItems();
    if (data.isEmpty) {
      _items = _seedInitial();
      await LocalStorage.saveItems(_items);
    } else {
      _items = data;
    }
    if (mounted) setState(() {});
  }

  Future<void> _guardar() async => LocalStorage.saveItems(_items);

  List<Item> _seedInitial() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final raw = <Map<String, dynamic>>[
      {'n': 'Arroz 5 lb', 'p': 110.0},
      {'n': 'Frijoles 5 lb', 'p': 145.0},
      {'n': 'Azúcar 5 lb', 'p': 90.0},
      {'n': 'Harina de trigo 2 lb', 'p': 48.0},
      {'n': 'Aceite 900 ml', 'p': 78.0},
      {'n': 'Sal yodada 1 lb', 'p': 18.0},
      {'n': 'Leche descremada 1 L', 'p': 37.0},
      {'n': 'Café molido 250 g', 'p': 85.0},
      {'n': 'Huevos docena', 'p': 78.0},
      {'n': 'Pasta espagueti 500 g', 'p': 32.0},
      {'n': 'Salsa de tomate 400 g', 'p': 28.0},
      {'n': 'Mantequilla 250 g', 'p': 45.0},
      {'n': 'Queso semiseco 1 lb', 'p': 95.0},
      {'n': 'Pollo 1 kg', 'p': 95.0},
      {'n': 'Carne molida 1 lb', 'p': 89.0},
      {'n': 'Pescado 1 lb', 'p': 99.0},
      {'n': 'Pan molde', 'p': 55.0},
      {'n': 'Tortillas paquete', 'p': 30.0},
      {'n': 'Avena 400 g', 'p': 40.0},
      {'n': 'Cereal 300 g', 'p': 65.0},
      {'n': 'Gaseosa 2 L', 'p': 48.0},
      {'n': 'Agua 1.5 L', 'p': 22.0},
      {'n': 'Jabón de ropa 400 g', 'p': 34.0},
      {'n': 'Detergente 1 kg', 'p': 85.0},
      {'n': 'Suavizante 1 L', 'p': 72.0},
      {'n': 'Papel higiénico 4 rollos', 'p': 52.0},
      {'n': 'Pasta dental', 'p': 28.0},
      {'n': 'Shampoo 400 ml', 'p': 68.0},
      {'n': 'Desinfectante 900 ml', 'p': 46.0},
      {'n': 'Cloro 1 L', 'p': 25.0},
    ];
    return List.generate(
      raw.length,
      (i) => Item(
        id: (now + i).toString(),
        nombre: raw[i]['n'] as String,
        precio: (raw[i]['p'] as num).toDouble(),
        comprado: false,
        cantidad: 1,
      ),
    );
  }

  void _agregarActual() {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) return;

    final precioText = _precioCtrl.text.replaceAll(',', '.').trim();
    final precio = double.tryParse(precioText) ?? 0.0;

    final nuevo = Item(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nombre: nombre,
      precio: precio,
      comprado: false,
      cantidad: 1,
    );

    setState(() {
      _items.insert(0, nuevo);
      _controller.clear();
      _precioCtrl.clear();
    });

    _guardar();
    _focusNombre.requestFocus();
  }

  void _eliminar(Item it) {
    final index = _items.indexWhere((e) => e.id == it.id);
    final eliminado = it;

    setState(() => _items.removeAt(index));
    _guardar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Producto eliminado'),
        action: SnackBarAction(
          label: 'DESHACER',
          onPressed: () {
            setState(() => _items.insert(index, eliminado));
            _guardar();
          },
        ),
      ),
    );
  }

  void _toggle(Item it, bool value) {
    setState(() => _items = _items
        .map((e) => e.id == it.id ? e.copyWith(comprado: value) : e)
        .toList());
    _guardar();
  }

  void _cambiarCantidad(Item it, int nueva) {
    setState(() => _items = _items
        .map((e) => e.id == it.id ? e.copyWith(cantidad: nueva) : e)
        .toList());
    _guardar();
  }

  List<Item> get _itemsFiltrados {
    Iterable<Item> base;
    switch (_filtro) {
      case Filtro.activos:
        base = _items.where((e) => !e.comprado);
        break;
      case Filtro.comprados:
        base = _items.where((e) => e.comprado);
        break;
      case Filtro.todos:
        base = _items;
        break;
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      base = base.where((e) => e.nombre.toLowerCase().contains(q));
    }
    return base.toList();
  }

  double get _subtotalSeleccionados => _items
      .where((e) => e.comprado)
      .fold(0.0, (a, b) => a + b.precio * b.cantidad);

  double get _impuestoSeleccionados => _subtotalSeleccionados * _isv;

  double get _totalSeleccionados =>
      _subtotalSeleccionados + _impuestoSeleccionados;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _items.length;
    final activos = _items.where((e) => !e.comprado).length;
    final comprados = total - activos;
    final q = _query.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Compras Familiar'),
        actions: [
          IconButton(
            tooltip: 'Borrar comprados',
            onPressed: comprados == 0
                ? null
                : () {
                    setState(() => _items.removeWhere((e) => e.comprado));
                    _guardar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Productos comprados borrados')),
                    );
                  },
            icon: const Icon(Icons.cleaning_services_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // ENTRADA
              Container(
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withOpacity(0.35),
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(16)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNombre,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _focusPrecio.requestFocus(),
                        decoration: const InputDecoration(
                          hintText: 'Ingrese un Producto',
                          prefixIcon: Icon(Icons.shopping_cart_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _precioCtrl,
                        focusNode: _focusPrecio,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _agregarActual(),
                        decoration: const InputDecoration(
                          hintText: 'Precio',
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // BUSCADOR
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Buscar producto...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // FILTROS
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.surfaceVariant.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      avatar: const Icon(Icons.list_alt, size: 18),
                      label: Text('Todos ($total)'),
                      selected: _filtro == Filtro.todos,
                      onSelected: (_) => setState(() => _filtro = Filtro.todos),
                    ),
                    ChoiceChip(
                      avatar:
                          const Icon(Icons.radio_button_unchecked, size: 18),
                      label: Text('Activos ($activos)'),
                      selected: _filtro == Filtro.activos,
                      onSelected: (_) =>
                          setState(() => _filtro = Filtro.activos),
                    ),
                    ChoiceChip(
                      avatar: const Icon(Icons.check_circle, size: 18),
                      label: Text('Comprados ($comprados)'),
                      selected: _filtro == Filtro.comprados,
                      onSelected: (_) =>
                          setState(() => _filtro = Filtro.comprados),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // LISTA
              Expanded(
                child: _itemsFiltrados.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off,
                                  size: 72, color: scheme.outline),
                              const SizedBox(height: 12),
                              Text(
                                q.isEmpty ? 'Sin productos' : 'Sin resultados',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                q.isEmpty
                                    ? 'Agrega el primero en el área superior.'
                                    : 'No se encontraron coincidencias para "$q".',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: scheme.outline),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        itemCount: _itemsFiltrados.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 2),
                        itemBuilder: (context, index) {
                          final it = _itemsFiltrados[index];
                          return ItemTile(
                            item: it,
                            highlight: q,
                            onToggle: (v) => _toggle(it, v ?? !it.comprado),
                            onDelete: () => _eliminar(it),
                            onCantidad: (nueva) => _cambiarCantidad(it, nueva),
                          );
                        },
                      ),
              ),

              // TOTALES
              Container(
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal (seleccionados):'),
                        Text(_fmt.format(_subtotalSeleccionados)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ISV ${(_isv * 100).toStringAsFixed(0)}%:'),
                        Text(_fmt.format(_impuestoSeleccionados)),
                      ],
                    ),
                    const Divider(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total a pagar:'),
                        Text(
                          _fmt.format(_totalSeleccionados),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          _MovableAddButton(onPressed: _agregarActual),
        ],
      ),
    );
  }
}

class _MovableAddButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _MovableAddButton({required this.onPressed});

  @override
  State<_MovableAddButton> createState() => _MovableAddButtonState();
}

class _MovableAddButtonState extends State<_MovableAddButton> {
  double posX = 20;
  double posY = 500;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: posX,
      top: posY,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            posX += details.delta.dx;
            posY += details.delta.dy;
          });
        },
        child: FloatingActionButton.extended(
          onPressed: widget.onPressed,
          icon: const Icon(Icons.add),
          label: const Text("Agregar"),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
