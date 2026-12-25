import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:c45_design_system/design_system.dart';

import 'core/config/app_logging.dart';
import 'core/config/density.dart';
import 'core/config/env.dart';
import 'core/config/env_banner.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/session/session_controller.dart';
import 'core/supabase/supabase_module.dart';
import 'features/tenant_context/presentation/tenant_access_lost_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  configureAppLogging(logLevelName: Env.logLevel);

  await Supabase.initialize(
    url: Env.supabaseConnectionUrl,
    publishableKey: Env.supabaseAnonKey,
    headers: const {'X-C45-App': 'tenant_app'},
    debug: false,
  );

  await initDependencies(supabaseModule: SupabaseModule(Supabase.instance.client));

  runApp(const ErpApp());
}

class ErpApp extends StatelessWidget {
  const ErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    final density = erpDensityMode();
    return MaterialApp.router(
      title: Env.appTitle,
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightThemeForDensity(density),
      darkTheme: VTheme.darkThemeForDensity(density),
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      builder: (context, child) => EnvBanner(
        child: TenantAccessLostListener(
          session: getIt<SessionController>(),
          router: appRouter,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
