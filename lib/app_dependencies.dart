import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/local/elecciones_local_repository.dart';
import 'data/local/nombres_local_repository.dart';
import 'data/local/partidas_local_repository.dart';
import 'data/supabase/auth_supabase_repository.dart';
import 'data/supabase/elecciones_supabase_repository.dart';
import 'data/supabase/partidas_supabase_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/elecciones_repository.dart';
import 'repositories/nombres_repository.dart';
import 'repositories/partidas_repository.dart';

class AppDependencies {
  final PartidasRepository partidas;
  final EleccionesRepository elecciones;
  final NombresRepository nombres;
  final AuthRepository auth;

  const AppDependencies({
    required this.partidas,
    required this.elecciones,
    required this.nombres,
    required this.auth,
  });

  /// Configuración de producción: Supabase.
  factory AppDependencies.supabase({AuthRepository? authRepository}) {
    final supabase = Supabase.instance.client;

    final partidasRepository = PartidasSupabaseRepository(supabase: supabase);

    return AppDependencies(
      partidas: partidasRepository,
      elecciones: EleccionesSupabaseRepository(
        supabase: supabase,
        partidasRepository: partidasRepository,
      ),
      nombres: NombresLocalRepository(),
      auth: authRepository ?? AuthSupabaseRepository(supabase),
    );
  }

  /// Configuración local para tests.
  /// No necesita inicializar Supabase.
  factory AppDependencies.local({required AuthRepository authRepository}) {
    return AppDependencies(
      partidas: PartidasLocalRepository(),
      elecciones: EleccionesLocalRepository(),
      nombres: NombresLocalRepository(),
      auth: authRepository,
    );
  }
}
