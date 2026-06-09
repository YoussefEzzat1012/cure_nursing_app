import '../entities/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardUseCase {
  final DashboardRepository _repo;
  GetDashboardUseCase(this._repo);

  Future<DashboardData> call() => _repo.getDashboard();
}
