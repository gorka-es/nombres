import 'package:material_ui/material_ui.dart';

import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';

class AccesoScreen extends StatefulWidget {
  final AuthRepository authRepository;

  const AccesoScreen({super.key, required this.authRepository});

  @override
  State<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends State<AccesoScreen> {
  bool _cargando = false;
  String? _error;

  Future<void> _iniciarSesionGoogle() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      await widget.authRepository.iniciarSesionConGoogle();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'No se ha podido iniciar sesión con Google. '
            'Inténtalo de nuevo.';
        _cargando = false;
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
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      color: AppTheme.verdeClaro,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.arena, width: 1),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 62,
                      color: AppTheme.verdeOliva,
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Nombres',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 43,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textoPrincipal,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 55, height: 1, color: AppTheme.arena),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.favorite,
                          size: 15,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                      Container(width: 55, height: 1, color: AppTheme.arena),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Cada nombre tiene una historia.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 23,
                      height: 1.4,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Inicia sesión para comenzar a descubrir '
                    'nombres especiales y guardar vuestras elecciones.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppTheme.verdeOliva,
                    ),
                  ),

                  const SizedBox(height: 42),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.verdeClaro, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.textoPrincipal.withValues(
                            alpha: 0.05,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Bienvenido',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 23,
                            color: AppTheme.textoPrincipal,
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'Accede de forma segura con tu cuenta de Google.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppTheme.verdeOliva,
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            key: const ValueKey('acceso_google'),
                            onPressed: _cargando ? null : _iniciarSesionGoogle,
                            icon: _cargando
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.login),
                            label: Text(
                              _cargando
                                  ? 'Conectando...'
                                  : 'Continuar con Google',
                            ),
                          ),
                        ),

                        if (_error != null) ...[
                          const SizedBox(height: 18),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFAD625A),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 15,
                        color: AppTheme.verdeSalvia,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Una bonita historia empieza aquí',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.verdeOliva,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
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
