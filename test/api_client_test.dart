import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const testBaseUrl = 'http://example.test';

  group('ApiClient - Education endpoints', () {
    test('getEducations returns parsed list on HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$testBaseUrl/api/v1/education/');
        expect(request.headers['Accept'], 'application/json');

        final mockResponse = jsonEncode([
          {
            'id': 'edu-1',
            'institution_name': 'Universitas Indonesia',
            'description': 'Ilmu Komputer',
            'thumbnail': 'https://example.com/ui.png',
            'started_at': '2025-08-01',
            'ended_at': null,
            'is_ongoing': true,
          },
          {
            'id': 'edu-2',
            'institution_name': 'SMA Negeri 1',
            'description': 'IPA',
            'thumbnail': '',
            'started_at': '2022-07-15',
            'ended_at': '2025-05-20',
            'is_ongoing': false,
          },
        ]);

        return http.Response(mockResponse, 200);
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: testBaseUrl);

      final result = await apiClient.getEducations();

      expect(result, hasLength(2));
      expect(result[0].id, 'edu-1');
      expect(result[0].institutionName, 'Universitas Indonesia');
      expect(result[0].description, 'Ilmu Komputer');
      expect(result[0].thumbnail, 'https://example.com/ui.png');
      expect(result[0].startedAt, DateTime(2025, 8, 1));
      expect(result[0].endedAt, isNull);
      expect(result[0].isOngoing, isTrue);

      expect(result[1].id, 'edu-2');
      expect(result[1].endedAt, DateTime(2025, 5, 20));
      expect(result[1].isOngoing, isFalse);
    });

    test('getEducations throws ApiException on non-2xx response', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"detail": "Server error"}', 500);
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: testBaseUrl);

      expect(
        () => apiClient.getEducations(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('createEducation sends Authorization header & serialized JSON on HTTP 201', () async {
      const dummyToken = 'secret-token-123';

      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$testBaseUrl/api/v1/education/');
        expect(request.headers['Authorization'], 'Token $dummyToken');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['institution_name'], 'Universitas Indonesia');
        expect(body['started_at'], '2025-08-01');
        expect(body.containsKey('id'), isFalse);
        expect(body.containsKey('is_ongoing'), isFalse);

        final responseJson = jsonEncode({
          'id': 'edu-new-99',
          'institution_name': body['institution_name'],
          'description': body['description'],
          'thumbnail': body['thumbnail'],
          'started_at': body['started_at'],
          'ended_at': body['ended_at'],
          'is_ongoing': true,
        });

        return http.Response(responseJson, 201);
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: testBaseUrl);
      final input = Education(
        institutionName: 'Universitas Indonesia',
        description: 'Ilmu Komputer',
        startedAt: DateTime(2025, 8, 1),
      );

      final created = await apiClient.createEducation(input, token: dummyToken);

      expect(created.id, 'edu-new-99');
      expect(created.institutionName, 'Universitas Indonesia');
      expect(created.isOngoing, isTrue);
    });

    test(
      'createEducation throws ApiException(401) when token is invalid',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('{"detail": "Invalid token."}', 401);
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: testBaseUrl);
        final input = Education(
          institutionName: 'Universitas Indonesia',
          description: 'Ilmu Komputer',
          startedAt: DateTime(2025, 8, 1),
        );

        expect(
          () => apiClient.createEducation(input, token: 'bad-token'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );
  });
}
