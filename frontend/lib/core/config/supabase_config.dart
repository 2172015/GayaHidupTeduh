library;

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://nvuyqgodcbjuwlnxmcvx.supabase.co';
  static const String publishableKey =
      'sb_publishable_q2_wE2S-lPEv68kR75FNSQ_nBFtbbtO';

  static SupabaseClient get client => Supabase.instance.client;
}
