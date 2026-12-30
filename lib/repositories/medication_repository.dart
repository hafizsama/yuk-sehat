import '../models/medication.dart';
import 'base_repository.dart';

class MedicationRepository extends BaseRepository<Medication> {
  MedicationRepository() : super('medications');

  @override
  Medication fromMap(Map<String, dynamic> map) {
    return Medication.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(Medication item) {
    return item.toMap();
  }

  Future<List<Medication>> getMedications() async {
    return getAll(orderBy: 'id DESC');
  }

  Future<int> addMedication(Medication medication) async {
    return insert(medication);
  }

  Future<int> updateMedication(int id, Medication medication) async {
    return update(id, medication);
  }

  Future<int> deleteMedication(int id) async {
    return delete(id);
  }
}
