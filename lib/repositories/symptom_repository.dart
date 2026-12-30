import '../models/symptom_log.dart';
import 'base_repository.dart';

class SymptomRepository extends BaseRepository<SymptomLog> {
  SymptomRepository() : super('symptom_logs');

  @override
  SymptomLog fromMap(Map<String, dynamic> map) {
    return SymptomLog.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(SymptomLog item) {
    return item.toMap();
  }

  Future<List<SymptomLog>> getSymptomHistory() async {
    return getAll(orderBy: 'id DESC');
  }

  Future<SymptomLog?> getLatestSymptom() async {
    final result = await getAll(orderBy: 'id DESC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<int> addSymptom(SymptomLog symptom) async {
    return insert(symptom);
  }

  Future<int> deleteSymptom(int id) async {
    return delete(id);
  }
}
