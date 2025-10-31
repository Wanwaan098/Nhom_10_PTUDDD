import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ngoctran/core/routing/app_routes.dart';

class AppDrawer extends StatelessWidget {
  final User? user;

  const AppDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFEEDAF3), // tím pastel nhạt
                  Color(0xFFD7B7E6), // tím pastel hơi đậm
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text(
              user?.displayName ?? 'Người dùng',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: Text(
              user?.email ?? 'Chưa đăng nhập',
              style: const TextStyle(color: Colors.white70),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFFB97ACD)),
            ),
          ),

          _buildDrawerItem(
            icon: Icons.meeting_room,
            text: 'Phòng trống',
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.home);
            },
          ),
          _buildDrawerItem(
            icon: Icons.shopping_cart,
            text: 'Đặt phòng của tôi',
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.myBookings);
            },
          ),
          _buildDrawerItem(
            icon: Icons.manage_accounts,
            text: 'Quản lý phòng',
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.roomManagement);
            },
          ),
          _buildDrawerItem(
            icon: Icons.person,
            text: 'Hồ sơ cá nhân',
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.profile);
            },
          ),

          const Divider(thickness: 1, color: Color(0xFFEADCF3)),

          _buildDrawerItem(
            icon: Icons.logout,
            text: 'Đăng xuất',
            color: Colors.redAccent,
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color color = const Color(0xFFB97ACD), // tím pastel nhẹ
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF5A2D77),
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFF5ECFA), 
    );
  }
}
