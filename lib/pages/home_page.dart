import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/danio_vial.dart';
import '../services/danios_service.dart';
import 'danio_form_page.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF111827); // casi negro
    const yellow = Color(0xFFFACC15); // amarillo
    const bg = Color(0xFFFFFBF0); // cremita de fondo

    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'Usuario sin correo';

    return Scaffold(
      backgroundColor: bg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: yellow,
        foregroundColor: dark,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo daño'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DanioFormPage()),
          );
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [dark, yellow],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        child: const Icon(
                          Icons.traffic_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'InfraRoad FL',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _logout(context),
                        icon: const Icon(Icons.logout),
                        color: Colors.white,
                        tooltip: 'Cerrar sesión',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  'Daños viales reportados',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: dark,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // LISTA DE DAÑOS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _DaniosList(userId: user?.uid ?? ''),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaniosList extends StatelessWidget {
  final String userId;

  const _DaniosList({required this.userId});

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF111827);
    const yellow = Color(0xFFFACC15);

    if (userId.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Text('No se encontró el usuario actual'),
      );
    }

    return StreamBuilder<List<DanioVial>>(
      stream: DaniosService.instance.streamDaniosUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'Error al cargar los datos: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final danios = snapshot.data ?? [];

        if (danios.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'Aún no hay daños registrados.\nToca el botón "+" para agregar uno.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: danios.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final danio = danios[index];
            final fechaStr = danio.fecha.toLocal().toString().substring(0, 19);

            final color = danio.severidad.toLowerCase().contains('alta')
                ? const Color(0xFFB91C1C) // rojo fuerte
                : danio.severidad.toLowerCase().contains('media')
                ? const Color(0xFFEAB308) // amarillo fuerte
                : const Color(0xFF16A34A); // verde

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DanioFormPage(danioId: danio.id, danioInicial: danio),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.white, yellow.withOpacity(0.35)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // primera fila: título + botón eliminar
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withOpacity(0.15),
                            ),
                            child: Icon(
                              Icons.warning_amber_rounded,
                              color: color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  danio.tipo,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: dark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  danio.descripcion,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              final confirm =
                                  await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Eliminar daño'),
                                      content: const Text(
                                        '¿Seguro que deseas eliminar este registro?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancelar'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text(
                                            'Eliminar',
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ) ??
                                  false;

                              if (confirm) {
                                await DaniosService.instance.eliminarDanio(
                                  danio.id,
                                );
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.redAccent,
                            tooltip: 'Eliminar',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // ubicación
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: dark,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              danio.lat == null || danio.lng == null
                                  ? 'Ubicación no registrada'
                                  : 'Lat: ${danio.lat!.toStringAsFixed(5)}, '
                                        'Lng: ${danio.lng!.toStringAsFixed(5)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // fecha
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: dark),
                          const SizedBox(width: 4),
                          Text(
                            fechaStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
