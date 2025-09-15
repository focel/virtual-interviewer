import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job_model.dart';
import 'jobs_datasource.dart';

class JobsDataSourceImpl implements JobsDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<List<JobModel>> getAllJobs() async {
    try {
      final response = await _supabase
          .from('jobs')
          .select('*')
          .order('timestamp_created', ascending: false);

      return (response as List)
          .map((json) => JobModel.fromSupabase(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener jobs: ${e.toString()}');
    }
  }

  @override
  Future<JobModel> createJob({
    required String jobRole,
    required String description,
  }) async {
    try {
      final response = await _supabase
          .from('jobs')
          .insert({
        'job_role': jobRole,
        'description': description,
        'timestamp_created': DateTime.now().toIso8601String(),
      })
          .select()
          .single();

      return JobModel.fromSupabase(response);
    } catch (e) {
      throw Exception('Error al crear job: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteJob(int jobId) async {
    try {
      await _supabase.from('jobs').delete().eq('id_job', jobId);
    } catch (e) {
      throw Exception('Error al eliminar job: ${e.toString()}');
    }
  }
}