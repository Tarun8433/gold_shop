import 'package:flutter/material.dart';
import '../../utils/drawer_main/flutter_zoom_drawer.dart';
import '../../theme/app_colors.dart';
import '../home/home_screen.dart';
import '../menu/menu_screen.dart';

class MainWrapperScreen extends StatefulWidget {
  const MainWrapperScreen({super.key});

  @override
  State<MainWrapperScreen> createState() => _MainWrapperScreenState();
}

class _MainWrapperScreenState extends State<MainWrapperScreen> {
  final ZoomDrawerController _drawerController = ZoomDrawerController();

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      controller: _drawerController,
      style: DrawerStyle.defaultStyle,
      menuScreen: MenuScreen(drawerController: _drawerController),
      mainScreen: HomeScreen(drawerController: _drawerController),
      borderRadius: 24.0,
      showShadow: true,
      angle: 8,
      menuBackgroundColor: AppColors.background(context),
      drawerShadowsBackgroundColor: AppColors.gold(context),
      slideWidth: MediaQuery.of(context).size.width * .8,
      menuScreenWidth: double.infinity,
      mainScreenScale: .1,
      slideHeight:   100,
    );
  }
}
