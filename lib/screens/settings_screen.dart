import 'package:flutter/material.dart';
import 'package:pass_grade_windows/providers/course_provider.dart';
import 'package:provider/provider.dart';
import 'package:pass_grade_windows/core/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<CourseProvider>(context);
    final isDark = theme.brightness == Brightness.dark;

    // Helper for Switch Colors
    Color activeColor = isDark ? AppTheme.goldSecondary : AppTheme.navyPrimary;
    Color? trackActive = isDark ? AppTheme.navyPrimary.withOpacity(0.5) : AppTheme.goldSecondary.withOpacity(0.3);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Pengaturan", style: theme.textTheme.headlineMedium),
        iconTheme: theme.iconTheme,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Appearance Section
          _buildSectionHeader(context, "Tampilan"),
          _buildSettingCard(
            context,
            icon: Icons.dark_mode_outlined,
            title: "Mode Gelap",
            subtitle: "Aktifkan tema gelap",
            trailing: Switch(
              value: isDark, 
              activeColor: AppTheme.goldSecondary, // Always Gold for Dark Mode toggle? Or follow theme? Let's use Gold.
              trackColor: MaterialStateProperty.resolveWith((states) {
                 if (states.contains(MaterialState.selected)) {
                   return AppTheme.navyPrimary.withOpacity(0.5);
                 }
                 return null;
              }),
              onChanged: (val) {
                provider.toggleTheme(val);
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Notifications Section
          _buildSectionHeader(context, "Notifikasi"),
          _buildSettingCard(
            context,
            icon: Icons.notifications_outlined,
            title: "Notifikasi Nilai",
            subtitle: "Pengingat untuk nilai yang kritis",
            trailing: Switch(
              value: provider.notificationsEnabled,
              activeColor: activeColor,
              trackColor: MaterialStateProperty.resolveWith((states) {
                 if (states.contains(MaterialState.selected)) {
                   return trackActive;
                 }
                 return null;
              }),
              onChanged: (val) {
                provider.toggleNotifications(val);
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Data Section
          _buildSectionHeader(context, "Data"),
          _buildSettingCard(
            context,
            icon: Icons.delete_outline,
            title: "Hapus Semua Data",
            subtitle: "Menghapus semua mata kuliah",
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: theme.colorScheme.error),
            onTap: () => _confirmClearData(context, provider),
            titleColor: theme.colorScheme.error,
          ),
          
          const SizedBox(height: 24),
          
          // About Section
          _buildSectionHeader(context, "Tentang"),
          _buildSettingCard(
            context,
            icon: Icons.info_outline,
            title: "Versi Aplikasi",
            subtitle: "Calmat v1.0.0",
            trailing: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.brightness == Brightness.dark ? Colors.white : theme.colorScheme.secondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
    Color? titleColor,
  }) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.brightness == Brightness.dark 
              ? Colors.white.withOpacity(0.1) 
              : Colors.black.withOpacity(0.1)
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.navyPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.navyPrimary.withOpacity(0.1)),
          ),
          child: ShaderMask(
            shaderCallback: (bounds) => AppTheme.navyGoldGradient.createShader(bounds),        
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: titleColor ?? theme.textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
        ),
        trailing: trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  void _confirmClearData(BuildContext context, CourseProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: const Text(
          "Tindakan ini akan menghapus semua mata kuliah yang telah kamu tambahkan. Apakah kamu yakin?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              provider.clearAllCourses();
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Semua data berhasil dihapus")),
              );
            },
            child: const Text(
              "Hapus Semua",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
