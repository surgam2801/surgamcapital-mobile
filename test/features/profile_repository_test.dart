import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/features/profile/data/profile_repository.dart';
import 'package:surgam_capital/features/profile/domain/investor_profile.dart';

void main() {
  test('sends a nominee the way the API reads it', () async {
    final adapter = _EchoAdapter();
    final repository = ApiProfileRepository(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final saved = await repository.saveNominees([
      Nominee(
        fullName: 'Meera Nair',
        relationship: 'Sister',
        dateOfBirth: DateTime(1996, 1, 9),
        sharePct: 100,
      ),
    ]);

    final body = adapter.request!.data as Map<String, dynamic>;
    final sent = (body['nominees'] as List).single as Map<String, dynamic>;
    expect(adapter.request!.method, 'PUT');
    expect(adapter.request!.path, '/api/v1/investors/me/nominees');
    expect(sent['dateOfBirth'], '1996-01-09');
    expect(saved.nominees.single.dateOfBirth, DateTime(1996, 1, 9));
  });
}

/// Answers with the nominees it was sent, like the API does.
class _EchoAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final body = options.data as Map<String, dynamic>;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'optedOut': false, 'nominees': body['nominees']},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
