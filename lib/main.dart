import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main(List<String> args) {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Consola de Campo",
      theme: ThemeData.dark(),
      home: PantallaHub(),
    );
  }
}

// =====================================================
// COLORES DEL TEMA OSCURO / TÉCNICO
// =====================================================

const Color fondoApp = Color(0xFF0B0B0D);
const Color fondoAppBar = Color(0xFF151517);
const Color fondoTarjeta = Color(0xFF1C1C1F);
const Color bordeTarjeta = Color(0xFF2C2C30);
const Color colorVerde = Color(0xFF4ADE80);
const Color colorAmbar = Color(0xFFFBBF24);

// =====================================================
// PANTALLA HUB (punto de entrada, une las dos apps)
// =====================================================

class PantallaHub extends StatelessWidget {
  const PantallaHub({Key? key}) : super(key: key);

  Widget moduloConsola({
    required BuildContext context,
    required String etiqueta,
    required String titulo,
    required IconData icono,
    required Color color,
    required Widget pagina,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => pagina),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fondoTarjeta,
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: color, width: 3)),
        ),
        child: Row(
          children: [
            Icon(icono, size: 26, color: color),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiqueta,
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      color: color,
                      letterSpacing: 0.6,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text(
          "Consola de Campo",
          style: TextStyle(fontFamily: 'monospace', letterSpacing: 0.6),
        ),
        centerTitle: true,
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          // En pantallas anchas (navegador), el contenido no se estira de
          // borde a borde: queda centrado con un ancho máximo razonable.
          constraints: BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool esAncho = constraints.maxWidth > 560;

                final modulo1 = moduloConsola(
                  context: context,
                  etiqueta: "MÓDULO 01",
                  titulo: "Nodo de clima y rastreo satelital",
                  icono: Icons.satellite_alt,
                  color: colorAmbar,
                  pagina: PantallaPrincipalClimaISS(),
                );

                final modulo2 = moduloConsola(
                  context: context,
                  etiqueta: "MÓDULO 02",
                  titulo: "Registro departamental",
                  icono: Icons.map_outlined,
                  color: colorVerde,
                  pagina: PantallaListaDepartamentos(),
                );

                if (esAncho) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: modulo1),
                      SizedBox(width: 14),
                      Expanded(child: modulo2),
                    ],
                  );
                }

                return Column(
                  children: [modulo1, SizedBox(height: 12), modulo2],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// =====================================================================
// MÓDULO 1: NODO DE CLIMA Y RASTREO SATELITAL (clima + ISS)
// =====================================================================
// =====================================================================

class PantallaPrincipalClimaISS extends StatefulWidget {
  const PantallaPrincipalClimaISS({Key? key}) : super(key: key);

  @override
  State<PantallaPrincipalClimaISS> createState() =>
      _PantallaPrincipalClimaISSState();
}

class _PantallaPrincipalClimaISSState extends State<PantallaPrincipalClimaISS> {
  String temperatura = "0";
  String humedad = "0";
  String presion = "0";
  String latitudClima = "0";
  String longitudClima = "0";

  String latitudISS = "0";
  String longitudISS = "0";

  String apiClima =
      "https://api.openweathermap.org/data/2.5/weather?q=Barrancabermeja,co&appid=ab03f85822c986649f50bcd1a1cfb259&units=metric";

  String apiISS = "https://api.wheretheiss.at/v1/satellites/25544";

  Future obtenerClima() async {
    try {
      final respuesta = await http.get(Uri.parse(apiClima));
      final datos = jsonDecode(respuesta.body);
      setState(() {
        temperatura = datos["main"]["temp"].toString();
        humedad = datos["main"]["humidity"].toString();
        presion = datos["main"]["pressure"].toString();
        latitudClima = datos["coord"]["lat"].toString();
        longitudClima = datos["coord"]["lon"].toString();
      });
    } catch (error) {
      print(error);
    }
  }

  Future obtenerISS() async {
    try {
      final respuesta = await http.get(Uri.parse(apiISS));
      final datos = jsonDecode(respuesta.body);
      setState(() {
        latitudISS = datos["latitude"].toString();
        longitudISS = datos["longitude"].toString();
      });
    } catch (error) {
      print(error);
    }
  }

  @override
  void initState() {
    super.initState();
    obtenerClima();
    obtenerISS();
  }

  Widget tarjetaMenu(
    String titulo,
    IconData icono,
    Color colorIcono,
    Widget pagina,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => pagina),
        );
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fondoTarjeta,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: bordeTarjeta, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(icono, size: 22, color: colorIcono),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text("Nodo de clima y rastreo satelital"),
        centerTitle: true,
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 6),
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fondoTarjeta,
                      border: Border.all(color: bordeTarjeta, width: 0.5),
                    ),
                    child: Icon(Icons.public, size: 28, color: colorAmbar),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "Seleccione una opción",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 22),
                tarjetaMenu(
                  "Datos meteorológicos",
                  Icons.cloud,
                  colorAmbar,
                  PaginaClimaDetalle(
                    temperatura: temperatura,
                    humedad: humedad,
                    presion: presion,
                    latitud: latitudClima,
                    longitud: longitudClima,
                  ),
                ),
                tarjetaMenu(
                  "Ubicación ISS",
                  Icons.satellite_alt,
                  colorVerde,
                  PaginaISSDetalle(latitud: latitudISS, longitud: longitudISS),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PaginaClimaDetalle extends StatelessWidget {
  final String temperatura;
  final String humedad;
  final String presion;
  final String latitud;
  final String longitud;

  const PaginaClimaDetalle({
    Key? key,
    required this.temperatura,
    required this.humedad,
    required this.presion,
    required this.latitud,
    required this.longitud,
  }) : super(key: key);

  Widget dato(String titulo, String valor, IconData icono) {
    return Card(
      color: fondoTarjeta,
      margin: EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: bordeTarjeta, width: 0.5),
      ),
      child: ListTile(
        leading: Icon(icono, color: colorAmbar),
        title: Text(titulo, style: TextStyle(color: Colors.white70)),
        subtitle: Text(
          valor,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text("Meteorología de Barrancabermeja"),
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                dato("Temperatura", "$temperatura °C", Icons.thermostat),
                dato("Humedad", "$humedad %", Icons.water_drop),
                dato("Presión", "$presion hPa", Icons.speed),
                dato("Latitud", latitud, Icons.location_on),
                dato("Longitud", longitud, Icons.map),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PaginaISSDetalle extends StatelessWidget {
  final String latitud;
  final String longitud;

  const PaginaISSDetalle({
    Key? key,
    required this.latitud,
    required this.longitud,
  }) : super(key: key);

  Widget dato(String titulo, String valor, IconData icono) {
    return Card(
      color: fondoTarjeta,
      margin: EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: bordeTarjeta, width: 0.5),
      ),
      child: ListTile(
        leading: Icon(icono, color: colorVerde),
        title: Text(titulo, style: TextStyle(color: Colors.white70)),
        subtitle: Text(
          valor,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text("Ubicación ISS"),
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                dato("Latitud ISS", latitud, Icons.public),
                dato("Longitud ISS", longitud, Icons.travel_explore),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// =====================================================================
// MÓDULO 2: REGISTRO DEPARTAMENTAL
// =====================================================================
// =====================================================================

class Departamento {
  final int id;
  final String nombre;
  final String capital;
  final int municipios;
  final String descripcion;
  final int regionId;

  Departamento({
    required this.id,
    required this.nombre,
    required this.capital,
    required this.municipios,
    required this.descripcion,
    required this.regionId,
  });

  factory Departamento.fromJson(Map<String, dynamic> json) {
    return Departamento(
      id: json["id"] ?? 0,
      nombre: json["name"] ?? "",
      capital: json["cityCapital"] != null
          ? (json["cityCapital"]["name"] ?? "")
          : "",
      municipios: json["municipalities"] ?? 0,
      descripcion: json["description"] ?? "",
      regionId: json["regionId"] ?? 0,
    );
  }
}

const Map<int, String> nombresRegion = {
  1: "Caribe",
  2: "Pacífica",
  3: "Orinoquía",
  4: "Amazonia",
  5: "Andina",
  6: "Insular",
};

class ServicioDatos {
  static const String apiKeyClima = "ab03f85822c986649f50bcd1a1cfb259";

  static Future<List<Departamento>> obtenerDepartamentos() async {
    final url = Uri.parse("https://api-colombia.com/api/v1/Department");
    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final List datos = jsonDecode(respuesta.body);
      final lista = datos.map((d) => Departamento.fromJson(d)).toList();
      lista.sort((a, b) => a.nombre.compareTo(b.nombre));
      return lista;
    } else {
      throw Exception("No se pudieron cargar los departamentos");
    }
  }

  static Future<Map<String, dynamic>> obtenerClima(String ciudad) async {
    final nombreLimpio = ciudad.replaceAll("D.C.", "").trim();
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=${Uri.encodeComponent(nombreLimpio)},co&appid=$apiKeyClima&units=metric",
    );

    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);
      return {
        "temperatura": datos["main"]["temp"],
        "humedad": datos["main"]["humidity"],
      };
    } else {
      throw Exception("Clima no disponible");
    }
  }

  // Algunos nombres de departamento (ej. "Santander") apuntan en Wikipedia
  // a una página de desambiguación en vez de al artículo del departamento.
  // Por eso se intenta con varios títulos candidatos, en orden, y se
  // descarta cualquier resultado que sea una desambiguación o que venga
  // sin texto.
  static Future<String?> obtenerResumenWikipedia(
    String nombreDepartamento,
  ) async {
    final candidatos = [
      nombreDepartamento,
      "$nombreDepartamento (Colombia)",
      "Departamento de $nombreDepartamento",
    ];

    for (final candidato in candidatos) {
      try {
        final url = Uri.parse(
          "https://es.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(candidato.replaceAll(' ', '_'))}",
        );

        final respuesta = await http.get(url);

        if (respuesta.statusCode == 200) {
          final datos = jsonDecode(respuesta.body);
          final tipo = datos["type"];
          final extracto = datos["extract"];

          final esValido = tipo != "disambiguation" &&
              extracto != null &&
              extracto.toString().trim().isNotEmpty;

          if (esValido) {
            return extracto;
          }
        }
      } catch (error) {
        print(error);
      }
    }
    return null;
  }
}

class PantallaListaDepartamentos extends StatefulWidget {
  const PantallaListaDepartamentos({Key? key}) : super(key: key);

  @override
  State<PantallaListaDepartamentos> createState() =>
      _PantallaListaDepartamentosState();
}

class _PantallaListaDepartamentosState
    extends State<PantallaListaDepartamentos> {
  List<Departamento> departamentos = [];
  List<Departamento> filtrados = [];
  bool cargando = true;
  bool error = false;
  final TextEditingController buscador = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarDepartamentos();
  }

  Future<void> cargarDepartamentos() async {
    try {
      final lista = await ServicioDatos.obtenerDepartamentos();
      setState(() {
        departamentos = lista;
        filtrados = lista;
        cargando = false;
      });
    } catch (e) {
      setState(() {
        error = true;
        cargando = false;
      });
    }
  }

  void filtrar(String texto) {
    setState(() {
      filtrados = departamentos
          .where((d) => d.nombre.toLowerCase().contains(texto.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text("Registro departamental"),
        centerTitle: true,
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
      ),
      body: cargando
          ? Center(child: CircularProgressIndicator(color: colorVerde))
          : error
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_off, size: 44, color: Colors.white38),
                        SizedBox(height: 12),
                        Text(
                          "No se pudo conectar. Verifique su conexión e intente de nuevo.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              cargando = true;
                              error = false;
                            });
                            cargarDepartamentos();
                          },
                          child: Text("Reintentar"),
                        ),
                      ],
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 580),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextField(
                            controller: buscador,
                            onChanged: filtrar,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Buscar departamento",
                              hintStyle: TextStyle(color: Colors.white38),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.white38,
                              ),
                              filled: true,
                              fillColor: fondoTarjeta,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: bordeTarjeta),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Expanded(
                            child: ListView.builder(
                              itemCount: filtrados.length,
                              itemBuilder: (context, index) {
                                final dep = filtrados[index];

                                return Container(
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  decoration: BoxDecoration(
                                    color: fondoTarjeta,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: bordeTarjeta,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 4,
                                    ),
                                    leading: Icon(
                                      Icons.terminal,
                                      size: 18,
                                      color: colorVerde,
                                    ),
                                    title: Text(
                                      dep.nombre,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Capital: ${dep.capital}",
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.chevron_right,
                                      color: Colors.white38,
                                      size: 18,
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PantallaDetalleDepartamento(
                                            departamento: dep,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}

class PantallaDetalleDepartamento extends StatefulWidget {
  final Departamento departamento;

  const PantallaDetalleDepartamento({Key? key, required this.departamento})
      : super(key: key);

  @override
  State<PantallaDetalleDepartamento> createState() =>
      _PantallaDetalleDepartamentoState();
}

class _PantallaDetalleDepartamentoState
    extends State<PantallaDetalleDepartamento> {
  bool cargandoClima = true;
  String temperatura = "--";
  String humedad = "--";

  bool cargandoHistoria = true;
  String historia = "";

  @override
  void initState() {
    super.initState();
    cargarClima();
    cargarHistoria();
  }

  Future<void> cargarClima() async {
    try {
      final datos = await ServicioDatos.obtenerClima(
        widget.departamento.capital,
      );
      setState(() {
        temperatura = "${datos["temperatura"].toStringAsFixed(1)} °C";
        humedad = "${datos["humedad"]} %";
        cargandoClima = false;
      });
    } catch (e) {
      setState(() {
        temperatura = "N/D";
        humedad = "N/D";
        cargandoClima = false;
      });
    }
  }

  Future<void> cargarHistoria() async {
    final resumen = await ServicioDatos.obtenerResumenWikipedia(
      widget.departamento.nombre,
    );

    setState(() {
      historia = (resumen != null && resumen.trim().isNotEmpty)
          ? resumen
          : widget.departamento.descripcion;
      cargandoHistoria = false;
    });
  }

  Widget tarjetaDato(String titulo, String valor, Color colorAcento) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fondoTarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bordeTarjeta, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
              color: colorAcento,
              letterSpacing: 0.4,
            ),
          ),
          SizedBox(height: 4),
          Text(
            valor,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dep = widget.departamento;
    final region = nombresRegion[dep.regionId] ?? "Colombia";

    return Scaffold(
      backgroundColor: fondoApp,
      appBar: AppBar(
        title: Text(dep.nombre),
        backgroundColor: fondoAppBar,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 580),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "REGIÓN: ${region.toUpperCase()}",
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.white38,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.9,
                  children: [
                    tarjetaDato("CAPITAL", dep.capital, Colors.white54),
                    tarjetaDato(
                      "CIUDADES",
                      dep.municipios.toString(),
                      Colors.white54,
                    ),
                    tarjetaDato(
                      "TEMPERATURA",
                      cargandoClima ? "..." : temperatura,
                      colorAmbar,
                    ),
                    tarjetaDato(
                      "HUMEDAD",
                      cargandoClima ? "..." : humedad,
                      colorVerde,
                    ),
                  ],
                ),
                SizedBox(height: 22),
                Text(
                  "// Historia",
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    color: colorVerde,
                  ),
                ),
                SizedBox(height: 8),
                cargandoHistoria
                    ? Center(
                        child: CircularProgressIndicator(color: colorVerde),
                      )
                    : Text(
                        historia.isNotEmpty
                            ? historia
                            : "No hay información disponible para este departamento.",
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: Colors.white70,
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
