import 'package:flutter/material.dart';
import 'package:pass_grade_windows/core/theme.dart';
import 'package:pass_grade_windows/models/course_model.dart';
import 'package:pass_grade_windows/providers/course_provider.dart';
import 'package:pass_grade_windows/screens/course_detail_screen.dart';
import 'package:pass_grade_windows/screens/settings_screen.dart';
import 'package:pass_grade_windows/widgets/add_course_dialog.dart';
import 'package:pass_grade_windows/widgets/course_card.dart';
import 'package:provider/provider.dart';
import 'package:bitsdojo_window/bitsdojo_window.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    final courses = courseProvider.courses;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          // Custom Title Bar
          WindowTitleBarBox(
            child: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.navyGoldGradient,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MoveWindow(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, Colors.white70],
                              ).createShader(bounds),
                              child: const Icon(Icons.calculate, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'CalMat',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '- Calculator Matkul',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Window Controls
                  Row(
                    children: [
                      MinimizeWindowButton(colors: _buttonColors),
                      MaximizeWindowButton(colors: _buttonColors),
                      CloseWindowButton(colors: _closeButtonColors),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Main Content
          Expanded(
            child: Row(
              children: [
                // Sidebar Navigation
                Container(
                  width: 280,
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    border: Border(
                      right: BorderSide(
                        color: theme.dividerColor.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      // Profile Section
                      _buildProfileSection(theme, courseProvider),
                      const SizedBox(height: 30),
                      Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
                      const SizedBox(height: 20),
                      // Navigation Items
                      _buildNavItem(
                        context,
                        icon: Icons.dashboard,
                        label: 'Dashboard',
                        isSelected: true,
                        onTap: () {},
                      ),
                      _buildNavItem(
                        context,
                        icon: Icons.settings,
                        label: 'Pengaturan',
                        isSelected: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()),
                          );
                        },
                      ),
                      const Spacer(),
                      // Add Course Button
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () => _showAddCourseDialog(context),
                            icon: const Icon(Icons.add_rounded, size: 24),
                            label: const Text('Tambah Mata Kuliah'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.navyPrimary,
                              foregroundColor: AppTheme.goldSecondary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main Content Area
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.all(40),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Text(
                                'Dashboard',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 32,
                                ),
                              ),
                              const SizedBox(height: 40),
                              
                              // Analytics Cards
                              _buildAnalyticsSection(theme, courses, courseProvider),
                              
                              const SizedBox(height: 40),
                              
                              // Course List Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Mata Kuliahmu',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 25),
                              
                              // Course Grid
                              if (courses.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 100),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.dashboard_customize_outlined,
                                          size: 80,
                                          color: theme.dividerColor,
                                        ),
                                        const SizedBox(height: 24),
                                        Text(
                                          'Belum ada mata kuliah',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            color: theme.textTheme.bodySmall?.color,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Klik tombol "Tambah Mata Kuliah" untuk memulai',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: theme.textTheme.bodySmall?.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 20,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: 2.5,
                                  ),
                                  itemCount: courses.length,
                                  itemBuilder: (context, index) {
                                    final course = courses[index];
                                    return CourseCard(
                                      course: course,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => CourseDetailScreen(course: course),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(ThemeData theme, CourseProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.navyGoldGradient,
            ),
            child: const Center(
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Mahasiswa',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'IPK: ${provider.gpa.toStringAsFixed(2)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.navyPrimary.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => isSelected
                      ? AppTheme.navyGoldGradient.createShader(bounds)
                      : LinearGradient(
                          colors: [
                            theme.textTheme.bodyMedium!.color!,
                            theme.textTheme.bodyMedium!.color!,
                          ],
                        ).createShader(bounds),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected
                        ? theme.textTheme.bodyLarge?.color
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsSection(ThemeData theme, List<Course> courses, CourseProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            theme,
            icon: Icons.school,
            label: 'Total Mata Kuliah',
            value: '${courses.length}',
            gradient: AppTheme.navyGoldGradient,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            theme,
            icon: Icons.star,
            label: 'Nilai A',
            value: '${provider.countGradeA}',
            gradient: const LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            theme,
            icon: Icons.trending_up,
            label: 'IPK',
            value: provider.gpa.toStringAsFixed(2),
            gradient: const LinearGradient(
              colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCourseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddCourseDialog(),
    );
  }

  WindowButtonColors get _buttonColors => WindowButtonColors(
        iconNormal: Colors.white,
        mouseOver: AppTheme.goldSecondary.withOpacity(0.2),
        mouseDown: AppTheme.goldSecondary.withOpacity(0.3),
        iconMouseOver: Colors.white,
        iconMouseDown: Colors.white,
      );

  WindowButtonColors get _closeButtonColors => WindowButtonColors(
        iconNormal: Colors.white,
        mouseOver: Colors.red.withOpacity(0.8),
        mouseDown: Colors.red,
        iconMouseOver: Colors.white,
        iconMouseDown: Colors.white,
      );
}
