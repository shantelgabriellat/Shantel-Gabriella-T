import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard/student_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const StanesActivityHub());
}

class StanesActivityHub extends StatelessWidget {
  const StanesActivityHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stanes Activity Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkPepsiBlueTheme,
      home: const StudentDashboard(),
    );
  }
}
