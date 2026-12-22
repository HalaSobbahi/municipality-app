
import 'package:supabase_flutter/supabase_flutter.dart';

class WaterDistributionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> fetchWaterDistribution() async {
    // Read the current water distribution settings.
    final settings = await _supabase
        .from('water_distribution_settings')
        .select('is_active, current_sector')
        .eq('id', 1)
        .maybeSingle();

    // Find the next future schedule.
    final now = DateTime.now().toUtc().toIso8601String();

    final nextSchedule = await _supabase
        .from('water_distribution')
        .select('sector, status, start_at, end_at')
        .eq('status', 'scheduled')
        .gte('start_at', now)
        .order('start_at', ascending: true)
        .limit(1)
        .maybeSingle();

    return {
      'is_active': settings?['is_active'] ?? false,
      'current_sector': settings?['current_sector'],
      'next_schedule': nextSchedule,
    };
  }
}
