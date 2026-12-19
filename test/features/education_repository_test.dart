import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/errors/app_exception.dart';
import 'package:surgam_capital/features/education/data/api_education_repository.dart';
import 'package:surgam_capital/features/education/data/mock_education_repository.dart';

void main() {
  test('mock education repository returns six articles', () async {
    final repository = MockEducationRepository();
    final articles = await repository.getArticles();
    expect(articles, hasLength(6));
  });

  test('mock education repository retrieves an article by slug', () async {
    final repository = MockEducationRepository();
    final article = await repository.getArticle('understanding-sip');
    expect(article?.title, 'Understanding SIP');
  });

  test('articles load in the app language with their icons', () async {
    final adapter = _JsonAdapter(200, {
      'success': true,
      'data': [
        {
          'slug': 'understanding-sip',
          'title': 'Understanding SIP',
          'summary': 'Periodic investing.',
          'iconKey': 'autorenew',
        },
        {
          'slug': 'new-topic',
          'title': 'New topic',
          'summary': 'Added later.',
          'iconKey': 'not-in-the-app',
        },
      ],
    });
    final articles = await _repository(adapter).getArticles();

    expect(adapter.request?.path, '/api/v1/content/articles');
    expect(adapter.request?.queryParameters, {'lang': 'hi'});
    expect(articles.first.icon, Icons.autorenew);
    expect(articles.last.icon, Icons.article_outlined);
  });

  test('article details include the sections', () async {
    final article = await _repository(
      _JsonAdapter(200, {
        'success': true,
        'data': {
          'slug': 'understanding-sip',
          'title': 'Understanding SIP',
          'summary': 'Periodic investing.',
          'iconKey': 'autorenew',
          'sections': [
            {'heading': 'A plan', 'body': 'A fixed amount.'},
          ],
        },
      }),
    ).getArticle('understanding-sip');
    expect(article?.sections.single.heading, 'A plan');
  });

  test('an unknown article is null; other failures are errors', () async {
    Map<String, Object> failure(String code) => {
      'success': false,
      'error': {'code': code, 'message': 'Message from the API.'},
    };
    expect(
      await _repository(
        _JsonAdapter(404, failure('NOT_FOUND')),
      ).getArticle('missing'),
      isNull,
    );
    expect(
      _repository(_JsonAdapter(500, failure('INTERNAL'))).getArticle('any'),
      throwsA(isA<AppException>()),
    );
  });
}

ApiEducationRepository _repository(HttpClientAdapter adapter) =>
    ApiEducationRepository(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
      language: 'hi',
    );

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.statusCode, this.body);

  final int statusCode;
  final Map<String, Object> body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
