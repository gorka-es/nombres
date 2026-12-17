import 'package:material_ui/material_ui.dart';

import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';

class PerfilScreen extends StatefulWidget {
  final AuthRepository authRepository;
  final String? nombreInicial;
  final VoidCallback onPerfilGuardado;

  const PerfilScreen({
    super.key,
    required this.authRepository,
    required this.onPerfilGuardado,
    this.nombreInicial,
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final TextEditingController _nombreController;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombreInicial ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _guardarPerfil() async {
    final nombre = _nombreController.text.trim();

    if (nombre.isEmpty) {
      setState(() {
        _error = 'Escribe tu nombre para continuar.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      await widget.authRepository.guardarNombrePerfil(nombre);

      if (!mounted) return;
      widget.onPerfilGuardado();
    } catch (e, stackTrace) {
      debugPrint('ERROR GUARDANDO PERFIL: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _error = 'No se ha podido guardar tu nombre: $e';
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.spa_outlined,
                    size: 76,
                    color: AppTheme.verdeOliva,
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    '¡Bienvenido!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 34,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '¿Cómo te llamas?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 23,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Queremos saber cómo dirigirnos a ti '
                    'cuando descubras nombres especiales.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppTheme.verdeOliva,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.verdeClaro),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          key: const ValueKey('perfil_nombre'),
                          controller: _nombreController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!_guardando) _guardarPerfil();
                          },
                          decoration: InputDecoration(
                            labelText: 'Tu nombre',
                            hintText: 'Escribe tu nombre',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFAD625A),
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            key: const ValueKey('perfil_continuar'),
                            onPressed: _guardando ? null : _guardarPerfil,
                            child: _guardando
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Continuar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
