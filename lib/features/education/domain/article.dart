import 'package:flutter/material.dart';

import '../../../core/network/api_data.dart';

class ArticleSection {
  const ArticleSection({required this.heading, required this.body});

  factory ArticleSection.fromJson(Map<String, dynamic> json) => ArticleSection(
    heading: json['heading'] as String,
    body: json['body'] as String,
  );

  final String heading;
  final String body;
}

class EducationArticle {
  const EducationArticle({
    required this.slug,
    required this.title,
    required this.summary,
    required this.icon,
    this.sections = const [],
  });

  factory EducationArticle.fromJson(Map<String, dynamic> json) =>
      EducationArticle(
        slug: json['slug'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        icon: _icons[json['iconKey']] ?? Icons.article_outlined,
        sections: jsonObjects(
          json['sections'],
        ).map(ArticleSection.fromJson).toList(),
      );

  static const _icons = {
    'account_balance': Icons.account_balance_outlined,
    'category': Icons.category_outlined,
    'autorenew': Icons.autorenew,
    'show_chart': Icons.show_chart,
    'calculate': Icons.calculate_outlined,
    'pie_chart': Icons.pie_chart_outline,
  };

  final String slug;
  final String title;
  final String summary;
  final IconData icon;

  /// Only with the details of one article.
  final List<ArticleSection> sections;
}
