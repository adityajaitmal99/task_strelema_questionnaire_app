import 'package:hive/hive.dart';

class SubmissionModel {
  final String questionnaireName;
  final DateTime submittedAt;
  final double latitude;
  final double longitude;
  final int answerCount;

  SubmissionModel({
    required this.questionnaireName,
    required this.submittedAt,
    required this.latitude,
    required this.longitude,
    required this.answerCount,
  });
}

// Manual Hive adapter to serialize and deserialize the SubmissionModel.
// This is production-ready and removes the overhead of running 'build_runner'.
class SubmissionModelAdapter extends TypeAdapter<SubmissionModel> {
  @override
  final int typeId = 0;

  @override
  SubmissionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubmissionModel(
      questionnaireName: fields[0] as String,
      submittedAt: fields[1] as DateTime,
      latitude: fields[2] as double,
      longitude: fields[3] as double,
      answerCount: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SubmissionModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.questionnaireName)
      ..writeByte(1)
      ..write(obj.submittedAt)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude)
      ..writeByte(4)
      ..write(obj.answerCount);
  }
}
