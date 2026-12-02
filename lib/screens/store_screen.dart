import 'package:flutter/material.dart';
import '../services/lilapet_services.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _lilaPetServices = LilaPetServices();

  List _productos = [];
  final List _carrito = [];
  bool _cargando = true;
  bool _procesandoPago = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future _cargarProductos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final lista = await _lilaPetServices.obtenerProductosTienda();
      if (!mounted) return;
      setState(() {
        _productos = lista;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = "Error al cargar productos: $e";
        _cargando = false;
      });
    }
  }

  double get _total {
    double suma = 0;
    for (var item in _carrito) {
      suma += (item["precio"] as num).toDouble();
    }
    return suma;
  }

  Future _confirmarCompra() async {
    if (_carrito.isEmpty) return;
    setState(() => _procesandoPago = true);

    try {
      final Map agrupados = {};
      for (var prod in _carrito) {
        final id = prod["id"].toString();
        final precio = (prod["precio"] as num).toDouble();
        if (agrupados.containsKey(id)) {
          agrupados[id]["cantidad"] += 1;
          agrupados[id]["subtotal"] += precio;
        } else {
          agrupados[id] = {
            "id": id,
            "cantidad": 1,
            "subtotal": precio,
          };
        }
      }

      final itemsParaGuardar = agrupados.values.toList();
      final totalPagado = _total;
      final cantidadArticulos = _carrito.length;
      final folio =
          "#LP-SHOP-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}";

      await _lilaPetServices.registrarPedido(
        total: totalPagado,
        itemsCarrito: itemsParaGuardar,
      );

      if (!mounted) return;
      setState(() {
        _carrito.clear();
        _procesandoPago = false;
      });

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Comprobante Digital de Compra"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 60, color: AppTheme.primaryPurple),
              const SizedBox(height: 10),
              Text("Artículos comprados: $cantidadArticulos"),
              Text(
                "Total pagado: \$${totalPagado.toStringAsFixed(2)} MXN",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text("Folio: $folio", style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 6),
              const Text(
                "Pedido guardado en Supabase",
                style: TextStyle(fontSize: 12, color: Colors.green),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Aceptar"),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _procesandoPago = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al registrar pedido en Supabase: $e"),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryPurple),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _cargarProductos,
              child: const Text("Reintentar"),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _cargarProductos,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _productos.length,
              itemBuilder: (context, index) {
                final prod = _productos[index];
                final precio = (prod["precio"] as num).toDouble();
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.lightLavender,
                      child: Icon(Icons.shopping_bag, color: AppTheme.primaryPurple),
                    ),
                    title: Text(
                      prod["nombre"].toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${prod["categoria"]} • \$${precio.toStringAsFixed(2)} MXN (Stock: ${prod["stock"]})",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_shopping_cart, color: AppTheme.primaryPurple),
                      onPressed: () {
                        setState(() => _carrito.add(prod));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(milliseconds: 900),
                            content: Text("${prod["nombre"]} añadido al carrito"),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (_carrito.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.lightLavender,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Carrito (${_carrito.length} productos)",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Total: \$${_total.toStringAsFixed(2)} MXN",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                CustomButton(
                  text: _procesandoPago
                      ? "Guardando Pedido..."
                      : "Confirmar Pago y Generar Ticket",
                  icon: Icons.payment,
                  onPressed: _procesandoPago ? () {} : _confirmarCompra,
                ),
              ],
            ),
          ),
      ],
    );
  }
}