// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_report.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WeeklyReportAdapter extends TypeAdapter<WeeklyReport> {
  @override
  final int typeId = 5;

  @override
  WeeklyReport read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WeeklyReport(
      id: fields[0] as String,
      weekStart: fields[1] as DateTime,
      aiSummary: fields[2] as String,
      suggestions: (fields[3] as List).cast<String>(),
      generatedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WeeklyReport obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.weekStart)
      ..writeByte(2)
      ..write(obj.aiSummary)
      ..writeByte(3)
      ..write(obj.suggestions)
      ..writeByte(4)
      ..write(obj.generatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyReportAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
