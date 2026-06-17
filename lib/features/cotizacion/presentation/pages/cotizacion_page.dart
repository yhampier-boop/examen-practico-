import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/cotizacion_controller.dart';
import '../widgets/cotizacion_card.dart';
import '../widgets/cotizacion_map.dart';

class CotizacionPage extends ConsumerStatefulWidget {
  const CotizacionPage({super.key});

  @override
  ConsumerState<CotizacionPage> createState() => _CotizacionPageState();
}

class _CotizacionPageState extends ConsumerState<CotizacionPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cotizacionProvider.notifier).verificarBiometria();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CotizacionState>(cotizacionProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }

      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    });

    final state = ref.watch(cotizacionProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
        title: const Text('Cotizar Artesanía'),
        actions: [
          IconButton(
            tooltip: 'Historial',
            icon: const Icon(Icons.history),
            onPressed: _mostrarHistorial,
          ),
        ],
      ),
      body: _buildBody(state),
      floatingActionButton: state.isAuthenticated
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF8B4513),
              foregroundColor: Colors.white,
              onPressed: state.isAnalyzing || state.isLoading
                  ? null
                  : _mostrarOpcionesImagen,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Nueva Cotización'),
            )
          : null,
    );
  }

  Widget _buildBody(CotizacionState state) {
    if (state.isLoading && state.analysisResult == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!state.isAuthenticated) {
      return _buildBiometricPrompt();
    }

    if (state.isAnalyzing) {
      return _buildAnalyzingView(state);
    }

    if (state.analysisResult != null) {
      return _buildResultView(state);
    }

    return _buildEmptyView();
  }

  Widget _buildBiometricPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.fingerprint,
                  size: 70,
                  color: Color(0xFF8B4513),
                ),
                const SizedBox(height: 16),
                Text(
                  'Verificación requerida',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Para acceder al módulo de cotización debes verificar tu identidad.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(cotizacionProvider.notifier).verificarBiometria();
                  },
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Verificar biometría'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 64,
                  color: Color(0xFF8B4513),
                ),
                const SizedBox(height: 16),
                Text(
                  'Cotización con IA',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Toma una foto de la artesanía andina para analizar tipo, técnica, origen, materiales y precio estimado.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _mostrarOpcionesImagen,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Crear cotización'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyzingView(CotizacionState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text(
            'Analizando artesanía con Gemini Vision...',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (state.imagePath != null && File(state.imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(state.imagePath!),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (state.analysisResult != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MarkdownBody(data: state.analysisResult!),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultView(CotizacionState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.imagePath != null && File(state.imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(state.imagePath!),
                height: 230,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: MarkdownBody(
                data: state.analysisResult ?? '',
                styleSheet: MarkdownStyleSheet(
                  h2: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  p: const TextStyle(fontSize: 15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (state.ubicacion != null)
            CotizacionMap(ubicacion: state.ubicacion!),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _abrirChatCotizacion(),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Preguntar a Tupac'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: state.isSaving
                      ? null
                      : () {
                          ref
                              .read(cotizacionProvider.notifier)
                              .guardarCotizacion();
                        },
                  icon: state.isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Guardar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () {
                ref.read(cotizacionProvider.notifier).limpiarCotizacion();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Nueva búsqueda'),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Tomar foto'),
                  subtitle: const Text('Usar cámara del dispositivo'),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(cotizacionProvider.notifier).tomarFotoYAnalizar();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Elegir de galería'),
                  subtitle: const Text('Seleccionar una imagen existente'),
                  onTap: () {
                    Navigator.pop(context);
                    ref
                        .read(cotizacionProvider.notifier)
                        .seleccionarGaleriaYAnalizar();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _mostrarHistorial() async {
    await ref.read(cotizacionProvider.notifier).cargarHistorial();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(cotizacionProvider);

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Historial de cotizaciones',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (state.isLoading)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.historial.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('Aún no tienes cotizaciones guardadas.'),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.historial.length,
                          itemBuilder: (context, index) {
                            final cotizacion = state.historial[index];

                            return CotizacionCard(
                              cotizacion: cotizacion,
                              onTap: () {
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _abrirChatCotizacion() {
    final notifier = ref.read(cotizacionProvider.notifier);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CotizacionTupacSheet(notifier: notifier),
    );
  }
}

class CotizacionTupacSheet extends StatefulWidget {
  final CotizacionNotifier notifier;

  const CotizacionTupacSheet({
    super.key,
    required this.notifier,
  });

  @override
  State<CotizacionTupacSheet> createState() => _CotizacionTupacSheetState();
}

class _CotizacionTupacSheetState extends State<CotizacionTupacSheet> {
  final TextEditingController _controller = TextEditingController();
  StreamSubscription<String>? _subscription;
  String _respuesta = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _enviarPregunta() {
    final pregunta = _controller.text.trim();

    if (pregunta.isEmpty) return;

    setState(() {
      _respuesta = '';
      _isLoading = true;
    });

    _subscription?.cancel();
    _subscription = widget.notifier.preguntarATupac(pregunta).listen(
      (chunk) {
        setState(() {
          _respuesta += chunk;
        });
      },
      onError: (error) {
        setState(() {
          _respuesta = 'Error: $error';
          _isLoading = false;
        });
      },
      onDone: () {
        setState(() {
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.78,
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.smart_toy_outlined),
                title: Text('Preguntar a Tupac'),
                subtitle: Text('Consulta sobre la pieza y su valor'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Ejemplo: ¿Este precio es justo?',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _isLoading ? null : _enviarPregunta,
                    ),
                  ),
                  onSubmitted: (_) {
                    if (!_isLoading) _enviarPregunta();
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoading) const LinearProgressIndicator(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _respuesta.isEmpty
                      ? const Text(
                          'Haz una pregunta sobre la cotización generada.',
                        )
                      : MarkdownBody(data: _respuesta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
