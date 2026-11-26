// ignore_for_file: deprecated_member_use

import 'package:dsd/home.dart';
import 'package:dsd/login.dart';
import 'package:dsd/main_popup.dart';
import 'package:dsd/notification/notification.dart';
import 'package:dsd/calendar/calendar_page.dart';
import 'package:dsd/profile/user_information.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Menu extends StatefulWidget {
  const Menu({super.key, this.pageIndex, this.showStartupPopup = false});
  final int? pageIndex;
  final bool showStartupPopup;

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> with SingleTickerProviderStateMixin {
  final storage = FlutterSecureStorage();
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();

  final _calendarKey = GlobalKey<CalendarPageState>();

  List<Widget> pages = <Widget>[];
  int _currentPage = 0;
  int _previousPage = 0;
  DateTime? currentBackPressTime;

  @override
  void initState() {
    super.initState();
    pages = <Widget>[
      HomePage(key: _homeKey, onTabChange: _onItemTapped),
      CalendarPage(key: _calendarKey, onTabChange: _onItemTapped),
      NotificationList(key: ValueKey(2), onTabChange: _onItemTapped),
      UserInformationPage(key: ValueKey(3), onTabChange: _onItemTapped),
    ];
    if (widget.showStartupPopup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showStartupPopups(context);
      });
    }
  }

  void _onItemTapped(int index) async {
    if (index == 1) _calendarKey.currentState?.showCurrentMonth();
    if (index == _currentPage) return;

    if (index == 2 || index == 3) {
      final code = await storage.read(key: 'profileCode');

      if (code == null || code.isEmpty) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );

        if (result == true) {
          setState(() {
            _previousPage = _currentPage;
            _currentPage = index;
          });
          _homeKey.currentState?.refreshPage();
        }
        return;
      }
    }

    if (index == 0) {
      _homeKey.currentState?.refreshPage();
    }

    setState(() {
      _previousPage = _currentPage;
      _currentPage = index;
    });
  }

  @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     extendBody: true,
  //     resizeToAvoidBottomInset: true,
  //     backgroundColor: const Color(0xFF1E1E1E),
  //     body: GestureDetector(
  //       onTap: () => FocusScope.of(context).unfocus(),
  //       child: WillPopScope(
  //         onWillPop: confirmExit,
  //         child: AnimatedSwitcher(
  //           duration: const Duration(milliseconds: 300),
  //           transitionBuilder: (child, animation) {
  //             final isCurrentPage = child.key == ValueKey(_currentPage);
  //             return SlideTransition(
  //               position: Tween<Offset>(
  //                 begin:
  //                     isCurrentPage
  //                         ? const Offset(1.0, 0.0) // หน้าใหม่เข้าจากขวา
  //                         : Offset.zero,
  //                 end:
  //                     isCurrentPage
  //                         ? Offset.zero
  //                         : const Offset(-1.0, 0.0), // หน้าเก่าออกไปซ้าย
  //               ).animate(
  //                 CurvedAnimation(
  //                   parent: animation,
  //                   curve: Curves.easeOutCubic,
  //                 ),
  //               ),
  //               child: child,
  //             );
  //           },
  //           child: KeyedSubtree(
  //             key: ValueKey(_currentPage),
  //             child: pages[_currentPage],
  //           ),
  //         ),
  //         // child: AnimatedSwitcher(
  //         //   duration: const Duration(milliseconds: 200),
  //         //   transitionBuilder: (child, animation) {
  //         //     // Fade + slide up เบาๆ
  //         //     final offsetAnim = Tween<Offset>(
  //         //       begin: const Offset(0, 0.02), // slide up นิดเดียว
  //         //       end: Offset.zero,
  //         //     ).animate(
  //         //       CurvedAnimation(parent: animation, curve: Curves.bounceIn),
  //         //     );
  //         //     // easeOutCubic
  //         //     return FadeTransition(
  //         //       opacity: animation,
  //         //       child: SlideTransition(position: offsetAnim, child: child),
  //         //     );
  //         //   },
  //         //   // key สำคัญมาก — บอก AnimatedSwitcher ว่า widget เปลี่ยนแล้ว
  //         //   child: KeyedSubtree(
  //         //     key: ValueKey<int>(_currentPage),
  //         //     child: pages.isNotEmpty ? pages[_currentPage] : const SizedBox(),
  //         //   ),
  //         // ),
  //       ),
  //     ),
  //     bottomNavigationBar: _buildBottomNavBar(),
  //   );
  // }
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF1E1E1E),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: WillPopScope(
          onWillPop: confirmExit,
          child: IndexedStack(index: _currentPage, children: pages),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Future<bool> confirmExit() {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(
        msg: 'กดอีกครั้งเพื่อออก',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return Future.value(false);
    }
    return Future.value(true);
  }

  Widget _buildBottomNavBar() {
    final language = AppStrings.of(context); // ← ดึง strings ตาม locale
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Container(
        height: 64 + MediaQuery.of(context).padding.bottom,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withOpacity(0.10),
              blurRadius: 4,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTap(0, language.home, icon: 'assets/DSD/icon/icon_home.png'),
            _buildTap(
              1,
              language.calendar,
              icon: 'assets/DSD/icon/icon_calendar.png',
            ),
            _buildTap(
              2,
              language.notification,
              icon: 'assets/DSD/icon/icon_noti.png',
            ),
            _buildTap(
              3,
              language.profile,
              icon: 'assets/DSD/icon/icon_user.png',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTap(int? index, String title, {String? icon}) {
    return Flexible(
      flex: 1,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () => _onItemTapped(index!),
            child: Container(
              alignment: Alignment.center,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    icon!,
                    height: 26,
                    width: 26,
                    color:
                        _currentPage == index
                            ? AppColors.primarysecond
                            : const Color(0xff877573),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color:
                          _currentPage == index
                              ? AppColors.primary
                              : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
