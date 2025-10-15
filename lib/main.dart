
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(const SuperApp());
}

// ----------------- APP PRINCIPAL -----------------
class SuperApp extends StatelessWidget {
  const SuperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Gestor de Compras RD",
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// ----------------- LOGIN -----------------
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController userCtrl = TextEditingController();
    final TextEditingController passCtrl = TextEditingController();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            "assets/cometas.jpg",
            fit: BoxFit.cover,
          ),
          // ignore: deprecated_member_use
          Container(color: Colors.black.withOpacity(0.3)),
          Center(
            child: Card(
              // ignore: deprecated_member_use
              color: Colors.white.withOpacity(0.85),
              elevation: 12,
              margin: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("LOGIN",
                        style: TextStyle(
                            color: Colors.deepPurple,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                  blurRadius: 6.0,
                                  color: Colors.black45,
                                  offset: Offset(3, 3))
                            ])),
                    const SizedBox(height: 25),
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(
                        labelText: "Usuario",
                        labelStyle: TextStyle(color: Colors.deepPurple),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person, color: Colors.deepPurple),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Contraseña",
                        labelStyle: TextStyle(color: Colors.deepPurple),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock, color: Colors.deepPurple),
                      ),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            textStyle: const TextStyle(fontSize: 18),
                            backgroundColor: Colors.deepPurple,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: () {
                          if (userCtrl.text == "admin" &&
                              passCtrl.text == "1234") {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HomePage()),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Usuario o contraseña incorrectos")),
                            );
                          }
                        },
                        child: const Text("Ingresar")),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------- MODELO DE PRODUCTO -----------------
class Producto {
  String nombre;
  double precio;
  String imagen; // asset local
  bool adquirido;

  Producto(
      {required this.nombre,
      required this.precio,
      required this.imagen,
      this.adquirido = false});
}

// ----------------- HOME CON CRUD, VOZ Y BOTTOM NAV -----------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Producto> productos = [
    Producto(nombre: "Arroz La Garza 10lb", precio: 550, imagen: "assets/garza.jpg"),
    Producto(nombre: "Aceite Crisol 16oz", precio: 180, imagen: "assets/crisol.png"),
    Producto(nombre: "Leche Rica 1lt", precio: 75, imagen: "assets/leche.jpg"),
    Producto(nombre: "Salami 10lb", precio: 115, imagen: "assets/salami.jpg"),
    Producto(nombre: "Queso 5lb", precio: 500, imagen: "assets/queso.png"),
    Producto(nombre: "Café 190g", precio: 115, imagen: "assets/cafe.jpg"),
  ];

  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _precioCtrl = TextEditingController();
  late stt.SpeechToText _speech;
  bool _escuchando = false;

  int _paginaActual = 0;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // ----------------- CRUD -----------------
  void _agregarProducto({String? nombre, double? precio}) {
    _nombreCtrl.clear();
    _precioCtrl.clear();

    if (nombre != null && precio != null) {
      setState(() {
        productos.add(Producto(
            nombre: nombre,
            precio: precio,
            imagen: "assets/images/supermercado.png"));
      });
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Agregar Producto"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: "Nombre",
                labelStyle: TextStyle(color: Colors.deepPurple),
              ),
            ),
            TextField(
              controller: _precioCtrl,
              decoration: const InputDecoration(
                labelText: "Precio",
                labelStyle: TextStyle(color: Colors.deepPurple),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  productos.add(Producto(
                      nombre: _nombreCtrl.text,
                      precio: double.tryParse(_precioCtrl.text) ?? 2,
                      imagen: "assets/images/supermercado.png"));
                });
                Navigator.pop(context);
              },
              child: const Text("Agregar")),
        ],
      ),
    );
  }

  void _editarProducto(int index) {
    _nombreCtrl.text = productos[index].nombre;
    _precioCtrl.text = productos[index].precio.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Editar Producto"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: "Nombre",
                labelStyle: TextStyle(color: Colors.deepPurple),
              ),
            ),
            TextField(
              controller: _precioCtrl,
              decoration: const InputDecoration(
                labelText: "Precio",
                labelStyle: TextStyle(color: Colors.deepPurple),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  productos[index].nombre = _nombreCtrl.text;
                  productos[index].precio = double.tryParse(_precioCtrl.text) ?? 0;
                });
                Navigator.pop(context);
              },
              child: const Text("Guardar")),
        ],
      ),
    );
  }

  void _eliminarProducto(int index) {
    setState(() {
      productos.removeAt(index);
    });
  }

  // ----------------- VOZ -----------------
  void _toggleEscucha() async {
    if (!_escuchando) {
      bool disponible = await _speech.initialize();
      if (disponible) {
        setState(() => _escuchando = true);
        _speech.listen(onResult: (val) {
          if (val.hasConfidenceRating && val.confidence > 0) {
            _agregarProducto(nombre: val.recognizedWords, precio: 0);
          }
        });
      }
    } else {
      setState(() => _escuchando = false);
      _speech.stop();
    }
  }

  // ----------------- GRID DE PRODUCTOS -----------------
  Widget _gridProductos(List<Producto> lista) {
    return Stack(
      children: [
        Image.asset(
          "assets/home.jpg",
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
        // ignore: deprecated_member_use
        Container(color: Colors.black.withOpacity(0.7)),
        Padding(
          padding: const EdgeInsets.all(8),
          child: GridView.builder(
            itemCount: lista.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.75),
            itemBuilder: (context, index) {
              final producto = lista[index];
              return Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: producto.adquirido ? Colors.green.shade100 : Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                        child: Image.asset(
                          producto.imagen,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text(producto.nombre,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.deepPurple,
                                  decoration: producto.adquirido
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none)),
                          const SizedBox(height: 5),
                          Text("RD\$ ${producto.precio.toStringAsFixed(2)}",
                              style: const TextStyle(color: Colors.black87)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Checkbox(
                                  value: producto.adquirido,
                                  onChanged: (val) {
                                    setState(() {
                                      producto.adquirido = val!;
                                    });
                                  }),
                              Row(
                                children: [
                                  IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _editarProducto(index)),
                                  IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _eliminarProducto(index)),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
        )
      ],
    );
  }

  // ----------------- BUILD -----------------
  @override
  Widget build(BuildContext context) {
    final List<Widget> paginas = [
      _gridProductos(productos),
      _gridProductos(productos.where((p) => p.adquirido).toList()),
      Center(
        child: ElevatedButton.icon(
            onPressed: _agregarProducto,
            icon: const Icon(Icons.add),
            label: const Text("Agregar Producto")),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Gestor de Compras RD",
          style: TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            shadows: [
              Shadow(
                blurRadius: 4.0,
                color: Colors.black45,
                offset: Offset(2, 2),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.blueGrey.shade50,
        actions: [
          IconButton(
              onPressed: _toggleEscucha,
              icon: Icon(_escuchando ? Icons.mic : Icons.mic_none,
                  color: Colors.deepPurple)),
        ],
        iconTheme: const IconThemeData(
          color: Colors.deepPurple,
        ),
      ),
      body: paginas[_paginaActual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _paginaActual,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey.shade700,
        onTap: (index) {
          setState(() {
            _paginaActual = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Lista"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Comprados"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Agregar"),
        ],
      ),
    );
  }
}
