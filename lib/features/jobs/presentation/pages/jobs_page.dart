import 'package:flutter/material.dart';
import '../../data/datasources/jobs_datasource_impl.dart';
import '../../data/models/job_model.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final JobsDataSourceImpl _jobsDataSource = JobsDataSourceImpl();
  List<JobModel> _jobs = [];
  JobModel? _selectedJob;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final jobs = await _jobsDataSource.getAllJobs();
      setState(() {
        _jobs = jobs;
        _isLoading = false;
        // Seleccionar el primer job por defecto si existe
        if (jobs.isNotEmpty) {
          _selectedJob = jobs.first;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB), // Background beige
      appBar: AppBar(
        title: const Text('Jobs'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Botones del header como en Figma
          IconButton(
            onPressed: () {},
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 16),
                SizedBox(width: 4),
                Text('Sort', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.view_column, size: 16),
                SizedBox(width: 4),
                Text('Columns', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.filter_alt, size: 16),
                SizedBox(width: 4),
                Text('Filter', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF6ECCC4), width: 2),
          ),
          child: Column(
            children: [
              // Header con títulos de columnas
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF6ECCC4), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'JOB_ROLE',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'DESCRIPTION',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Contenido principal
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Columna JOB_ROLE (Dropdown)
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownButtonFormField<JobModel>(
                              value: _selectedJob,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(4),
                                  borderSide: BorderSide(color: Colors.grey[300]!),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              hint: const Text('Select job role'),
                              items: _jobs.map((job) {
                                return DropdownMenuItem<JobModel>(
                                  value: job,
                                  child: Text(
                                    job.jobRole,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList(),
                              onChanged: (JobModel? value) {
                                setState(() {
                                  _selectedJob = value;
                                });
                              },
                              isExpanded: true,
                            ),

                            // Lista de opciones visible (como en Figma)
                            if (_jobs.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: ListView.builder(
                                  itemCount: _jobs.length,
                                  itemBuilder: (context, index) {
                                    final job = _jobs[index];
                                    final isSelected = _selectedJob?.idJob == job.idJob;

                                    return Container(
                                      color: isSelected
                                          ? const Color(0xFF6ECCC4).withOpacity(0.1)
                                          : null,
                                      child: ListTile(
                                        title: Text(
                                          job.jobRole,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        onTap: () {
                                          setState(() {
                                            _selectedJob = job;
                                          });
                                        },
                                        dense: true,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(width: 24),

                      // Columna DESCRIPTION
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Descripción del job seleccionado
                            if (_selectedJob != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _selectedJob!.description,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),

                              const SizedBox(height: 16),


                              const SizedBox(height: 16),

                              // Botón generate questions
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _generateQuestions,
                                  icon: const Icon(Icons.auto_awesome, size: 16),
                                  label: const Text('generate questions'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6ECCC4),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                ),
                              ),
                            ] else ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Select a job role to see description',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _generateQuestions() {
    if (_selectedJob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un trabajo primero'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // TODO: Implementar generación de preguntas
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Generando preguntas para ${_selectedJob!.jobRole}...'),
        backgroundColor: const Color(0xFF6ECCC4),
      ),
    );
  }
}