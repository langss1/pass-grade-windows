import 'package:flutter/material.dart';
import 'package:pass_grade_windows/core/theme.dart';
import 'package:pass_grade_windows/providers/course_provider.dart';
import 'package:pass_grade_windows/screens/dashboard_screen.dart';
import 'package:pass_grade_windows/screens/loading_screen.dart';
import 'package:provider/provider.dart';
import 'package:bitsdojo_window/bitsdojo_window.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseProvider()),
      ],
      child: const MyApp(),
    ),
  );

  // Configure window for desktop
  doWhenWindowReady(() {
    final win = appWindow;
    const initialSize = Size(1200, 800);
    const minSize = Size(900, 600);
    
    win.minSize = minSize;
    win.size = initialSize;
    win.alignment = Alignment.center;
    win.title = "CalMat - Calculator Matkul";
    win.show();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CourseProvider>(
      builder: (context, courseProvider, _) {
        return MaterialApp(
          title: 'CalMat Desktop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: courseProvider.themeMode,
          home: const LoadingScreen(),
        );
      },
    );
  }
}
