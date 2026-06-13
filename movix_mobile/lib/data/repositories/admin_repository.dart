import '../datasources/admin_remote_datasource.dart';
import '../models/admin_stats_model.dart';
import '../models/admin_user_model.dart';
import '../models/movie_form_model.dart';
import '../models/movie_model.dart';

class AdminRepository {
  AdminRepository(this._remoteDataSource);

  final AdminRemoteDataSource _remoteDataSource;

  Future<AdminStats> stats() => _remoteDataSource.fetchStats();

  Future<List<Movie>> movies() => _remoteDataSource.fetchMovies();

  Future<Movie> createMovie(MovieFormData form) {
    return _remoteDataSource.createMovie(form);
  }

  Future<Movie> updateMovie(String id, MovieFormData form) {
    return _remoteDataSource.updateMovie(id, form);
  }

  Future<void> deleteMovie(String id) {
    return _remoteDataSource.deleteMovie(id);
  }

  Future<List<AdminUser>> users() => _remoteDataSource.fetchUsers();

  Future<AdminUser> createUser(UserFormData form) {
    return _remoteDataSource.createUser(form);
  }

  Future<AdminUser> updateUser(int id, UserFormData form) {
    return _remoteDataSource.updateUser(id, form);
  }

  Future<void> deleteUser(int id) {
    return _remoteDataSource.deleteUser(id);
  }
}
