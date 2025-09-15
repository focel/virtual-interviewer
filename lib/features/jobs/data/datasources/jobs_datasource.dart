import '../models/job_model.dart';

abstract class JobsDataSource {
  Future<List<JobModel>> getAllJobs();
  Future<JobModel> createJob({
    required String jobRole,
    required String description,
  });
  Future<void> deleteJob(int jobId);
}