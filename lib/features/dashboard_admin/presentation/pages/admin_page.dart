import 'package:flutter/material.dart';
import '../../../jobs/presentation/pages/jobs_page.dart';
import '../../../interviews/presentation/pages/create_interview_page.dart';
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final availableHeight = screenHeight - MediaQuery.of(context).padding.top - kToolbarHeight;

    // Distribución proporcional de la altura - ajustado para evitar overflow
    final headerHeight = availableHeight * 0.06; // 6%
    final gridHeight = availableHeight * 0.70;   // 70%
    final statsHeight = availableHeight * 0.14;  // 14%
    final actionsHeight = availableHeight * 0.10; // 10%

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Dashboard - Admin/Reclutador',
          style: TextStyle(fontSize: screenWidth < 600 ? 16 : 18),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.01), // Reducido de 0.02 a 0.01
          child: Column(
            children: [
              // Header compacto - altura fija proporcional
              SizedBox(
                height: headerHeight,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.02,
                    vertical: headerHeight * 0.1,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: headerHeight * 0.4,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Panel de Control',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: headerHeight * 0.25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Gestiona trabajos, usuarios y entrevistas',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: headerHeight * 0.18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // GridView - altura fija proporcional
              SizedBox(
                height: gridHeight,
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: screenWidth < 600 ? 2 : 3,
                  mainAxisSpacing: gridHeight * 0.03,
                  crossAxisSpacing: screenWidth * 0.015,
                  childAspectRatio: screenWidth < 600 ? 2.5 : 2.8,
                  children: [
                    _buildActionCard(
                      context,
                      'Gestionar\nPreguntas',
                      Icons.work_outline,
                      Colors.blue,
                      gridHeight,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const JobsPage()),
                      ),
                    ),
                    _buildActionCard(
                      context,
                      'Crear\nEntrevista',
                      Icons.quiz,
                      Colors.green,
                      gridHeight,
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CreateInterviewPage()),
                      ),
                    ),
                    _buildActionCard(
                      context,
                      'Ver\nCandidatos',
                      Icons.people,
                      Colors.orange,
                      gridHeight,
                          () => _showComingSoon(context, 'Ver Candidatos'),
                    ),
                    _buildActionCard(
                      context,
                      'Entrevistas',
                      Icons.video_call,
                      Colors.purple,
                      gridHeight,
                          () => _showComingSoon(context, 'Gestión de Entrevistas'),
                    ),
                    _buildActionCard(
                      context,
                      'Reportes',
                      Icons.analytics,
                      Colors.indigo,
                      gridHeight,
                          () => _showComingSoon(context, 'Reportes'),
                    ),
                    _buildActionCard(
                      context,
                      'Usuarios',
                      Icons.manage_accounts,
                      Colors.red,
                      gridHeight,
                          () => _showComingSoon(context, 'Gestión de Usuarios'),
                    ),
                  ],
                ),
              ),

              // Estadísticas - altura fija proporcional
              // SizedBox(
              //   height: statsHeight,
              //   child: Row(
              //     children: [
              //       Expanded(
              //         child: _buildStatCard('Trabajos', '5', Icons.work, Colors.blue, statsHeight, screenWidth),
              //       ),
              //       SizedBox(width: screenWidth * 0.015),
              //       Expanded(
              //         child: _buildStatCard('Candidatos', '12', Icons.people, Colors.orange, statsHeight, screenWidth),
              //       ),
              //       SizedBox(width: screenWidth * 0.015),
              //       Expanded(
              //         child: _buildStatCard('Entrevistas', '8', Icons.quiz, Colors.green, statsHeight, screenWidth),
              //       ),
              //     ],
              //   ),
              // ),

              // Acciones rápidas - altura fija proporcional
              SizedBox(
                height: actionsHeight,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: actionsHeight,
                        child: ElevatedButton.icon(
                          onPressed: () => _showComingSoon(context, 'Nueva Entrevista'),
                          icon: Icon(Icons.add, size: actionsHeight * 0.3),
                          label: Text(
                            'Nueva Entrevista',
                            style: TextStyle(fontSize: actionsHeight * 0.25),
                          ),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.015),
                    Expanded(
                      child: SizedBox(
                        height: actionsHeight,
                        child: OutlinedButton.icon(
                          onPressed: () => _showComingSoon(context, 'Ver Reportes'),
                          icon: Icon(Icons.analytics, size: actionsHeight * 0.3),
                          label: Text(
                            'Ver Reportes',
                            style: TextStyle(fontSize: actionsHeight * 0.25),
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      double gridHeight,
      VoidCallback onTap,
      ) {
    final cardHeight = gridHeight / 6; // Mucho más pequeño

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(cardHeight * 0.1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: cardHeight * 0.4, color: color),
              SizedBox(height: cardHeight * 0.1),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: cardHeight * 0.2,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, double statsHeight, double screenWidth) {
    return Container(
      height: statsHeight,
      padding: EdgeInsets.all(statsHeight * 0.1),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: statsHeight * 0.3, color: color),
          SizedBox(height: statsHeight * 0.05),
          Text(
            value,
            style: TextStyle(
              fontSize: statsHeight * 0.25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: statsHeight * 0.15,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Próximamente disponible'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}