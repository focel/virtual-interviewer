import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/candidate_model.dart';
import '../models/interview_model.dart';
import 'candidates_datasource.dart';
import 'dart:math';

class CandidatesDataSourceImpl implements CandidatesDataSource {
  final SupabaseClient supabase = Supabase.instance.client;

  // Generar token aleatorio de 6 caracteres
  String _generateAccessToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  @override
  Future<CandidateModel> createCandidate({
    required String name,
    required String lastName,
    required String phoneNum,
    required String email,
    required int age,
    required String linkedinUrl,
    String? resume,
  }) async {
    try {
      // Generar token único
      final accessToken = _generateAccessToken();

      // Crear candidato en tabla 'candidates'
      final candidateResponse = await supabase
          .from('candidates')
          .insert({
        'name': name,
        'last_name': lastName,
        'phone_num': phoneNum,
        'email': email,
        'age': age,
        'linkedin_url': linkedinUrl,
        'resume': resume,
        'access_token': accessToken,
        'timestamp_created': DateTime.now().toIso8601String(),
      })
          .select()
          .single();

      // Obtener id_rol para candidato
      final rolResponse = await supabase
          .from('rol_user')
          .select('id_rol')
          .eq('role_name', 'candidate')
          .single();

      // Crear usuario para login con token
      await supabase
          .from('users')
          .insert({
        'id_rol': rolResponse['id_rol'],
        'name_user': '$name $lastName',
        'email_user': email,
        'password': accessToken, // Usar token como password
        'phone_user': phoneNum,
        'access_token': accessToken,
        'timestamp_created': DateTime.now().toIso8601String(),
      });

      return CandidateModel.fromSupabase(candidateResponse);
    } catch (e) {
      throw Exception('Error al crear candidato: ${e.toString()}');
    }
  }
// Método para obtener entrevistas de un candidato específico
  Future<List<Map<String, dynamic>>> getInterviewsByCandidateCredentials({
    required String phoneNum,
    required String accessToken,
  }) async {
    try {
      final response = await supabase
          .from('interviews')
          .select('''
          id_interview,
          is_complete,
          interview_start_time,
          timestamp_created,
          jobs!inner(job_role, description),
          users!inner(
            phone_user,
            access_token,
            candidates!inner(name, last_name)
          )
        ''')
          .eq('users.phone_user', phoneNum)
          .eq('users.access_token', accessToken)
          .order('timestamp_created', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Error al obtener entrevistas: ${e.toString()}');
    }
  }
  // Método para buscar candidato por email (Paso 1)
  Future<Map<String, dynamic>?> findCandidateByEmail(String email) async {
    try {
      final response = await supabase
          .from('candidates')
          .select('id_candidate, name, last_name, phone_num, email, access_token')
          .eq('email', email)
          .maybeSingle();

      return response;
    } catch (e) {
      throw Exception('Error al buscar candidato: ${e.toString()}');
    }
  }

// Método para validar phone + token del candidato (Paso 2)
  Future<bool> validateCandidateCredentials({
    required String email,
    required String phoneNum,
    required String accessToken,
  }) async {
    try {
      final response = await supabase
          .from('candidates')
          .select('id_candidate')
          .eq('email', email)
          .eq('phone_num', phoneNum)
          .eq('access_token', accessToken)
          .maybeSingle();

      return response != null;
    } catch (e) {
      throw Exception('Error al validar credenciales: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getInterviewsByEmail(String email) async {
    try {
      // Paso 1: Obtener candidato por email
      final candidate = await supabase
          .from('candidates')
          .select('id_candidate, name, last_name')
          .eq('email', email)
          .single();

      // Paso 2: Obtener entrevistas SIN JOIN complejo
      final interviews = await supabase
          .from('interviews')
          .select('*')
          .eq('id_candidate', candidate['id_candidate'])
          .order('timestamp_created', ascending: false);

      // Paso 3: Para cada entrevista, obtener info del trabajo
      List<Map<String, dynamic>> result = [];
      for (var interview in interviews) {
        final job = await supabase
            .from('jobs')
            .select('job_role, description')
            .eq('id_job', interview['id_job'])
            .single();

        result.add({
          ...Map<String, dynamic>.from(interview),
          'jobs': job,
          'candidate_info': {
            'name': candidate['name'],
            'last_name': candidate['last_name'],
            'full_name': '${candidate['name']} ${candidate['last_name']}',
          }
        });
      }

      return result;

    } catch (e) {
      throw Exception('Error al obtener entrevistas: ${e.toString()}');
    }
  }


  // Método para autenticar candidato con phone + token
  @override
  Future<Map<String, dynamic>?> authenticateCandidate({
    required String phoneNum,
    required String accessToken,
  }) async {
    try {
      final response = await supabase
          .from('users')
          .select('''
            id_user,
            name_user,
            email_user,
            phone_user,
            access_token,
            rol_user!inner(role_name)
          ''')
          .eq('phone_user', phoneNum)
          .eq('access_token', accessToken)
          .eq('rol_user.role_name', 'candidate')
          .maybeSingle();

      return response;
    } catch (e) {
      throw Exception('Error en autenticación: ${e.toString()}');
    }
  }

  @override
  Future<InterviewModel> createInterview({
    required int idCandidate,
    required int idJob,
    required int idUser,
  }) async {
    try {
      final response = await supabase
          .from('interviews')
          .insert({
        'id_candidate': idCandidate,
        'id_job': idJob,
        'id_user': idUser,
        'is_complete': false,
        'timestamp_created': DateTime.now().toIso8601String(),
      })
          .select()
          .single();

      return InterviewModel.fromSupabase(response);
    } catch (e) {
      throw Exception('Error al crear entrevista: ${e.toString()}');
    }
  }

  @override
  Future<List<CandidateModel>> getAllCandidates() async {
    try {
      final response = await supabase
          .from('candidates')
          .select('*')
          .order('timestamp_created', ascending: false);

      return (response as List)
          .map((json) => CandidateModel.fromSupabase(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener candidatos: ${e.toString()}');
    }
  }

  @override
  Future<List<InterviewModel>> getAllInterviews() async {
    try {
      final response = await supabase
          .from('interviews')
          .select('*')
          .order('timestamp_created', ascending: false);

      return (response as List)
          .map((json) => InterviewModel.fromSupabase(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener entrevistas: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteCandidate(int candidateId) async {
    try {
      await supabase.from('candidates').delete().eq('id_candidate', candidateId);
    } catch (e) {
      throw Exception('Error al eliminar candidato: ${e.toString()}');
    }
  }
}