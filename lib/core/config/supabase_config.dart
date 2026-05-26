import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_config.dart';

/// Supabase initialization and client access.
abstract final class SupabaseConfig {
  // ── Initialization ────────────────────────────────────────────
  /// Call once in main() before runApp().
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      debug: AppConfig.isDev,
    );
  }

  // ── Client access ─────────────────────────────────────────────
  static SupabaseClient get client => Supabase.instance.client;

  // ── Auth shortcuts ────────────────────────────────────────────
  static GoTrueClient get auth => client.auth;
  static User? get currentUser => auth.currentUser;
  static Session? get currentSession => auth.currentSession;
  static bool get isAuthenticated => currentUser != null;

  // ── Table references ──────────────────────────────────────────
  static SupabaseQueryBuilder get usersTable => client.from('users');
  static SupabaseQueryBuilder get profilesTable => client.from('profiles');
  static SupabaseQueryBuilder get categoriesTable => client.from('categories');
  static SupabaseQueryBuilder get requirementsTable => client.from('requirements');
  static SupabaseQueryBuilder get bidsTable => client.from('bids');
  static SupabaseQueryBuilder get chatsTable => client.from('chats');
  static SupabaseQueryBuilder get messagesTable => client.from('messages');
  static SupabaseQueryBuilder get notificationsTable => client.from('notifications');
  static SupabaseQueryBuilder get reviewsTable => client.from('reviews');
  static SupabaseQueryBuilder get verificationTable => client.from('verification_records');
  static SupabaseQueryBuilder get portfolioTable => client.from('portfolio_items');
  static SupabaseQueryBuilder get providerServicesTable => client.from('provider_services');
  static SupabaseQueryBuilder get serviceAreasTable => client.from('service_areas');
  static SupabaseQueryBuilder get walletTable => client.from('wallets');
  static SupabaseQueryBuilder get transactionsTable => client.from('transactions');
  static SupabaseQueryBuilder get subscriptionsTable => client.from('subscriptions');
  static SupabaseQueryBuilder get aiLogsTable => client.from('ai_logs');

  // ── Storage buckets ───────────────────────────────────────────
  static StorageFileApi get avatarsBucket => client.storage.from('avatars');
  static StorageFileApi get portfolioBucket => client.storage.from('portfolio');
  static StorageFileApi get verificationBucket => client.storage.from('verification');
  static StorageFileApi get chatFilesBucket => client.storage.from('chat_files');
  static StorageFileApi get requirementsBucket => client.storage.from('requirements');

  // ── Realtime ──────────────────────────────────────────────────
  static RealtimeChannel subscribeToChat(
    String chatId, {
    required void Function(Map<String, dynamic>) onMessage,
  }) {
    return client
        .channel('chat:$chatId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'chat_id',
            value: chatId,
          ),
          callback: (payload) => onMessage(payload.newRecord),
        )
        .subscribe();
  }

  static RealtimeChannel subscribeToNotifications(
    String userId, {
    required void Function(Map<String, dynamic>) onNotification,
  }) {
    return client
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) => onNotification(payload.newRecord),
        )
        .subscribe();
  }

  // ── Public profile view ───────────────────────────────────────
  /// Uses the secure view that hides phone/email/whatsapp
  static SupabaseQueryBuilder get publicProfilesView =>
      client.from('public_profiles');
}
