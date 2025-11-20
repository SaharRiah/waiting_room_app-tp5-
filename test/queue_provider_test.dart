import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:waiting_room_app/queue_provider.dart';
import 'mocks.mocks.dart';

/*void main() {
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilder mockFilterBuilder;
  late QueueProvider provider;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilder = MockPostgrestFilterBuilder();
    provider = QueueProvider.forTesting(mockClient);
  });

  test('addClient calls insert with correct data', () async {
    when(mockClient.from('clients')).thenReturn(mockQueryBuilder);
   
    when(mockQueryBuilder.insert(any)).thenReturn(mockFilterBuilder);

    when(mockFilterBuilder.then(any, onError: anyNamed('onError')))
        .thenAnswer((_) async => []);

    await provider.addClient("Alice");

    verify(mockClient.from('clients')).called(1);
    verify(mockQueryBuilder.insert({'name': 'Alice'})).called(1);
  });

  test('addClient ignore les noms vides', () async {
    when(mockClient.from('clients')).thenReturn(mockQueryBuilder);
    
    await provider.addClient('');
    
    verifyNever(mockQueryBuilder.insert(any));
  });

  test('addClient trim le nom avant insertion', () async {
    when(mockClient.from('clients')).thenReturn(mockQueryBuilder);
    when(mockQueryBuilder.insert(any)).thenReturn(mockFilterBuilder);
    when(mockFilterBuilder.then(any, onError: anyNamed('onError')))
        .thenAnswer((_) async => []);

    await provider.addClient('  Bob  ');

    verify(mockQueryBuilder.insert({'name': 'Bob'})).called(1);
  });

  test('removeClient appelle delete avec le bon ID', () async {
    const testId = 'test-uuid-123';
    
    when(mockClient.from('clients')).thenReturn(mockQueryBuilder);
    when(mockQueryBuilder.delete()).thenReturn(mockFilterBuilder);
    when(mockFilterBuilder.eq('id', testId)).thenReturn(mockFilterBuilder);
    when(mockFilterBuilder.then(any, onError: anyNamed('onError')))
        .thenAnswer((_) async => []);

    await provider.removeClient(testId);

    verify(mockClient.from('clients')).called(1);
    verify(mockQueryBuilder.delete()).called(1);
    verify(mockFilterBuilder.eq('id', testId)).called(1);
  });

  test('nextClient ne fait rien si la queue est vide', () async {
    await provider.nextClient();

    verifyNever(mockQueryBuilder.delete());
  });

  test('clients getter retourne une liste vide initialement', () {
    expect(provider.clients, isEmpty);
    expect(provider.clients, isA<List>());
  });
}
*/