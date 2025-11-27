import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/danio_vial.dart';
import '../services/danios_service.dart';

class DanioFormPage extends StatefulWidget {
  final String? danioId;
  final DanioVial? danioInicial;

  const DanioFormPage({super.key, this.danioId, this.danioInicial});

  bool get esEdicion => danioId != null;

  @override
  State<DanioFormPage> createState() => _DanioFormPageState();
}

class _DanioFormPageState extends State<DanioFormPage> {
  final _tipoCtrl = TextEditingController();
  final _severidadCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  double? _lat;
  double? _lng;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final d = widget.danioInicial;
    if (d != null) {
      _tipoCtrl.text = d.tipo;
      _severidadCtrl.text = d.severidad;
      _descripcionCtrl.text = d.descripcion;
      _lat = d.lat;
      _lng = d.lng;
    }
  }

  @override
  void dispose() {
    _tipoCtrl.dispose();
    _severidadCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _capturarUbicacion() async {
    final perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permiso de ubicación denegado')),
      );
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _lat = pos.latitude;
      _lng = pos.longitude;
    });
  }

  Future<void> _guardar() async {
    if (_tipoCtrl.text.trim().isEmpty ||
        _severidadCtrl.text.trim().isEmpty ||
        _descripcionCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    setState(() => _guardando = true);

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final ahora = DateTime.now();

    final danio = DanioVial(
      id: widget.danioId ?? '',
      userId: widget.danioInicial?.userId ?? uid,
      tipo: _tipoCtrl.text.trim(),
      severidad: _severidadCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      fecha: widget.danioInicial?.fecha ?? ahora,
      lat: _lat,
      lng: _lng,
    );

    try {
      if (widget.esEdicion) {
        await DaniosService.instance.actualizarDanio(danio);
      } else {
        await DaniosService.instance.crearDanio(danio);
      }

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  InputDecoration _inputDeco(String label, {String? hint}) {
    const yellow = Color(0xFFFACC15);

    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide(color: yellow, width: 1.7),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF111827);
    const yellow = Color(0xFFFACC15);

    final esEdicion = widget.esEdicion;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color.fromARGB(221, 253, 245, 0),
        title: Text(
          esEdicion ? 'Editar daño vial' : 'Nuevo daño vial',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [dark, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Card(
                  elevation: 18,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: yellow.withOpacity(0.16),
                              ),
                              child: Text(
                                esEdicion ? 'Modo edición' : 'Nuevo registro',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          controller: _tipoCtrl,
                          decoration: _inputDeco(
                            'Tipo de daño (bache, fisura...)',
                            hint: 'Ej: Fisura, bache, hundimiento',
                          ),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _severidadCtrl,
                          decoration: _inputDeco(
                            'Severidad (leve / media / alta)',
                            hint: 'Ej: leve',
                          ),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _descripcionCtrl,
                          maxLines: 3,
                          decoration: _inputDeco(
                            'Descripción',
                            hint: 'Describe brevemente el daño observado',
                          ),
                        ),
                        const SizedBox(height: 18),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                _lat == null || _lng == null
                                    ? 'Ubicación no capturada'
                                    : 'Lat: ${_lat!.toStringAsFixed(5)}, '
                                          'Lng: ${_lng!.toStringAsFixed(5)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _lat == null || _lng == null
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: _capturarUbicacion,
                              icon: const Icon(Icons.location_pin, size: 18),
                              label: const Text(
                                'Ubicación',
                                style: TextStyle(fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: yellow,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),

                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _guardando ? null : _guardar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: yellow,
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              elevation: 0,
                            ),
                            child: _guardando
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.black87,
                                      ),
                                    ),
                                  )
                                : Text(
                                    esEdicion ? 'Actualizar' : 'Guardar',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
