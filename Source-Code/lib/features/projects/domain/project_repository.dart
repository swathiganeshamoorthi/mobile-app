import 'package:charitysync/features/causes/domain/cause.dart';

abstract interface class ProjectRepository {
  Stream<List<Cause>> watchAvailableProjects();

  Future<void> createProject({
    required String title,
    required String organization,
    required String category,
    required String description,
    required int goal,
    required int daysLeft,
  });
}
