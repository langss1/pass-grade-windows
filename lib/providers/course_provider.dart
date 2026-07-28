import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pass_grade_windows/models/course_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CourseProvider with ChangeNotifier {
  List<Course> _courses = [];
  ThemeMode _themeMode = ThemeMode.dark;
  bool _isLoading = true;

  List<Course> get courses => _courses;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  CourseProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    
    // Load theme
    final isDark = prefs.getBool('isDarkMode') ?? true;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    // Load courses
    final coursesJson = prefs.getString('courses');
    if (coursesJson != null) {
      final List<dynamic> decoded = jsonDecode(coursesJson);
      _courses = decoded.map((c) => Course.fromJson(c)).toList();
    } else {
      // Load mock data if no saved data
      _loadMockData();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _loadMockData() {
    _courses = [
      Course(
        name: "Pemrograman Go Lanjut",
        groups: [
          CourseGroup(
            name: "CLO 19",
            weight: 35,
            components: [
              CourseComponent(name: "Tugas 1", weight: 5.0, score: 90.0),
              CourseComponent(name: "Asesmen 1", weight: 25.0, score: 93.0),
              CourseComponent(name: "Tugas 2", weight: 5.0),
            ],
          ),
          CourseGroup(
            name: "CLO 2",
            weight: 35,
            components: [
              CourseComponent(name: "Tugas 1", weight: 5.0, score: 85.0),
              CourseComponent(name: "Asesmen 2", weight: 25.0, score: 88.0),
            ],
          ),
        ],
      ),
      Course(
        name: "Kalkulus Anjal",
        groups: [
          CourseGroup(
            name: "UTS",
            weight: 40,
            components: [
              CourseComponent(name: "Ujian Tengah Semester", weight: 40.0, score: 95.0),
            ],
          ),
          CourseGroup(
            name: "UAS",
            weight: 40,
            components: [
              CourseComponent(name: "Ujian Akhir Semester", weight: 40.0, score: 95.0),
            ],
          ),
        ],
      ),
    ];
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final coursesJson = jsonEncode(_courses.map((c) => c.toJson()).toList());
    await prefs.setString('courses', coursesJson);
    await prefs.setBool('isDarkMode', _themeMode == ThemeMode.dark);
  }

  void addCourse(Course course) {
    _courses.add(course);
    _saveData();
    notifyListeners();
  }

  void updateCourse(Course course) {
    final index = _courses.indexWhere((c) => c.name == course.name);
    if (index != -1) {
      _courses[index] = course;
      _saveData();
      notifyListeners();
    }
  }

  void deleteCourse(Course course) {
    _courses.remove(course);
    _saveData();
    notifyListeners();
  }

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _saveData();
    notifyListeners();
  }

  void clearAllCourses() {
    _courses.clear();
    _saveData();
    notifyListeners();
  }

  // Analytics
  double get gpa {
    if (_courses.isEmpty) return 0.0;
    double totalPoints = 0;
    int count = 0;

    for (var course in _courses) {
      if (course.grade != "N/A") {
        totalPoints += _gradeToPoint(course.grade);
        count++;
      }
    }

    return count > 0 ? totalPoints / count : 0.0;
  }

  double _gradeToPoint(String grade) {
    switch (grade) {
      case "A": return 4.0;
      case "AB": return 3.5;
      case "B": return 3.0;
      case "BC": return 2.5;
      case "C": return 2.0;
      case "D": return 1.0;
      default: return 0.0;
    }
  }

  int get countGradeA => _courses.where((c) => c.grade == "A").length;
  int get countGradeAB => _courses.where((c) => c.grade == "AB" || c.grade == "B" || c.grade == "BC").length;

  String get recommendation {
    if (_courses.isEmpty) return "Tambahkan mata kuliah untuk melihat rekomendasi.";
    
    double avg = gpa;
    int nearAB = _courses.where((c) {
      if (c.grade == "N/A") return false;
      double score = c.totalScore;
      return score >= 70 && score < 76;
    }).length;

    if (avg >= 3.5) {
      return "IPK Sangat memuaskan. Pertahankan prestasi ini!";
    } else if (nearAB > 0) {
      return "Kinerja Luar Biasa! IPK Sangat memuaskan. Pertahankan prestasi ini!";
    } else if (avg >= 3.0) {
      return "IPK Baik. Tingkatkan sedikit lagi untuk mencapai cum laude!";
    } else {
      return "Fokus pada mata kuliah dengan nilai rendah untuk meningkatkan IPK.";
    }
  }
}
