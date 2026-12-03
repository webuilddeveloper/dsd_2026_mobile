import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/blank_page/dialog_fail.dart';
import 'package:dsd/interests.dart';
import 'package:dsd/license/license_page.dart';
import 'package:dsd/notification/notification_settings.dart';
import 'package:dsd/profile/about_us.dart';
import 'package:dsd/profile/change_password.dart';
import 'package:dsd/profile/edit_user_information.dart';
import 'package:dsd/profile/language_page.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/line_login.dart';

import 'package:dsd/style_theme.dart';
import 'package:dsd/training/traning_history.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UserInformationPage extends StatefulWidget {
  final Function(int)? onTabChange;

  const UserInformationPage({super.key, required this.onTabChange});

  @override
  State<UserInformationPage> createState() => _UserInformationPageState();
}

class _UserInformationPageState extends State<UserInformationPage> {
  void goBack() {
    widget.onTabChange?.call(0);
  }

  final storage = FlutterSecureStorage();
  String _imageUrl = '';
  bool? isCert;
  bool _isLoggingOut = false;

  final txtFirstName = TextEditingController();
  final txtLastName = TextEditingController();

  @override
  void initState() {
    super.initState();
    _registerRead();
  }

  @override
  void dispose() {
    txtFirstName.dispose();
    txtLastName.dispose();

    super.dispose();
  }

  Future<void> _registerRead() async {
    // var value = await storage.read(key: 'dataUserLoginDDPM') ?? ''; // local
    final _code = await storage.read(key: 'profileCode');
    if (!mounted || _code == null || _code.isEmpty) return;
    final value = await postapi('${register}read', {"code": _code}); // api

    if (mounted && !_isLoggingOut && value.isNotEmpty) {
      try {
        var user = value['objectData'][0];

        setState(() {
          _imageUrl = user['imageUrl'] ?? '';
          txtFirstName.text = user['firstName'] ?? '';
          txtLastName.text = user['lastName'] ?? '';
          isCert = user['isCert'] ?? '';
        });
      } catch (_) {}
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    try {
      final profileCategory = await storage.read(key: 'profileCategory');
      await storage.deleteAll();

      if (profileCategory == 'line') {
        try {
          await logoutLine().timeout(const Duration(seconds: 5));
        } catch (_) {
          // Local sign-out is complete even if the LINE SDK is unavailable.
        }
      }

      if (!mounted) return;
      _imageUrl = '';
      isCert = null;
      txtFirstName.clear();
      txtLastName.clear();
      widget.onTabChange?.call(0);
    } catch (_) {
      if (!mounted) return;
      final thai = Localizations.localeOf(context).languageCode == 'th';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            thai
                ? 'ออกจากระบบไม่สำเร็จ กรุณาลองใหม่'
                : 'Unable to log out. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  Future<void> deleteAccount(BuildContext context) async {
    final storage = FlutterSecureStorage();
    final code = await storage.read(key: 'profileCode');
    final response = await postapi('${register}delete', {"code": code});

    if (response != null && response['status'] == 'S') {
      print("✅ Delete success");
      await storage.deleteAll();
      widget.onTabChange?.call(0);
    } else {
      print("❌ Delete failed: ${response?['message']}");
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context); // ← ดึง strings ตาม locale

    return Scaffold(
      backgroundColor: AppColors.backgroundMain,
      appBar: appBar(
        title: language.titlerofile,
        backBtn: true,
        rightBtn: false,
        backAction: () => goBack(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).size.height * 0.12,
            bottom: MediaQuery.of(context).size.height * 0.15,
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none, // ให้วงกลมล้นออกมาได้
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 90,
                        bottom: 30,
                        left: 16,
                        right: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: AlignmentGeometry.center,
                            child: Text(
                              '${txtFirstName.text} ${txtLastName.text}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            // 'บัญชีของฉัน',
                            language.titleaccount,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 16),
                          _rowtxt(
                            title: language.useraccount,
                            ontap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => EditUserInformationPage(),
                                ),
                              ).then((_) {
                                _registerRead(); // เรียกใหม่ตอนกลับมา
                              });
                            },
                          ),
                          if (isCert == true) ...[
                            const Divider(
                              height: 1,
                              color: AppColors.backgroundMain,
                            ),
                            _rowtxt(
                              title: language.workhistory,
                              ontap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PageLicense(),
                                  ),
                                );
                              },
                            ),
                          ],
                          const Divider(
                            height: 1,
                            color: AppColors.backgroundMain,
                          ),
                          _rowtxt(
                            title: language.changePassword,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChangePassword(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 32),
                          Text(
                            language.activities,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          // SizedBox(height: 16),
                          // _rowtxt(title: 'การถูกใจ', ontap: () {}),
                          const Divider(
                            height: 1,
                            color: AppColors.backgroundMain,
                          ),
                          _rowtxt(
                            title: language.trainingapplication,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TrainingHistory(),
                                ),
                              );
                            },
                          ),
                          const Divider(
                            height: 1,
                            color: AppColors.backgroundMain,
                          ),
                          _rowtxt(
                            title: language.interest,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Interests(isEdit: true),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 32),
                          Text(
                            language.settings,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 16),
                          _rowtxt(
                            title: language.setupnoti,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NotificationSettings(),
                                ),
                              );
                            },
                          ),
                          const Divider(
                            height: 1,
                            color: AppColors.backgroundMain,
                          ),
                          _rowtxt(
                            title: language.changelanguage,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LanguagePage(),
                                ),
                              );
                            },
                          ),

                          const Divider(
                            height: 1,
                            color: AppColors.backgroundMain,
                          ),
                          _rowtxt(
                            title: language.aboutUs,
                            ontap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AboutUs(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // รูปโปรไฟล์
                  Positioned(
                    top: -70,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 140,
                            width: 140,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(75),
                              border: Border.all(width: 6, color: Colors.white),
                              color: AppColors.primary,
                            ),
                            child: ClipOval(
                              child: OverflowBox(
                                minWidth: 150,
                                maxWidth: 150,
                                minHeight: 150,
                                maxHeight: 150,
                                child:
                                    _imageUrl.isNotEmpty && _imageUrl != ''
                                        ? Image.network(
                                          _imageUrl,
                                          fit: BoxFit.cover,
                                        )
                                        : Image.asset(
                                          'assets/DSD/imgs/profile.png',
                                          fit: BoxFit.cover,
                                        ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    showCustomDialog(
                      context,
                      title: language.confirmDeleteAccountTitle,
                      description: language.confirmDeleteAccountDescription,
                      onConfirm: () {
                        deleteAccount(context);
                      },
                    );
                  },
                  child: Text(
                    language.deleteaccount,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: _isLoggingOut ? null : _logout,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFF6C4099), width: 1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child:
                        _isLoggingOut
                            ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF6C4099),
                              ),
                            )
                            : Text(
                              language.logout,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6C4099),
                              ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InkWell _rowtxt({required String title, required VoidCallback ontap}) {
    return InkWell(
      onTap: () => ontap(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.arrow_forward_ios, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
