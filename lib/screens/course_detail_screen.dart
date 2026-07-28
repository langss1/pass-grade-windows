import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:pass_grade_windows/core/theme.dart';
import 'package:pass_grade_windows/models/course_model.dart';
import 'package:pass_grade_windows/providers/course_provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:pass_grade_windows/core/extensions.dart';

class CourseDetailScreen extends StatelessWidget {
  final String courseName; 

  const CourseDetailScreen({super.key, required this.courseName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Watch the specific course
    final course = context.select<CourseProvider, Course?>(
      (p) => p.courses.cast<Course?>().firstWhere(
        (c) => c!.name == courseName, 
        orElse: () => null
      ),
    );

    if (course == null) {
      return const Scaffold(body: Center(child: Text("Course not found")));
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Telegram-style Blur Header for Detail
          SliverAppBar(
            pinned: true,
            floating: false,
            backgroundColor: theme.scaffoldBackgroundColor.withOpacity(0.85),
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
            ),
            title: Text(
              course.name, 
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
            ),
            centerTitle: true,
            actions: [
              // Edit Course Button
              IconButton(
                onPressed: () => _showEditCourseDialog(context, course),
                icon: Icon(Icons.edit_rounded, color: theme.iconTheme.color),
                tooltip: "Edit Nama",
              ),
              // Delete Course Button
              IconButton(
                onPressed: () => _confirmDelete(context, course),
                icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
                tooltip: "Hapus Mata Kuliah",
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // 1. Grade Overview
                  _buildGradeOverview(context, course),
                  const SizedBox(height: 32),

                  // 2. Groups & Components
                  if (course.groups.isEmpty)
                    _buildEmptyState(context, course)
                  else
                    // Entrance Animation for list
                    ...course.groups.asMap().entries.map((entry) {
                      int idx = entry.key;
                      CourseGroup group = entry.value;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 400 + (idx * 100)),
                        curve: Curves.easeOut,
                        builder: (context, val, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - val)),
                            child: Opacity(
                              opacity: val,
                              child: child,
                            ),
                          );
                        },
                        child: _buildGroupCard(context, course, group),
                      );
                    }),

                  const SizedBox(height: 24),
                  
                  // Add Group Button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: AppTheme.navyGoldGradient.scale(0.1),
                    ),
                    child: OutlinedButton.icon(
                      onPressed: () => _addGroup(context, course),
                      icon: ShaderMask(
                        shaderCallback: (bounds) => AppTheme.navyGoldGradient.createShader(bounds),
                        child: const Icon(Icons.add_rounded),
                      ),
                      label: Text(
                        "Tambah Grup Evaluasi (CLO, UTS, dll)", 
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold
                        )
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.secondary,
                        side: BorderSide(color: AppTheme.navyPrimary.withOpacity(0.3)),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                   const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeOverview(BuildContext context, Course course) {
    final theme = Theme.of(context);
    final grade = course.grade;
    final score = course.totalScore;
    
    // Defined Weight Calculation for display
    double definedWeight = 0;
    for(var g in course.groups) {
      if(g.isEnabled) {
         definedWeight += g.totalDefinedWeight;
      }
    }
    
    // Determine Color for Progress/Accents (NOT Text)
    Color gradeColor;
    if (grade == 'N/A') {
      gradeColor = Colors.grey;
    } else if (grade == 'A' || grade == 'AB') {
      gradeColor = AppTheme.success;
    } else if (grade == 'B' || grade == 'BC') {
      gradeColor = AppTheme.navyPrimary; // Use theme navy/blue
    } else if (grade == 'C') {
      gradeColor = AppTheme.warning;
    } else {
      gradeColor = AppTheme.error;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircularPercentIndicator(
            radius: 50.0,
            lineWidth: 10.0,
            percent: (score / 100).clamp(0.0, 1.0),
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  grade,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: theme.textTheme.titleLarge?.color, // B/W Text
                    fontSize: grade == 'N/A' ? 24 : 32,
                    fontWeight: FontWeight.bold,
                  ), 
                ),
              ],
            ),
            progressColor: gradeColor,
            backgroundColor: theme.dividerColor.withOpacity(0.1),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Nilai", style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  "${score.toStringAsFixed(2)} / 100",
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                 Text(
                  "Bobot Terdefinisi: ${definedWeight.toStringAsFixed(0)}%",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7)
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ... (Other methods logic remains mostly same, passing Course reference)

  Widget _buildGroupCard(BuildContext context, Course course, CourseGroup group) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
           BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row with Toggle
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        group.name,
                         style: theme.textTheme.titleLarge?.copyWith(
                           fontSize: 18, 
                           color: group.isEnabled ? theme.textTheme.titleLarge?.color : theme.disabledColor
                         ),
                      ),
                      const SizedBox(width: 8),
                      // Edit Group Name Interaction
                      if (group.isEnabled)
                        InkWell(
                          onTap: () => _editGroupName(context, course, group),
                          child: Icon(Icons.edit, size: 14, color: theme.disabledColor),
                        )
                    ],
                  ),
                ),
                Switch(
                  value: group.isEnabled, 
                  // Gold for Dark Mode, Navy for Light Mode
                  activeColor: theme.brightness == Brightness.dark 
                      ? AppTheme.goldSecondary 
                      : AppTheme.navyPrimary, 
                  trackColor: MaterialStateProperty.resolveWith((states) {
                     if (states.contains(MaterialState.selected)) {
                       return theme.brightness == Brightness.dark 
                           ? AppTheme.navyPrimary.withOpacity(0.5) 
                           : AppTheme.goldSecondary.withOpacity(0.3);
                     }
                     return null;
                  }),
                  onChanged: (val) {
                    group.isEnabled = val;
                    Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
                  },
                ),
              ],
            ),
          ),
          
          if (group.isEnabled) ...[
            // Separator Line (Adaptive)
            Divider(
              height: 1, 
              color: theme.brightness == Brightness.dark 
                  ? Colors.white.withOpacity(0.1) 
                  : Colors.black.withOpacity(0.1)
            ),

            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(), // Remove default borders!
              title: Text(
                "Detail & Komponen",
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "Bobot Gru: ${group.weight.toStringAsFixed(0)}% • Kontribusi: ${group.currentPercentage.toStringAsFixed(2)}%",
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
              ),
              childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...group.components.asMap().entries.map((entry) {
                     final idx = entry.key;
                     final comp = entry.value;
                     return Column(
                       children: [
                         _buildComponentRow(context, course, group, comp),
                         if (idx < group.components.length - 1) // Separator between components
                           Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
                       ],
                     );
                }),
                
                // Removed the Divider here (Requested)
                const SizedBox(height: 12),
                
                Center(
                  child: TextButton.icon(
                    onPressed: () => _addComponent(context, course, group),
                    icon: ShaderMask(
                        shaderCallback: (bounds) => AppTheme.navyGoldGradient.createShader(bounds),        
                        child: const Icon(Icons.add_circle, size: 20) // Plus Icon
                    ),
                    label: Text("Tambah Komponen", style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                  ),
                )
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildComponentRow(BuildContext context, Course course, CourseGroup group, CourseComponent comp) {
    final theme = Theme.of(context);
    final controller = TextEditingController(text: comp.score?.toString() ?? '');
    
    return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
          // Name + Edit + Info
          Expanded(
            flex: 3,
            child: InkWell(
              onTap: () => _editComponentName(context, course, group, comp), // Tap to edit name
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(child: Text(comp.name, style: theme.textTheme.bodyLarge, overflow: TextOverflow.ellipsis)),
                              const SizedBox(width: 4),
                              Icon(Icons.edit_outlined, size: 12, color: theme.disabledColor),
                            ],
                          ),
                          Text("Bobot: ${comp.weight}%", style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, color: theme.textTheme.bodySmall?.color)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 8),

          // Score Input
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: "-", 
                hintStyle: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                filled: true,
                fillColor: theme.scaffoldBackgroundColor, 
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                 suffixText: "/100",
                 suffixStyle: TextStyle(fontSize: 10, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5)),
              ),
               onSubmitted: (value) => _updateScore(context, course, group, comp, value),
               onEditingComplete: () {
                 _updateScore(context, course, group, comp, controller.text);
                 FocusScope.of(context).unfocus();
               },
            ),
          ),
          
          // Delete Component Button
          IconButton(
             padding: EdgeInsets.zero,
             constraints: const BoxConstraints(),
             icon: Icon(Icons.close_rounded, size: 18, color: theme.colorScheme.error.withOpacity(0.7)),
             onPressed: () => _deleteComponent(context, course, group, comp),
             tooltip: "Hapus Komponen",
          ),
        ],
      ),
  );
 }

  // ... (Other methods)

  void _editGroupName(BuildContext context, Course course, CourseGroup group) {
      final theme = Theme.of(context);
      final ctrl = TextEditingController(text: group.name);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: theme.cardTheme.color,
          title: const Text("Ganti Nama Grup"),
          content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: "Nama Grup")),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
            TextButton(
               onPressed: () {
                 if (ctrl.text.isNotEmpty) {
                    group.name = ctrl.text;
                    Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
                    Navigator.pop(ctx);
                 }
               },
               child: const Text("Simpan")
            ),
          ],
        )
      );
  }

  void _editComponentName(BuildContext context, Course course, CourseGroup group, CourseComponent comp) {
      final theme = Theme.of(context);
      final nameCtrl = TextEditingController(text: comp.name);
      final weightCtrl = TextEditingController(text: comp.weight.toString());
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: theme.cardTheme.color,
          title: const Text("Edit Komponen"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nama (e.g. Quiz)")),
               const SizedBox(height: 8),
               TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: "Bobot (%)"), keyboardType: TextInputType.number),
               const SizedBox(height: 16),
               Text("Tips: Total bobot dalam grup harus logis.", style: theme.textTheme.bodySmall),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
            TextButton(
               onPressed: () {
                 if (nameCtrl.text.isNotEmpty) {
                    comp.name = nameCtrl.text;
                    comp.weight = double.tryParse(weightCtrl.text) ?? comp.weight;
                    Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
                    Navigator.pop(ctx);
                 }
               },
               child: const Text("Simpan")
            ),
          ],
        )
      );
  }

  void _deleteComponent(BuildContext context, Course course, CourseGroup group, CourseComponent comp) {
     final theme = Theme.of(context);
     showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
           backgroundColor: theme.cardTheme.color,
           title: const Text("Hapus Komponen"),
           content: Text("Yakin hapus ${comp.name}?"),
           actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
              TextButton(
                 onPressed: () {
                    group.components.remove(comp);
                    Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
                    Navigator.pop(ctx);
                 },
                 child: const Text("Hapus", style: TextStyle(color: Colors.red)),
              )
           ],
        )
     );
  }
  
  void _updateScore(BuildContext context, Course course, CourseGroup group, CourseComponent comp, String value) {
     final double? newScore = double.tryParse(value);
     if (newScore != null && newScore >= 0 && newScore <= 100) {
       comp.score = newScore;
     } else {
        comp.score = null;
     }
     Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
  }
  
  void _addGroup(BuildContext context, Course course) {
    final theme = Theme.of(context);
    showDialog(context: context, builder: (ctx) {
      final nameCtrl = TextEditingController();
      final weightCtrl = TextEditingController();
      return AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: Text("Tambah Grup", style: theme.textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nama (contoh: CLO 1)"), style: theme.textTheme.bodyLarge),
            TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: "Bobot (%)"), keyboardType: TextInputType.number, style: theme.textTheme.bodyLarge),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              final w = double.tryParse(weightCtrl.text) ?? 0;
              final newGroup = CourseGroup(name: nameCtrl.text, weight: w, components: []);
              course.groups.add(newGroup);
              Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
              Navigator.pop(ctx);
            },
            child: const Text("Tambah"),
          ),
        ],
      );
    });
  }

  void _addComponent(BuildContext context, Course course, CourseGroup group) {
    
    final theme = Theme.of(context);
     showDialog(context: context, builder: (ctx) {
      final nameCtrl = TextEditingController();
      final weightCtrl = TextEditingController();
      return AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: Text("Tambah Komponen", style: theme.textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nama (contoh: Quiz 1)"), style: theme.textTheme.bodyLarge),
            TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: "Bobot (%)"), keyboardType: TextInputType.number, style: theme.textTheme.bodyLarge),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              final w = double.tryParse(weightCtrl.text) ?? 0;
              final newComp = CourseComponent(name: nameCtrl.text, weight: w);
              group.components.add(newComp);
              Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
              Navigator.pop(ctx);
            },
            child: const Text("Tambah"),
          ),
        ],
      );
    });
  }

  void _confirmDelete(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        title: const Text("Hapus Mata Kuliah"),
        content: Text("Apakah kamu yakin ingin menghapus ${course.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              Provider.of<CourseProvider>(context, listen: false).deleteCourse(course.name);
              Navigator.pop(ctx); 
              Navigator.pop(context); 
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  void _showEditCourseDialog(BuildContext context, Course course) {
    final theme = Theme.of(context);
    final nameCtrl = TextEditingController(text: course.name);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: Text("Edit Mata Kuliah", style: theme.textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nama Mata Kuliah"), style: theme.textTheme.bodyLarge),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                course.name = nameCtrl.text;
                Provider.of<CourseProvider>(context, listen: false).updateCourse(course);
                Navigator.pop(ctx);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
  
   Widget _buildEmptyState(BuildContext context, Course course) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.dashboard_customize_rounded, size: 60, color: theme.dividerColor.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text("Belum ada komponen nilai.", style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text("Tambahkan CLO, UTS, atau komponen lain.", style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
