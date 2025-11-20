import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:waiting_room_app/geolocation_service.dart';
import 'package:waiting_room_app/models/client.dart';
import 'package:uuid/uuid.dart';
import 'package:waiting_room_app/local_queue_service.dart';

class QueueProvider extends ChangeNotifier {
  /*final List<Client> _clients = [];
  List<Client> get clients => _clients;
  final SupabaseClient _supabase;*/
  StreamSubscription<SupabaseStreamEvent>? _subscription;

  final SupabaseClient _supabase = Supabase.instance.client;
  final LocalQueueService _localDb;
  final GeolocationService _geoService;

  List<Map<String, dynamic>> _clients = [];
  List<Map<String, dynamic>> get clients => _clients;

  QueueProvider({
    LocalQueueService? localDb,
    GeolocationService? geoService,
  })  : _localDb = localDb ?? LocalQueueService(),
        _geoService = geoService ?? GeolocationService() {
    initialize();
  }

  Future<void> initialize() async {
    await _loadQueue();
  }

  Future<void> _loadQueue() async {
    // 1. Load from local DB immediately (offline support)
    _clients = await _localDb.getClients();
    notifyListeners();
    // 2. Sync unsynced records to Supabase
    await _syncLocalToRemote();
    // 3. Subscribe to real-time updates
    _setupRealtimeSubscription();
  }

  Future<void> _syncLocalToRemote() async {
    final unsynced = await _localDb.getUnsyncedClients();
    for (var client in unsynced) {
      try {
        final remoteClient = Map<String, dynamic>.from(client)
          ..remove('is_synced');
        await _supabase.from('clients').upsert(remoteClient);
        await _localDb.markClientAsSynced(client['id'] as String);
        // Optional: update local _clients list to reflect sync status
      } catch (e) {
        // Log error but continue syncing other items
        print('Sync failed for ${client['id']}: $e');
        // In production: consider retry logic or user notification
      }
    }
    // Refresh UI if any sync succeeded
    _clients = await _localDb.getClients();
    notifyListeners();
  }

  Future<void> addClient(String name) async {
    final position = await _geoService.getCurrentPosition();
    final newClient = {
      'id': const Uuid().v4(),
      'name': name,
      'lat': position?.latitude,
      'lng': position?.longitude,
      'created_at': DateTime.now().toIso8601String(),
      'is_synced': 0,
    };
    // Save locally immediately
    await _localDb.insertClientLocally(newClient);
    // Update UI instantly
    _clients.add(newClient);
    _clients.sort((a, b) => a['created_at'].compareTo(b['created_at']));
    notifyListeners();
    // Attempt sync (non-blocking for UX)
    unawaited(_syncLocalToRemote());
  }

  void _setupRealtimeSubscription() {
    _subscription = _supabase
        .from('clients')
        .stream(primaryKey: ['id'])
        .listen((List<Map<String, dynamic>> data) {
          _clients.clear();
          _clients.addAll(data);
          _clients.sort((a, b) => a['created_at'].compareTo(b['created_at']));
          notifyListeners();
        }, onError: (error) {
          debugPrint('Realtime subscription error: $error');
        });
    
  }
  Future<void> removeClient(String id) async {
    try {
      await _supabase.from('clients').delete().eq('id', id);
      debugPrint('Client removed: $id');
    } catch (e) {
      debugPrint('Failed to remove client: $e');
      throw Exception('Failed to remove client');
    }
  }

  // Move to next client in queue
  Future<void> nextClient() async {
    if (_clients.isEmpty) {
      debugPrint('Queue is empty!');
      return;
    }
    final firstClient = _clients.first;
    await removeClient(firstClient['id']);
    debugPrint('Next client: ${firstClient['name']}');
  }
  /*QueueProvider() : _supabase = Supabase.instance.client {
    _fetchInitialClients();
    _setupRealtimeSubscription();
  }
  @visibleForTesting
  QueueProvider.forTesting(this._supabase):super();

  Future<void> _fetchInitialClients() async {
    try {
      final response = await _supabase
          .from('clients')
          .select()
          .order('created_at', ascending: true);
      _clients.clear();
      _clients.addAll((response as List<dynamic>).map((item) => Client.fromMap(item)));
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching clients: $e');
    }
  }

  void _setupRealtimeSubscription() {
    _subscription = _supabase
        .from('clients')
        .stream(primaryKey: ['id'])
        .listen((List<Map<String, dynamic>> data) {
          _clients.clear();
          _clients.addAll(data.map(Client.fromMap));
          _clients.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          notifyListeners();
        }, onError: (error) {
          debugPrint('Realtime subscription error: $error');
        });
  }

  Future<void> addClient(String name) async {
    if (name.trim().isEmpty) {
      debugPrint('Cannot add empty client name');
      return;
    }
    try {
      await _supabase.from('clients').insert({'name': name.trim()});
      debugPrint('Client added: $name');
    } catch (e) {
      debugPrint('Failed to add client: $e');
      throw Exception('Failed to add client');
    }
  }

  Future<void> removeClient(String id) async {
    try {
      await _supabase.from('clients').delete().eq('id', id);
      debugPrint('Client removed: $id');
    } catch (e) {
      debugPrint('Failed to remove client: $e');
      throw Exception('Failed to remove client');
    }
  }

  Future<void> nextClient() async {
    if (_clients.isEmpty) {
      debugPrint('Queue is empty!');
      return;
    }
    final firstClient = _clients.first;
    await removeClient(firstClient.id);
    debugPrint('Next client: ${firstClient.name}');
  }
  
  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }*/
}
