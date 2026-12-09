import 'package:flutter/material.dart';
import 'app.dart';
import 'core/notifications/notification_service.dart';
import 'core/supabase/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await NotificationService.instance.init();
  runApp(const MyApp());
}
