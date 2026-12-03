// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/blank_page/carousel.dart';
import 'package:dsd/blank_page/format.dart';
import 'package:dsd/blank_page/launch.dart';

import 'package:dsd/blank_page/webview.dart';
import 'package:dsd/interests.dart';
import 'package:dsd/pdpa.dart';
import 'package:dsd/technician/technician.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:dsd/training/training_all.dart';
import 'package:dsd/license/license_page.dart';
import 'package:dsd/login.dart';
import 'package:dsd/service/service_data.dart';
import 'package:dsd/news/new_all.dart';
import 'package:dsd/news/new_detail.dart';
import 'package:dsd/privilege/privilege_all.dart';
import 'package:dsd/privilege/privilege_detail.dart';
import 'package:dsd/privilege/privilege_empty.dart';
import 'package:dsd/profile/technician_ecard_page.dart';
import 'package:dsd/service/service_allpage.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/fiscal_year.dart';
import 'package:dsd/style_theme.dart';
import 'package:dsd/verified/verified_thaid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  final Function(int) onTabChange;
  final Future<dynamic> Function(String, Map<String, dynamic>)? request;
  const HomePage({super.key, required this.onTabChange, this.request});

  @override
  State<HomePage> createState() => HomePageState();
}

// class HomePageState extends State<HomePage> {
class HomePageState extends State<HomePage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final storage = FlutterSecureStorage();

  String _imageUrl = '';
  String _code = '';
  String category = '';
  String idcard = '';
  String _prefixName = '';
  String _phone = '';
  String _email = '';
  bool isCert = false;
  bool isPdpa = false;

  final txtFirstName = TextEditingController();
  final txtLastName = TextEditingController();
  final searchController = TextEditingController();
  late final AnimationController _certGlowController;
  late Future<List<Map<String, dynamic>>> _privilegeFuture;
  String? _trainingErrorMessage;

  List<Map<String, String>> training = [];

  bool _hasSelectedInterest = true;
  @override
  void initState() {
    super.initState();
    _certGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _privilegeFuture = _futurePrivilege();
    loadData();
  }

  @override
  void dispose() {
    _certGlowController.dispose();
    txtFirstName.dispose();
    txtLastName.dispose();
    searchController.dispose();
    super.dispose();
  }

  /*===============================>> LOAD DATA <<=============================== */

  Future<void> refreshPage() async {
    final privilegeFuture = _futurePrivilege();
    setState(() {
      _privilegeFuture = privilegeFuture;
    });
    await loadData();
  }

  Future<void> loadData() async {
    final code = await storage.read(key: 'profileCode');
    final profileCategory = await storage.read(key: 'profileCategory');
    final profileFirstName = await storage.read(key: 'profileFirstName') ?? '';
    final profileLastName = await storage.read(key: 'profileLastName') ?? '';
    final profileImageUrl = await storage.read(key: 'profileImageUrl') ?? '';
    final storedIdCard = await storage.read(key: 'idcard') ?? '';

    if (code == null || code.isEmpty) {
      if (!mounted) return;
      setState(() {
        _code = '';
        category = '';
        idcard = '';
        _prefixName = '';
        _phone = '';
        _email = '';
        isCert = false;
        _imageUrl = '';
        txtFirstName.clear();
        txtLastName.clear();
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _code = code;
      category = profileCategory ?? '';
      _imageUrl = profileImageUrl;
      idcard = storedIdCard;
      txtFirstName.text = profileFirstName;
      txtLastName.text = profileLastName;
    });

    final value = await postapi('${registerV2}read', {"code": _code});

    if (value != null &&
        value['objectData'] != null &&
        value['objectData'].isNotEmpty) {
      var user = value['objectData'][0];

      if (!mounted) return;
      setState(() {
        _imageUrl = user['imageUrl'] ?? '';
        _prefixName = user['prefixName'] ?? '';
        txtFirstName.text = user['firstName'] ?? '';
        txtLastName.text = user['lastName'] ?? '';
        idcard = user['idcard'] ?? '';
        _phone = user['phone'] ?? '';
        _email = user['email'] ?? '';
        isCert = user['isCert'] == true;
        isPdpa = user['isPdpa'] == true;
      });
    }
  }

  /*============================>> API LIST <<============================ */

  Future<dynamic> _post(String url, Map<String, dynamic> body) =>
      (widget.request ?? postDio)(url, body);

  Future<List<Map<String, dynamic>>> _futureNews() async {
    final data = await _post('${newsApi}read', {'limit': 10});
    return (data as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> _futurePrivilege() async {
    final data = await _post('${privilegeApi}read', {'limit': 10});
    return (data as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> _futureTraining() async {
    try {
      _trainingErrorMessage = null;

      final profileCode = await storage.read(key: 'profileCode');

      final data = await _post('${trainingApi}readAPI', {
        'keySearch': currentThaiFiscalYear(),
        'profileCode': profileCode,
      });

      return (data as List)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (error, stackTrace) {
      debugPrint('❌ _futureTraining error: $error');
      debugPrintStack(stackTrace: stackTrace);

      _trainingErrorMessage = error.toString().replaceFirst('Exception: ', '');

      return [];
    }
  }

  /*===============================>> UI <<=============================== */

  Widget _buildRightWidget(
    BuildContext context,
    bool isLoggedIn,
    bool hasIdCard,
    bool isCertified,
  ) {
    if (!isLoggedIn || !hasIdCard) {
      return const SizedBox();
    }

    if (isCertified) {
      return AnimatedBuilder(
        animation: _certGlowController,
        builder: (context, child) {
          final glow = 0.35 + (_certGlowController.value - 0.5).abs() * 0.5;
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageLicense()),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE8D6FF).withOpacity(glow),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: const Color(0xFF6C4099).withOpacity(0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: const Color(0xFF6C4099),
                        border: Border.all(
                          width: 1,
                          color: const Color(0xFFDBDBDB),
                        ),
                      ),
                      child: Image.asset(
                        "assets/DSD/icon/icon_portfolio.png",
                        width: 40,
                        height: 40,
                      ),
                    ),
                    Positioned.fill(
                      child: FractionalTranslation(
                        translation: Offset(
                          -1.2 + (_certGlowController.value * 2.4),
                          0,
                        ),
                        child: Transform.rotate(
                          angle: -0.65,
                          child: Container(
                            width: 18,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0),
                                  Colors.white.withOpacity(0.32),
                                  Colors.white.withOpacity(0),
                                ],
                              ),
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
        },
      );
    }

    return GestureDetector(
      onTap: () {
        widget.onTabChange(2);
      },
      child: _circleIcon(
        Icon(Icons.notification_add, color: AppColors.primary, size: 30),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);

    final bool isLoggedIn = _code.isNotEmpty;
    final bool hasIdCard = idcard.isNotEmpty; // ต้องแก้จาก is cert
    final bool isCertified = isCert;

    final String name =
        isLoggedIn
            ? '${txtFirstName.text} ${txtLastName.text}'
            : language.logged;

    final String memberType =
        !isLoggedIn
            ? language.tologin
            : !hasIdCard
            ? language.verified
            : isCertified
            ? language.certified
            : language.general;
    final String imageUrl = isLoggedIn ? _imageUrl : '';
    return Scaffold(
      appBar: AppBarHome(
        name: name,
        memberType: memberType,
        imageUrl: imageUrl,
        showECardBadge: isLoggedIn && hasIdCard,
        onProfileTap: () {
          if (!isLoggedIn) {
            // เช็ค login
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginPage()),
            );
          } else if (!hasIdCard) {
            // เช็ค idcard ไม่มีไปยืนยันตัวตน
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => verifiedThaiID()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => TechnicianECardPage(
                      data: TechnicianECardData(
                        profileCode: _code,
                        prefixName: _prefixName,
                        firstName: txtFirstName.text,
                        lastName: txtLastName.text,
                        imageUrl: imageUrl,
                        idCard: idcard,
                        phone: _phone,
                        email: _email,
                      ),
                    ),
              ),
            );
          }
        },
        rightWidget: _buildRightWidget(
          context,
          isLoggedIn,
          hasIdCard,
          isCertified,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: 65 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRowText(language.service, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            ServiceAllPage(onTabChange: widget.onTabChange),
                  ),
                );
              }),

              _buildServiceSection(),
              const SizedBox(height: 12),
              buildTechnicianCard(context: context),
              const SizedBox(height: 12),
              _buildRowText(
                isLoggedIn ? language.recommended : language.recommendedGuest,
                () async {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TrainingAll()),
                  );
                },
                largerText: true,
              ),
              const SizedBox(height: 8),
              _buildCourse(),

              const SizedBox(height: 16),
              _buildRowText(language.pressrelease, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NewAll()),
                );
              }, largerText: true),
              const SizedBox(height: 16),
              _buildNew(),
              const SizedBox(height: 16),
              _buildRowText(language.privilege, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PrivilegeAll()),
                );
              }),
              const SizedBox(height: 16),
              _buildPrivilege(),
            ],
          ),
        ),
      ),
    );
  }

  /*===============================>> WIDGET <<=============================== */

  Widget buildTechnicianCard({required BuildContext context}) {
    final language = AppStrings.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        if (isCert && !isPdpa) {
          final consent = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const TechnicianPDPA()),
          );
          if (!context.mounted || !mounted || consent == null) return;
          setState(() => isPdpa = consent);
          if (!consent) return;
        }
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TechnicianPage()),
        );
      },
      child: Container(
        height: 84,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFAE8), Color(0xFFFFE9A3)],
          ),
          border: Border.all(color: const Color(0xFFE9CC75), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8A6A18).withOpacity(.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: MediaQuery.sizeOf(context).width * .30,
                child: ClipRect(
                  child: Opacity(
                    opacity: .30,
                    child: Transform.scale(
                      scale: 2.2,
                      alignment: Alignment.centerRight,
                      child: Image.asset(
                        'assets/DSD/imgs/certified_technician.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: const [.58, .74, 1],
                      colors: [
                        Colors.transparent,
                        const Color(0xFFFFE9A3).withOpacity(.36),
                        const Color(0xFFFFE9A3).withOpacity(.08),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            language.technicianHomeTitle,
                            style: TextStyle(
                              fontFamily: "Kanit",
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4F4630),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 3),
                          Text(
                            language.technicianHomeSubtitle,
                            style: TextStyle(
                              fontFamily: "Kanit",
                              fontSize: 10.5,
                              color: Color(0xFF756D59),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.86),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(.94),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF80631A).withOpacity(.12),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Color(0xFF82651A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleIcon(Widget child) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        border: Border.all(width: 1, color: const Color(0xFFDBDBDB)),
      ),
      child: child,
    );
  }

  Widget _buildRowText(
    String title,
    VoidCallback onTap, {
    bool largerText = false,
  }) {
    final language = AppStrings.of(context); // ← ดึง strings ตาม locale
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: largerText ? 20 : 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Kanit',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: largerText ? 44 : 0),
            child: Center(
              widthFactor: 1,
              child: Text(
                "${language.seeall} >",
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: 'Kanit',
                  fontSize: largerText ? 16 : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceSection() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 10),
      itemCount: services(context).length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final service = services(context)[index];

        return _buildServiceCard(
          service.title,
          service.image,
          onTap: () {
            service.onTap(context, widget.onTabChange); // ✅ ส่งเพิ่มตรงนี้
          },
        );
      },
    );
  }

  Widget _buildServiceCard(
    String title,
    String imageUrl, {
    required VoidCallback onTap,
  }) {
    return Material(
      // ✅ เพิ่มตรงนี้
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset(imageUrl, fit: BoxFit.fill)),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 35,
                color: AppColors.primary,
                alignment: Alignment.center,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Kanit',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseNotice(String message, {required double minHeight}) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.35)),
      ),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontFamily: 'Kanit'),
        ),
      ),
    );
  }

  Widget _buildCourse() {
    final language = AppStrings.of(context);
    return FutureBuilder(
      future: _futureTraining(),
      builder: (context, snapshot) {
        final cardHeight =
            (MediaQuery.sizeOf(context).height * 0.275 + 12)
                .clamp(252.0, double.infinity)
                .toDouble();
        return snapshot.data == null || snapshot.data!.isEmpty
            ? _trainingErrorMessage != null
                ? _buildCourseNotice(_trainingErrorMessage!, minHeight: 58)
                : _hasSelectedInterest
                ? _buildCourseNotice(
                  language.noRecommendedCourses,
                  minHeight: 72,
                )
                : Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9E6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ยังไม่ได้เลือกความสนใจ',
                              style: TextStyle(
                                fontFamily: 'Kanit',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4F4630),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'เลือกความสนใจเพื่อรับคอร์สที่เหมาะกับคุณ',
                              style: TextStyle(
                                fontFamily: "Kanit",
                                fontSize: 12.5,
                                color: Color(0xFF756D59),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Interests(isEdit: false),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.86),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(.94),
                            ),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
            : SizedBox(
              height: cardHeight,
              child: ListView.separated(
                separatorBuilder:
                    (BuildContext context, int index) =>
                        const SizedBox(width: 12),
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data?.length ?? 0,
                itemBuilder: (context, index) {
                  final training = snapshot.data![index];
                  return SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.45,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openTraining(training),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 85,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                                child: Image.asset(
                                  'assets/DSD/imgs/2.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 38,
                                      child: Text(
                                        training['course'] ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/DSD/icon/icon date.png',
                                          width: 14,
                                          color: const Color(0xFFBB439C),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            " ระยะเวลาที่ฝึก ${training['period'] ?? ''} ชั่วโมง",
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textDark,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Kanit',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/DSD/icon/icon_calendar_full.png',
                                          width: 14,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            "วันเริ่ม ${formatDate(training['dsdStartDate'] ?? '')}",
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textDark,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Kanit',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/DSD/icon/icon_calendar_full.png',
                                          width: 14,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            "วันสิ้นสุด ${formatDate(training['dsdEndDate'] ?? '')}",
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textDark,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Kanit',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF6FC546),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            "สมัคร",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Kanit',
                                            ),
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
                      ),
                    ),
                  );
                },
              ),
            );
      },
    );
  }

  void _openTraining(Map<String, dynamic> training) {
    final id = training['trainingId']?.toString().trim() ?? '';
    if (id.isEmpty) {
      final thai = Localizations.localeOf(context).languageCode == 'th';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            thai
                ? 'ยังไม่มีข้อมูลสำหรับสมัครคอร์สนี้'
                : 'Registration details are unavailable for this course.',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => WebViewPage(
              url: buildTrainingUrl(training),
              title: AppStrings.of(context).trainingCourses,
              titleFontSize: 17,
              showLoadErrors: true,
            ),
      ),
    );
  }

  Widget _buildNew() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureNews(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }
        final newsList = snapshot.data!;
        final provider = context.watch<LocaleProvider>();
        final selectedCode = provider.locale.languageCode;
        return CarouselBanner<Map<String, dynamic>>(
          items: newsList,
          height: 200,
          itemBuilder: (context, news) {
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NewsDetailPage(news: news)),
                );
              },

              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    news['imageUrl'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black87],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            // news['title'] ?? '',
                            selectedCode == 'th'
                                ? news['title']
                                : news['titleEN'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Kanit',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Image.asset(
                                'assets/DSD/icon/icon date.png',
                                width: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                // news['docDate'] ?? '',
                                formatDate(news['docDate'] ?? ''),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  _buildPrivilege() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _privilegeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Center(child: Text(AppStrings.of(context).loaddata));
        }
        if (snapshot.data?.isEmpty ?? true) {
          return const PrivilegeEmpty();
        }
        final privilege = snapshot.data!;
        final provider = context.watch<LocaleProvider>();
        final selectedCode = provider.locale.languageCode;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 10),
          itemCount: privilege.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.87,
          ),
          itemBuilder: (context, index) {
            final item = privilege[index];
            return _buildPrivilegeCard(
              selectedCode == 'th'
                  ? item['title'] ?? ''
                  : item['titleEN'] ?? '',

              item['imageUrl'] ?? '',
              item['dateStart'] ?? '',

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrivilegeDetail(privilege: item),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPrivilegeCard(
    String title,
    String imageUrl,
    String date, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  // item['imageUrl'] ?? '',
                  imageUrl,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) =>
                          Container(height: 120, color: Colors.grey[200]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // ignore: unnecessary_null_comparison
                    date != null && date != '' && date != 'Invalid date'
                        ? Row(
                          children: [
                            Image.asset(
                              'assets/DSD/icon/icon date.png',
                              width: 14,
                              color: AppColors.borderColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatDate(date),

                              style: const TextStyle(
                                color: AppColors.borderColor,
                                fontSize: 11,
                                fontFamily: 'Kanit',
                              ),
                            ),
                          ],
                        )
                        : SizedBox(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
