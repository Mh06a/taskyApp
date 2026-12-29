import 'dart:convert';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';

final class RecurrenceRuleModel extends RecurrenceRule {
  RecurrenceRuleModel({
    required super.frequency,
    super.interval = 1,
    super.daysOfWeek,
    super.endDate,
    super.occurrenceCount,
  });

  factory RecurrenceRuleModel.fromEntity(RecurrenceRule rule) {
    return RecurrenceRuleModel(
      frequency: rule.frequency,
      interval: rule.interval,
      daysOfWeek: rule.daysOfWeek,
      endDate: rule.endDate,
      occurrenceCount: rule.occurrenceCount,
    );
  }

  factory RecurrenceRuleModel.fromJson(Map<String, dynamic> json) {
    final endDateMs = json['endDate'] as int?;
    final daysOfWeekRaw = json['daysOfWeek'] as List<dynamic>?;
    final freqStr = json['frequency'] as String?;

    if (freqStr == null) {
      throw const StorageException(
        'Corrupted recurrence rule data: missing frequency.',
      );
    }

    final frequency = RecurrenceFrequency.values
        .where((f) => f.name == freqStr)
        .firstOrNull;
    if (frequency == null) {
      throw StorageException(
        'Corrupted recurrence rule data: unknown frequency "$freqStr".',
      );
    }

    return RecurrenceRuleModel(
      frequency: frequency,
      interval: (json['interval'] as int?) ?? 1,
      daysOfWeek: daysOfWeekRaw?.map((e) => e as int).toList(),
      endDate: endDateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(endDateMs)
          : null,
      occurrenceCount: json['occurrenceCount'] as int?,
    );
  }

  static RecurrenceRuleModel? fromJsonString(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final decoded = json.decode(jsonString);
      if (decoded is! Map<String, dynamic>) {
        throw const StorageException(
          'Corrupted recurrence rule data: not a JSON object.',
        );
      }
      return RecurrenceRuleModel.fromJson(decoded);
    } catch (e) {
      if (e is StorageException || e is ArgumentError) {
        rethrow;
      }
      throw StorageException('Corrupted recurrence rule data in database: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'frequency': frequency.name,
      'interval': interval,
      'daysOfWeek': daysOfWeek,
      'endDate': endDate?.millisecondsSinceEpoch,
      'occurrenceCount': occurrenceCount,
    };
  }

  String toJsonString() {
    return json.encode(toJson());
  }
}
