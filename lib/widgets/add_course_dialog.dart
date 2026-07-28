import 'package:flutter/material.dart';
import 'package:pass_grade_windows/core/theme.dart';
import 'package:pass_grade_windows/models/course_model.dart';
import 'package:pass_grade_windows/providers/course_provider.dart';
import 'package:provider/provider.dart';

class AddCourseDialog extends StatefulWidget {
  const AddCourseDialog({super.key});

  @override
  State<AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _nameController = TextEditingController();
  bool _useStandardScheme = true;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.navyGoldGradient.createShader(bounds),
                  child: const Icon(Icons.add_circle, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Text(
                  'Tambah Mata Kuliah Baru',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Course Name Input
            TextField(
              controller: _nameController,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: "Nama Mata Kuliah",
                labelStyle: theme.textTheme.bodyMedium,
                floatingLabelBehavior: FloatingLabelBehavior.auto,
                isDense: false,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.colorScheme.secondary),
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Standard Scheme Checkbox
            Row(
              children: [
                Checkbox(
                  value: _useStandardScheme,
                  activeColor: AppTheme.goldSecondary,
                  onChanged: (val) {
                    setState(() {
                      _useStandardScheme = val ?? true;
                    });
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gunakan Skema Standar (CLO 1-3)',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Termasuk: Quiz (5%), Tugas (5%), Asesmen (25%) untuk CLO 1 & 2. CLO 3 memiliki Praktikum (20%) & Tubes (10%).',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _createCourse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.navyPrimary,
                    foregroundColor: AppTheme.goldSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Buat Mata Kuliah'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _createCourse() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama mata kuliah tidak boleh kosong')),
      );
      return;
    }

    final course = Course(
      name: _nameController.text.trim(),
      groups: _useStandardScheme ? _getStandardGroups() : [],
    );

    Provider.of<CourseProvider>(context, listen: false).addCourse(course);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${course.name} berhasil ditambahkan')),
    );
  }

  List<CourseGroup> _getStandardGroups() {
    return [
      CourseGroup(
        name: "CLO 1",
        weight: 35,
        components: [
          CourseComponent(name: "Quiz", weight: 5.0),
          CourseComponent(name: "Tugas", weight: 5.0),
          CourseComponent(name: "Asesmen", weight: 25.0),
        ],
      ),
      CourseGroup(
        name: "CLO 2",
        weight: 35,
        components: [
          CourseComponent(name: "Quiz", weight: 5.0),
          CourseComponent(name: "Tugas", weight: 5.0),
          CourseComponent(name: "Asesmen", weight: 25.0),
        ],
      ),
      CourseGroup(
        name: "CLO 3",
        weight: 30,
        components: [
          CourseComponent(name: "Praktikum", weight: 20.0),
          CourseComponent(name: "Tubes", weight: 10.0),
        ],
      ),
    ];
  }
}
