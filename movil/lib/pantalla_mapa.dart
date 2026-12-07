import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'comun.dart';
import 'resultado.dart';
import 'tema.dart';

/// Radio en el que se buscan hospitales y clínicas con internamiento alrededor de la persona.
const radioKm = 10.0;

/// Radio para las farmacias y boticas: hay muchas más, así que basta con las de a pie o en un taxi corto.
const radioFarmaciasKm = 2.0;

/// Desde este acercamiento se dibujan las farmacias de la zona visible (más lejos serían miles de puntos).
const zoomFarmacias = 13.5;

/// Dos establecimientos a menos de esto se dibujan como un solo alfiler: en el registro, una misma
/// clínica puede figurar dos veces, o dos clínicas comparten edificio o cuadra. A menos de una
/// cuadra, dos alfileres se tapan en el mapa del distrito.
const mismoSitioM = 120.0;

/// Un establecimiento para el mapa y la lista de abajo.
class Lugar {
  Lugar(this.nombre, this.tipo, this.punto, {this.distrito, this.internamiento = false, this.farmacia = false, this.km});
  final String nombre;
  final String tipo;
  final LatLng punto;
  final String? distrito;
  final bool internamiento;
  final bool farmacia;
  final double? km;
}

/// Un alfiler del mapa: el primer establecimiento del sitio y los demás que caen en el mismo punto.
class Sitio {
  Sitio(this.lugar) : nombres = [lugar.nombre];
  final Lugar lugar;
  final List<String> nombres;
  String get etiqueta => nombres.length == 1 ? nombres.first : '${nombres.first} y ${nombres.length - 1} más en la misma cuadra';
}

/// Junta en un solo alfiler los establecimientos que están a menos de [metros] entre sí.
List<Sitio> unoPorSitio(Iterable<Lugar> lugares, {double metros = mismoSitioM}) {
  final sitios = <Sitio>[];
  for (final l in lugares) {
    final cerca = sitios.where((s) => distanciaKm(s.lugar.punto, l.punto) * 1000 < metros).firstOrNull;
    if (cerca == null) {
      sitios.add(Sitio(l));
    } else if (!cerca.nombres.any((n) => mismoNombre(n, l.nombre))) {
      cerca.nombres.add(l.nombre);
    }
  }
  return sitios;
}

/// "CLINICA RICARDO PALMA SA" y "Clínica Ricardo Palma" son el mismo nombre.
bool mismoNombre(String a, String b) {
  String limpio(String s) => sinTildes(s)
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .split(' ')
      .where((p) => p.isNotEmpty && !const {'sa', 'sac', 'eirl', 'srl', 'scrl', 's', 'a', 'c'}.contains(p))
      .join(' ');
  return limpio(a) == limpio(b);
}

String sinTildes(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàä]'), 'a')
    .replaceAll(RegExp('[éèë]'), 'e')
    .replaceAll(RegExp('[íìï]'), 'i')
    .replaceAll(RegExp('[óòö]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u');

/// Lo que mide un alfiler de clínica en pantalla, con un margen para que no se toquen.
const separacionPx = 40.0;

/// Metros que cubre un píxel del mapa a esta latitud y acercamiento (proyección web Mercator).
double metrosPorPixel(double lat, double zoom) => 156543.03392 * math.cos(lat * math.pi / 180) / math.pow(2, zoom);

/// Los alfileres que se taparían en pantalla, juntos en un grupo. Con [metros] según el
/// acercamiento: al alejar el mapa se juntan más; al acercarlo se separan.
List<List<Sitio>> agrupar(Iterable<Sitio> sitios, double metros) {
  final grupos = <List<Sitio>>[];
  for (final s in sitios) {
    final g = grupos.where((g) => distanciaKm(g.first.lugar.punto, s.lugar.punto) * 1000 < metros).firstOrNull;
    if (g == null) {
      grupos.add([s]);
    } else {
      g.add(s);
    }
  }
  return grupos;
}

LatLng centroDe(List<Sitio> grupo) => LatLng(
      grupo.map((s) => s.lugar.punto.latitude).reduce((a, b) => a + b) / grupo.length,
      grupo.map((s) => s.lugar.punto.longitude).reduce((a, b) => a + b) / grupo.length,
    );

double distanciaKm(LatLng a, LatLng b) => const Distance().as(LengthUnit.Meter, a, b) / 1000;

String textoKm(double km) => '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';

/// Clínicas y hospitales cercanos. Los datos son del registro de SUSALUD (RENIPRESS); el mapa,
/// de OpenStreetMap. La ubicación se usa solo en el teléfono: no se envía al servidor.
/// No hay un lugar por defecto: sin ubicación ni elección, se le pide a la persona que elija.
class PantallaMapa extends StatefulWidget {
  const PantallaMapa({super.key});

  @override
  State<PantallaMapa> createState() => _PantallaMapaState();
}

class _PantallaMapaState extends State<PantallaMapa> {
  final _mapa = MapController();
  final _busqueda = TextEditingController();
  final _focoBusqueda = FocusNode();
  bool _mapaListo = false;
  double _zoomInicial = 13; // el que se pidió antes de que el mapa exista (por ejemplo, «Farmacias cerca de mí»)
  List<Mapa> _departamentos = [];
  List<Mapa> _distritos = [];
  List<Mapa> _todosLosDistritos = [];
  String? _departamento;
  Mapa? _distrito;
  Mapa? _datos;
  List<List<dynamic>> _conInternamiento = [];
  List<Lugar> _cercanos = [];
  LatLng? _yo;
  LatLng? _centro;
  bool _iniciado = false;
  bool _cargando = false;
  bool _ubicando = false;
  List<List<dynamic>>? _farmacias;
  Mapa? _fuenteFarmacias;
  bool _verFarmacias = false;
  bool _buscandoFarmacias = false;
  List<Lugar> _farmaciasCerca = [];
  final _camara = ValueNotifier<MapCamera?>(null);
  String? _error;
  List<Mapa> _clinicasDePoliza = [];
  String? _clinicasDe;

  @override
  void dispose() {
    _busqueda.dispose();
    _focoBusqueda.dispose();
    _camara.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciado) {
      _iniciado = true;
      _iniciar();
    }
    final p = EstadoScope.of(context).poliza;
    if (p != null && p.id != _clinicasDe) _cargarClinicas(p.id);
  }

  Future<void> _cargarClinicas(String polizaId) async {
    _clinicasDe = polizaId;
    try {
      final r = await EstadoScope.of(context).api.get('/polizas/$polizaId/clinicas');
      if (mounted) setState(() => _clinicasDePoliza = lista(r['clinicas']));
    } catch (_) {
      if (mounted) setState(() => _clinicasDePoliza = []);
    }
  }

  Future<void> _iniciar() async {
    final api = EstadoScope.of(context).api;
    try {
      _departamentos = lista(await api.get('/mapa/departamentos'));
      _todosLosDistritos = lista(await api.get('/mapa/distritos-todos'));
    } catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() {});
  }

  String _claveDistrito(Mapa d) => '${d['provincia']}|${d['distrito']}';

  /// Elige un distrito (desde las listas, la búsqueda o la ubicación) y carga sus establecimientos.
  Future<void> _elegir(String departamento, {String? provincia, String? distrito, bool centrar = true}) async {
    final api = EstadoScope.of(context).api;
    setState(() {
      _cargando = true;
      _departamento = departamento;
      _distrito = null;
      _datos = null;
    });
    try {
      _distritos = lista(await api.get('/mapa/distritos', params: {'departamento': departamento}));
      if (distrito != null) {
        _distrito = _distritos.where((d) => d['distrito'] == distrito && (provincia == null || d['provincia'] == provincia)).firstOrNull;
      }
      if (_distrito != null) await _cargarEstablecimientos(centrar: centrar);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _cargarEstablecimientos({bool centrar = true}) async {
    final api = EstadoScope.of(context).api;
    setState(() => _cargando = true);
    try {
      _datos = Map<String, dynamic>.from(await api.get('/mapa/establecimientos', params: {
        'departamento': _departamento!,
        'provincia': '${_distrito!['provincia']}',
        'distrito': '${_distrito!['distrito']}',
        'solo_internamiento': 'true', // solo hospitales y clínicas con internamiento: lo demás era ruido
      }));
      final c = _datos!['centro'] as Map?;
      if (centrar && c != null) _mover(LatLng((c['lat'] as num).toDouble(), (c['lon'] as num).toDouble()), 13);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _mover(LatLng p, double zoom) {
    _centro ??= p;
    if (_mapaListo) {
      _mapa.move(p, zoom);
    } else {
      _zoomInicial = zoom;
    }
  }

  /// La ubicación del teléfono, o null si no hay permiso (y se lo dice a la persona).
  Future<LatLng?> _miUbicacion(String sinPermiso) async {
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) permiso = await Geolocator.requestPermission();
    if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
      if (mounted) mostrarError(context, ErrorApi(sinPermiso));
      return null;
    }
    final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium));
    return LatLng(pos.latitude, pos.longitude);
  }

  /// Baja una vez la lista de farmacias y boticas del país (nombre y coordenadas).
  /// Las farmacias vienen dentro de la app (44 KB, copia de data/farmacias/): no dependen del
  /// servidor ni de la conexión, y la ubicación de la persona no sale del teléfono.
  Future<void> _cargarFarmacias() async {
    if (_farmacias != null) return;
    final datos = await rootBundle.load('assets/farmacias_osm.json.gz');
    final lista = jsonDecode(utf8.decode(gzip.decode(datos.buffer.asUint8List()))) as List;
    _farmacias = lista.map((x) => x as List).toList();
    _fuenteFarmacias = Map<String, dynamic>.from(jsonDecode(await rootBundle.loadString('assets/farmacias_fuente.json')) as Map);
  }

  Lugar _farmacia(List<dynamic> f, {LatLng? desde}) {
    final punto = LatLng((f[1] as num).toDouble(), (f[2] as num).toDouble());
    return Lugar(f[0] == null ? 'Farmacia o botica' : '${f[0]}', 'Farmacia o botica', punto,
        farmacia: true, km: desde == null ? null : distanciaKm(desde, punto));
  }

  Future<void> _verCapaFarmacias(bool ver) async {
    setState(() => _verFarmacias = ver);
    if (!ver) return;
    try {
      await _cargarFarmacias();
      if (mounted) setState(() {});
      // Desde lejos serían miles de puntos: se acerca el mapa a la zona que se está mirando.
      if (_mapaListo && _mapa.camera.zoom < zoomFarmacias) _mapa.move(_mapa.camera.center, 15);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  Future<void> _farmaciasCercaDeMi() async {
    setState(() => _buscandoFarmacias = true);
    try {
      final yo = await _miUbicacion('Sin permiso de ubicación: busca tu distrito y acerca el mapa para ver sus farmacias.');
      if (yo != null) {
        await _cargarFarmacias();
        final todas = [for (final f in _farmacias!) _farmacia(f, desde: yo)]..sort((a, b) => a.km!.compareTo(b.km!));
        var cerca = todas.where((l) => l.km! <= radioFarmaciasKm).toList();
        if (cerca.isEmpty) cerca = todas.take(5).toList(); // ninguna en el radio: las más cercanas, con su distancia
        setState(() {
          _yo = yo;
          _verFarmacias = true;
          _farmaciasCerca = cerca.take(15).toList();
        });
        _mover(yo, 15);
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
    if (mounted) setState(() => _buscandoFarmacias = false);
  }

  Future<void> _usarUbicacion() async {
    final api = EstadoScope.of(context).api;
    setState(() => _ubicando = true);
    _busqueda.clear(); // el lugar ahora sale de la ubicación, no de lo que se buscó
    try {
      final yo = await _miUbicacion('Sin permiso de ubicación: elige tu departamento y distrito.');
      if (yo == null) {
        if (mounted) setState(() => _ubicando = false);
        return;
      }
      if (_conInternamiento.isEmpty) {
        final r = await api.get('/mapa/con-internamiento');
        _conInternamiento = (r['establecimientos'] as List).map((x) => x as List).toList();
      }
      final todos = [
        for (final f in _conInternamiento)
          Lugar('${f[0]}', '${f[1]}', LatLng((f[2] as num).toDouble(), (f[3] as num).toDouble()),
              distrito: '${f.length > 6 ? f[6] : ''}', internamiento: true,
              km: distanciaKm(yo, LatLng((f[2] as num).toDouble(), (f[3] as num).toDouble())))
      ]..sort((a, b) => a.km!.compareTo(b.km!));
      _yo = yo;
      _cercanos = todos.where((l) => l.km! <= radioKm).toList();
      if (_cercanos.isEmpty) _cercanos = todos.take(3).toList(); // ninguno en el radio: los más cercanos, con su distancia
      _mover(yo, 13);
      // El distrito: el del hospital con internamiento más cercano. Se ve y se puede cambiar.
      final f = _conInternamiento.isEmpty
          ? null
          : _conInternamiento.reduce((a, b) => distanciaKm(yo, LatLng((a[2] as num).toDouble(), (a[3] as num).toDouble())) <=
                  distanciaKm(yo, LatLng((b[2] as num).toDouble(), (b[3] as num).toDouble()))
              ? a
              : b);
      if (f != null && f.length > 6) await _elegir('${f[4]}', provincia: '${f[5]}', distrito: '${f[6]}', centrar: false);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
    if (mounted) setState(() => _ubicando = false);
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    if (_error != null) return SafeArea(child: Center(child: Padding(padding: const EdgeInsets.all(24), child: Aviso(_error!))));
    final establecimientos = lista(_datos?['establecimientos']);
    final lugares = [
      for (final x in establecimientos.where((x) => x['lat'] != null && x['lon'] != null))
        Lugar('${x['nombre']}', '${x['clasificacion'] ?? ''}', LatLng((x['lat'] as num).toDouble(), (x['lon'] as num).toDouble()),
            distrito: '${_distrito?['nombre'] ?? ''}', internamiento: '${x['tipo']}'.contains('CON INTERNAMIENTO'),
            km: _yo == null ? null : distanciaKm(_yo!, LatLng((x['lat'] as num).toDouble(), (x['lon'] as num).toDouble())))
    ];
    if (_yo != null) lugares.sort((a, b) => a.km!.compareTo(b.km!));
    final hayLugar = _distrito != null || _yo != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: ancho > 900 ? 32 : 16, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Cabecera(etiqueta: 'Mapa', titulo: 'Cerca de ti', subtitulo: 'Clínicas con internamiento, farmacias y boticas.',
                  destacado: 'Tu ubicación no se guarda ni se envía.'),
              const SizedBox(height: 16),
              _controles(ancho),
              const SizedBox(height: 16),
              if (!hayLugar)
                const Aviso('Elige tu departamento y distrito, búscalo por su nombre o usa tu ubicación para ver las clínicas cercanas.',
                    icono: Icons.travel_explore_rounded)
              else ...[
                _elMapa(ancho, lugares),
                const SizedBox(height: 8),
                Wrap(spacing: 16, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  const _Leyenda(_PinClinica(internamiento: true, tamano: 22), 'Hospitales y clínicas con internamiento'),
                  FilterChip(
                    avatar: const _PinFarmacia(tamano: 22),
                    label: const Text('Farmacias y boticas'),
                    selected: _verFarmacias,
                    showCheckmark: false,
                    selectedColor: Paleta.cianSuave,
                    side: BorderSide(color: _verFarmacias ? Paleta.accion : Paleta.borde),
                    tooltip: _verFarmacias ? 'Ocultar las farmacias del mapa' : 'Ver las farmacias en el mapa',
                    onSelected: _verCapaFarmacias,
                  ),
                  if (_yo != null) const _Leyenda(_PuntoYo(tamano: 18), 'Tú'),
                ]),
                if (_verFarmacias)
                  ValueListenableBuilder<MapCamera?>(
                    valueListenable: _camara,
                    builder: (_, c, _) => c != null && c.zoom < zoomFarmacias
                        ? const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text('Acerca el mapa para ver las farmacias de la zona.', style: TextStyle(color: Paleta.textoSecundario, fontSize: 14)),
                          )
                        : const SizedBox.shrink(),
                  ),
                if (_cargando || _ubicando || _buscandoFarmacias) const Cargando('Cargando establecimientos…'),
                if (_farmaciasCerca.isNotEmpty) ...[const SizedBox(height: 16), _tarjetaFarmacias()],
                if (_yo != null && _cercanos.isNotEmpty) ...[const SizedBox(height: 16), _tarjetaCercanos()],
                if (_distrito != null && _datos != null) ...[const SizedBox(height: 16), _tarjetaDistrito(establecimientos, lugares)],
              ],
              if (_clinicasDePoliza.isNotEmpty) ...[
                const SizedBox(height: 16),
                Tarjeta(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Titulo('Las que nombra tu póliza', icono: Icons.verified_rounded),
                    const SizedBox(height: 6),
                    const Text('Que tu póliza las nombre no dice para qué coberturas están en convenio: lee la cita.',
                        style: TextStyle(color: Paleta.textoSecundario)),
                    const SizedBox(height: 10),
                    for (final c in _clinicasDePoliza)
                      TarjetaCita({...c, 'n': c['nombre'], 'texto_literal': c['cita']}, EstadoScope.of(context).poliza),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _controles(double ancho) {
    final anchoCampo = ancho > 700 ? 300.0 : double.infinity;
    return Tarjeta(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          FilledButton.icon(
            onPressed: _ubicando ? null : _usarUbicacion,
            icon: const Icon(Icons.my_location_rounded),
            label: Text(_ubicando ? 'Buscando dónde estás…' : 'Clínicas cerca de mí'),
          ),
          OutlinedButton.icon(
            onPressed: _buscandoFarmacias ? null : _farmaciasCercaDeMi,
            icon: const Icon(Icons.local_pharmacy_rounded, color: Paleta.farmacia),
            label: Text(_buscandoFarmacias ? 'Buscando farmacias…' : 'Farmacias cerca de mí'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), side: const BorderSide(color: Paleta.farmacia, width: 1.4),
                foregroundColor: Paleta.texto, backgroundColor: Paleta.superficie),
          ),
          SizedBox(width: ancho > 700 ? 380 : double.infinity, child: _buscador()),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 12, runSpacing: 12, children: [
          SizedBox(
            width: anchoCampo,
            child: DropdownButtonFormField<String>(
              key: ValueKey('dep-$_departamento'),
              initialValue: _departamento,
              isExpanded: true,
              hint: const Text('Elige'),
              decoration: const InputDecoration(labelText: 'Departamento'),
              items: [for (final d in _departamentos) DropdownMenuItem(value: '${d['id']}', child: Text('${d['nombre']}'))],
              onChanged: (v) {
                if (v == null) return;
                _busqueda.clear();
                _elegir(v);
              },
            ),
          ),
          SizedBox(
            width: anchoCampo,
            child: DropdownButtonFormField<String>(
              key: ValueKey('dis-$_departamento-${_distrito == null ? '' : _claveDistrito(_distrito!)}'),
              initialValue: _distrito == null ? null : _claveDistrito(_distrito!),
              isExpanded: true,
              hint: Text(_departamento == null ? 'Primero el departamento' : 'Elige'),
              decoration: const InputDecoration(labelText: 'Distrito'),
              items: [
                for (final d in _distritos)
                  DropdownMenuItem(value: _claveDistrito(d), child: Text('${d['nombre']} (${d['nombre_provincia']})', overflow: TextOverflow.ellipsis))
              ],
              onChanged: (v) {
                final d = _distritos.where((d) => _claveDistrito(d) == v).firstOrNull;
                if (d == null) return;
                _busqueda.clear();
                setState(() => _distrito = d);
                _cargarEstablecimientos();
              },
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _buscador() => Autocomplete<Mapa>(
        textEditingController: _busqueda,
        focusNode: _focoBusqueda,
        displayStringForOption: (d) => '${d['nombre']}',
        optionsBuilder: (v) {
          final q = sinTildes(v.text.trim());
          if (q.length < 2) return const Iterable<Mapa>.empty();
          return _todosLosDistritos.where((d) => sinTildes('${d['nombre']}').contains(q)).take(20);
        },
        onSelected: (d) {
          FocusScope.of(context).unfocus();
          _elegir('${d['departamento']}', provincia: '${d['provincia']}', distrito: '${d['distrito']}');
        },
        fieldViewBuilder: (context, controlador, foco, alEnviar) => TextField(
          controller: controlador,
          focusNode: foco,
          onSubmitted: (_) => alEnviar(),
          decoration: const InputDecoration(labelText: 'Buscar un distrito', prefixIcon: Icon(Icons.search_rounded)),
        ),
        optionsViewBuilder: (context, alElegir, opciones) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: Paleta.superficie,
            elevation: 4,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320, maxWidth: 420),
              child: ListView(shrinkWrap: true, padding: EdgeInsets.zero, children: [
                for (final d in opciones)
                  ListTile(
                    title: Text('${d['nombre']}'),
                    subtitle: Text('${d['nombre_provincia']}, ${d['nombre_departamento']}', style: const TextStyle(color: Paleta.textoSecundario)),
                    onTap: () => alElegir(d),
                  ),
              ]),
            ),
          ),
        ),
      );

  Widget _elMapa(double ancho, List<Lugar> lugares) {
    final enMapa = unoPorSitio([...lugares, for (final c in _cercanos) if (!lugares.any((l) => l.nombre == c.nombre)) c]);
    final farmaciasCerca = unoPorSitio(_farmaciasCerca, metros: 15);
    final centro = _centro ?? _yo ?? (lugares.isNotEmpty ? lugares.first.punto : null);
    if (centro == null) return const SizedBox(height: 0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: ancho > 700 ? 440 : 340,
        child: Semantics(
          label: 'Mapa con ${enMapa.length} hospitales y clínicas${_farmaciasCerca.isNotEmpty ? ', ${_farmaciasCerca.length} farmacias' : ''}'
              '${_yo != null ? ' y tu ubicación' : ''}',
          child: FlutterMap(
            mapController: _mapa,
            options: MapOptions(
              initialCenter: centro,
              initialZoom: _zoomInicial,
              onMapReady: () {
                _mapaListo = true;
                _camara.value = _mapa.camera;
              },
              onPositionChanged: (c, _) {
                // Puede llegar mientras se dibuja el mapa: entonces se anota en el cuadro siguiente.
                if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
                  SchedulerBinding.instance.addPostFrameCallback((_) => _camara.value = c);
                } else {
                  _camara.value = c;
                }
              },
            ),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.renatogates.quecubre'),
              if (_verFarmacias && _farmacias != null)
                ValueListenableBuilder<MapCamera?>(
                  valueListenable: _camara,
                  builder: (_, c, _) => MarkerLayer(markers: [
                    if (c != null && c.zoom >= zoomFarmacias)
                      for (final g in agrupar(
                          unoPorSitio(_farmacias!
                              .map((f) => _farmacia(f))
                              .where((l) => c.visibleBounds.contains(l.punto) && !_farmaciasCerca.any((x) => x.punto == l.punto))
                              .take(300), metros: 15),
                          math.max(15, 42 * metrosPorPixel(c.center.latitude, c.zoom))))
                        if (g.length == 1)
                          Marker(point: g.first.lugar.punto, width: 34, height: 34,
                              child: Tooltip(message: g.first.etiqueta, child: const _PinFarmacia(tamano: 32)))
                        else
                          Marker(point: centroDe(g), width: 42, height: 42,
                              child: Semantics(
                                button: true,
                                label: '${g.length} farmacias juntas. Toca para acercar.',
                                child: GestureDetector(
                                  onTap: () => _mapa.move(centroDe(g), math.min(c.zoom + 2, 18)),
                                  child: _ConCuenta(cuantos: g.length, tamano: 38, child: const _PinFarmacia(tamano: 32)),
                                ),
                              )),
                  ]),
                ),
              // Las más cercanas también se agrupan: a menos de 2 km, varias caen casi en el mismo píxel.
              ValueListenableBuilder<MapCamera?>(
                valueListenable: _camara,
                builder: (_, c, _) {
                  final zoom = c?.zoom ?? _zoomInicial;
                  return MarkerLayer(markers: [
                    for (final g in agrupar(farmaciasCerca, math.max(15, 42 * metrosPorPixel(centro.latitude, zoom))))
                      if (g.length == 1)
                        Marker(point: g.first.lugar.punto, width: 36, height: 36,
                            child: Tooltip(message: g.first.etiqueta, child: const _PinFarmacia(tamano: 34)))
                      else
                        Marker(point: centroDe(g), width: 44, height: 44,
                            child: Semantics(
                              button: true,
                              label: '${g.length} farmacias juntas. Toca para acercar.',
                              child: GestureDetector(
                                onTap: () => _mapa.move(centroDe(g), math.min(zoom + 2, 18)),
                                child: _ConCuenta(cuantos: g.length, tamano: 40, child: const _PinFarmacia(tamano: 34)),
                              ),
                            )),
                  ]);
                },
              ),
              ValueListenableBuilder<MapCamera?>(
                valueListenable: _camara,
                builder: (_, c, _) {
                  final zoom = c?.zoom ?? 13;
                  final metros = math.max(mismoSitioM, separacionPx * metrosPorPixel(centro.latitude, zoom));
                  return MarkerLayer(markers: [
                    for (final g in agrupar(enMapa, metros))
                      if (g.length == 1)
                        Marker(point: g.first.lugar.punto, width: 36, height: 36,
                            child: Tooltip(message: g.first.etiqueta, child: const _PinClinica(internamiento: true, tamano: 36)))
                      else
                        Marker(point: centroDe(g), width: 44, height: 44,
                            child: Semantics(
                              button: true,
                              label: '${g.length} clínicas juntas. Toca para acercar.',
                              child: GestureDetector(
                                onTap: () => _mapa.move(centroDe(g), math.min(zoom + 2, 18)),
                                child: _ConCuenta(cuantos: g.length, tamano: 40, child: const _PinClinica(internamiento: true, tamano: 36)),
                              ),
                            )),
                  ]);
                },
              ),
              MarkerLayer(markers: [
                if (_yo != null)
                  Marker(point: _yo!, width: 30, height: 30, child: const Tooltip(message: 'Tu ubicación', child: _PuntoYo(tamano: 26))),
              ]),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                showFlutterMapAttribution: false,
                attributions: [
                  TextSourceAttribution('Colaboradores de OpenStreetMap', onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'))),
                ],
              ),
              const Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xE6FFFFFF), borderRadius: BorderRadius.all(Radius.circular(6))),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      child: Text('© OpenStreetMap', style: TextStyle(color: Paleta.texto, fontSize: 12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaFarmacias() {
    final enRadio = _farmaciasCerca.where((l) => l.km! <= radioFarmaciasKm).length;
    final fuente = _fuenteFarmacias ?? const {};
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Titulo('Farmacias y boticas cerca de ti', icono: Icons.local_pharmacy_rounded),
        const SizedBox(height: 6),
        Text(
          enRadio > 0
              ? 'Las ${_farmaciasCerca.length == 1 ? 'más cercana' : '${_farmaciasCerca.length} más cercanas'}, a menos de ${radioFarmaciasKm.toStringAsFixed(0)} km de ti.'
              : 'No encontré farmacias a menos de ${radioFarmaciasKm.toStringAsFixed(0)} km de ti. Estas son las más cercanas:',
          style: const TextStyle(color: Paleta.textoSecundario),
        ),
        const SizedBox(height: 6),
        for (final l in _farmaciasCerca) _FilaLugar(l, alTocar: () => _mapa.move(l.punto, 17)),
        const Divider(height: 24),
        Text(
          'Fuente: colaboradores de OpenStreetMap${fuente['corte'] != null ? ', datos al ${fuente['corte']}' : ''}. Licencia ODbL. '
          'Puede faltar alguna o haber cerrado: confirma el horario antes de ir.',
          style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13),
        ),
      ]),
    );
  }

  Widget _tarjetaCercanos() {
    final enRadio = _cercanos.where((l) => l.km! <= radioKm).length;
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Titulo('Con internamiento cerca de ti', icono: Icons.near_me_rounded),
        const SizedBox(height: 6),
        Text(
          enRadio > 0
              ? 'Encontré $enRadio hospital${enRadio == 1 ? '' : 'es'} o clínica${enRadio == 1 ? '' : 's'} con internamiento a menos de ${radioKm.toStringAsFixed(0)} km de ti.'
              : 'No hay hospitales ni clínicas con internamiento a menos de ${radioKm.toStringAsFixed(0)} km de ti. Estos son los más cercanos:',
          style: const TextStyle(color: Paleta.textoSecundario),
        ),
        const SizedBox(height: 6),
        for (final s in unoPorSitio(_cercanos)) _FilaLugar(s.lugar, tambien: s.nombres.skip(1).toList(), alTocar: () => _mapa.move(s.lugar.punto, 15)),
      ]),
    );
  }

  Widget _tarjetaDistrito(List<Mapa> establecimientos, List<Lugar> lugares) {
    final fuente = Map<String, dynamic>.from(_datos?['fuente'] as Map? ?? {});
    final nombre = '${_distrito?['nombre'] ?? 'tu distrito'}';
    final sinCoordenadas = establecimientos.length - lugares.length;
    final sitios = unoPorSitio(lugares);
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Titulo('En $nombre', icono: Icons.list_alt_rounded),
        const SizedBox(height: 6),
        Aviso('${_datos?['aviso'] ?? 'Son establecimientos registrados en SUSALUD, no la red de tu aseguradora.'}',
            icono: Icons.local_hospital_outlined, color: Paleta.parcial),
        const SizedBox(height: 10),
        Text(
          establecimientos.isEmpty
              ? 'No hay hospitales ni clínicas con internamiento registrados en $nombre. Usa «Clínicas cerca de mí» o busca un distrito vecino.'
              : '${sitios.length} hospital${sitios.length == 1 ? '' : 'es'} o clínica${sitios.length == 1 ? '' : 's'} con internamiento '
                  'en el distrito de $nombre'
                  '${sinCoordenadas > 0 ? ' ($sinCoordenadas sin ubicación en el mapa)' : ''}'
                  '${_yo != null ? ', ordenados por distancia a ti' : ''}.',
          style: const TextStyle(color: Paleta.textoSecundario),
        ),
        for (final s in sitios.take(60)) _FilaLugar(s.lugar, tambien: s.nombres.skip(1).toList(), alTocar: () => _mapa.move(s.lugar.punto, 16)),
        if (sitios.length > 60)
          Text('Y ${sitios.length - 60} más en el mapa.', style: const TextStyle(color: Paleta.textoSecundario)),
        const Divider(height: 24),
        Text(
          'Fuente: RENIPRESS, Superintendencia Nacional de Salud (SUSALUD), en datosabiertos.gob.pe'
          '${fuente['corte'] != null ? ', corte del ${fuente['corte']}' : ''}. Licencia ODC-BY. Solo establecimientos activos.',
          style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13),
        ),
      ]),
    );
  }
}

class _FilaLugar extends StatelessWidget {
  const _FilaLugar(this.l, {required this.alTocar, this.tambien = const []});
  final Lugar l;
  final VoidCallback alTocar;
  final List<String> tambien; // otros nombres en el mismo sitio

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: ExcludeSemantics(child: l.farmacia ? const _PinFarmacia(tamano: 28) : _PinClinica(internamiento: l.internamiento, tamano: 28)),
        title: Text(l.nombre),
        subtitle: Text(
          [
            if ((l.distrito ?? '').isNotEmpty) _nombrePropio(l.distrito!),
            if (l.tipo.isNotEmpty && !l.farmacia) l.tipo,
            if (l.km != null) 'a ${textoKm(l.km!)} en línea recta',
            if (tambien.isNotEmpty) 'en la misma cuadra: ${tambien.join(', ')}',
          ].join(' · '),
          style: const TextStyle(color: Paleta.textoSecundario),
        ),
        onTap: alTocar,
      );

  static String _nombrePropio(String s) =>
      s.split(' ').map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1).toLowerCase()).join(' ');
}

/// Las clínicas: un alfiler cuadrado con cruz, en azul.
class _PinClinica extends StatelessWidget {
  const _PinClinica({required this.internamiento, required this.tamano});
  final bool internamiento;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: internamiento ? Paleta.accion : Paleta.textoSecundario,
          borderRadius: BorderRadius.circular(tamano * 0.3),
          border: Border.all(color: Paleta.superficie, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Icon(Icons.local_hospital_rounded, color: Paleta.superficie, size: tamano * 0.62),
      );
}

/// Varios alfileres que en este acercamiento se taparían: el mismo alfiler con cuántos son.
class _ConCuenta extends StatelessWidget {
  const _ConCuenta({required this.cuantos, required this.tamano, required this.child});
  final int cuantos;
  final double tamano;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: tamano,
        height: tamano,
        child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, bottom: 0, child: child),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: Paleta.amarillo,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Paleta.superficie, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text('$cuantos', style: const TextStyle(color: Paleta.texto, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
        ),
      );
}

/// Las farmacias y boticas: un círculo verde con la cruz de farmacia, distinto de las clínicas (cuadradas).
class _PinFarmacia extends StatelessWidget {
  const _PinFarmacia({required this.tamano});
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: Paleta.farmacia,
          shape: BoxShape.circle,
          border: Border.all(color: Paleta.superficie, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Icon(Icons.local_pharmacy_rounded, color: Paleta.superficie, size: tamano * 0.6),
      );
}

/// Tú: un punto redondo oscuro con borde blanco y halo, distinto de las clínicas (cuadradas, con cruz).
class _PuntoYo extends StatelessWidget {
  const _PuntoYo({required this.tamano});
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: Paleta.texto,
          shape: BoxShape.circle,
          border: Border.all(color: Paleta.superficie, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x550A1A6B), blurRadius: 0, spreadRadius: 4)],
        ),
      );
}

class _Leyenda extends StatelessWidget {
  const _Leyenda(this.simbolo, this.texto);
  final Widget simbolo;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        ExcludeSemantics(child: simbolo),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 14)),
      ]);
}
