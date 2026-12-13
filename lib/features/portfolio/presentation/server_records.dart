import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../authentication/data/authentication_providers.dart';

/// The investor's SIPs or orders from the shared server, the same records the
/// web app shows.
enum ServerRecordKind { sips, orders }

class ServerRecord {
  const ServerRecord({
    required this.title,
    required this.detail,
    required this.status,
    required this.tone,
  });

  final String title;
  final String detail;
  final String status;
  final AppStatusTone tone;

  factory ServerRecord.sip(Map<String, dynamic> json) {
    final next = json['nextInstalment'] as String?;
    final status = json['status'] as String;
    return ServerRecord(
      title: json['schemeName'] as String,
      detail: [
        '${formatInr((json['amount'] as num).toDouble())} a month',
        'day ${json['sipDay']}',
        if (status == 'ACTIVE' && next != null) 'next $next',
      ].join(' · '),
      status: switch (status) {
        'ACTIVE' => 'Active',
        'PAUSED' => 'Paused',
        _ => 'Stopped',
      },
      tone: switch (status) {
        'ACTIVE' => AppStatusTone.success,
        'PAUSED' => AppStatusTone.warning,
        _ => AppStatusTone.neutral,
      },
    );
  }

  factory ServerRecord.order(Map<String, dynamic> json) {
    final status = json['status'] as String;
    final lines = (json['lines'] as List<dynamic>).cast<Map<String, dynamic>>();
    return ServerRecord(
      title: lines.map((line) => line['schemeName']).join(', '),
      detail: [
        switch (json['mode']) {
          'SIP' => 'SIP',
          'REDEMPTION' => 'Redemption',
          _ => 'Lump sum',
        },
        if (json['amount'] != null)
          formatInr((json['amount'] as num).toDouble()),
        (json['createdAt'] as String).substring(0, 10),
        json['reference'],
      ].join(' · '),
      status: switch (status) {
        'PENDING' => 'Pending payment',
        'SUCCESSFUL' => 'Allotted',
        'FAILED' => 'Failed',
        _ => 'Processing',
      },
      tone: switch (status) {
        'SUCCESSFUL' => AppStatusTone.success,
        'FAILED' => AppStatusTone.error,
        _ => AppStatusTone.info,
      },
    );
  }
}

final serverRecordsProvider = FutureProvider.autoDispose
    .family<List<ServerRecord>, ServerRecordKind>((ref, kind) async {
      final dio = ref.watch(apiDioProvider);
      final sips = kind == ServerRecordKind.sips;
      final response = await dio.get<Map<String, dynamic>>(
        sips ? '/api/v1/sips' : '/api/v1/orders',
        queryParameters: sips ? null : {'size': 50},
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      return (data['items'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(sips ? ServerRecord.sip : ServerRecord.order)
          .toList();
    }, retry: (_, _) => null);

class ServerRecordsList extends ConsumerWidget {
  const ServerRecordsList({super.key, required this.kind});

  final ServerRecordKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(serverRecordsProvider(kind));
    final what = kind == ServerRecordKind.sips ? 'SIPs' : 'orders';
    return records.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Column(
        children: [
          Text(
            error is DioException
                ? 'Could not load your $what. Check your connection.'
                : 'Could not load your $what.',
          ),
          TextButton(
            onPressed: () => ref.invalidate(serverRecordsProvider(kind)),
            child: const Text('Retry'),
          ),
        ],
      ),
      data: (items) => items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No $what yet.'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.detail,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.secondaryText),
                          ),
                          const SizedBox(height: 8),
                          AppStatusBadge(label: item.status, tone: item.tone),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
