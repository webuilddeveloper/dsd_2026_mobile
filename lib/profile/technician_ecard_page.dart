import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/profile/ecard_share_service.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

enum ECardThemeStyle { royalPurple, obsidianCarbon, goldPrestige }

int _countCertificatesByType(
  List<Map<String, dynamic>> certificates,
  String type,
) =>
    certificates
        .where((item) => item['typeOfTrain']?.toString() == type)
        .length;

String _ecardStatus(
  AppStrings language, {
  required int trainingCount,
  required int testingCount,
  required int evalCount,
}) {
  if (evalCount > 0) return language.certified;
  if (trainingCount > 0 && testingCount > 0) {
    return language.ecardTrainingAndTestingStatus;
  }
  if (testingCount > 0) return language.ecardTestingStatus;
  if (trainingCount > 0) return language.ecardTrainingStatus;
  return language.general;
}

class TechnicianECardData {
  final String profileCode;
  final String prefixName;
  final String firstName;
  final String lastName;
  final String imageUrl;
  final String idCard;
  final String phone;
  final String email;

  const TechnicianECardData({
    required this.profileCode,
    this.prefixName = '',
    this.firstName = '',
    this.lastName = '',
    this.imageUrl = '',
    this.idCard = '',
    this.phone = '',
    this.email = '',
  });

  String get fullName {
    final parts =
        [
          prefixName,
          firstName,
          lastName,
        ].map((part) => part.trim()).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return 'สมาชิก DSD';
    return parts.join(' ');
  }

  /// Masks Thai 13-digit national ID for PDPA privacy when sharing publicly.
  String get maskedIdCard {
    final digits = idCard.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 13) {
      return 'X-XXXX-XXXXX-${digits.substring(10, 12)}-${digits.substring(12)}';
    }
    final trimmed = idCard.trim();
    if (trimmed.isEmpty) return '-';
    if (trimmed.length <= 3) return trimmed;
    final visible = trimmed.substring(trimmed.length - 3);
    return '${'•' * math.min(6, trimmed.length - 3)}$visible';
  }

  String get memberCodeDisplay {
    final clean = profileCode.trim();
    if (clean.isEmpty) return 'DSD-MEMBER';
    final rawSuffix =
        clean.length > 8 ? clean.substring(clean.length - 8) : clean;
    final suffix = rawSuffix.replaceFirst(RegExp(r'^-+'), '');
    if (suffix.isEmpty) return 'DSD-MEMBER';
    return 'DSD-${suffix.toUpperCase()}';
  }

  String buildShareMessage({
    required List<Map<String, dynamic>> certificates,
    required bool showPhone,
    required bool showEmail,
    bool isThai = true,
  }) {
    final trainingCount = _countCertificatesByType(certificates, '1');
    final testingCount = _countCertificatesByType(certificates, '2');
    final evalCount = _countCertificatesByType(certificates, '3');
    final isCertified = evalCount > 0;
    final language = isThai ? AppStrings.th : AppStrings.en;
    final status = _ecardStatus(
      language,
      trainingCount: trainingCount,
      testingCount: testingCount,
      evalCount: evalCount,
    );

    final highlights =
        certificates
            .map((e) => (e['course'] ?? '').toString().trim())
            .where((course) => course.isNotEmpty)
            .take(2)
            .toList();

    final lines = <String>[
      if (isThai) ...[
        '🪪 DSD Digital Technician E-Card',
        'กรมพัฒนาฝีมือแรงงาน (DSD E-Cer)',
        '━━━━━━━━━━━━━━━━',
        '👤 $fullName',
        '${isCertified ? '✅' : '🛡️'} สถานะ: $status',
        '🆔 รหัสสมาชิก: $memberCodeDisplay',
        if (certificates.isNotEmpty)
          '🎓 ฝึกอบรม $trainingCount | มาตรฐานฝีมือฯ $testingCount | รับรองความรู้ฯ $evalCount',
        if (highlights.isNotEmpty)
          '🏅 ความเชี่ยวชาญ: ${highlights.join(' • ')}',
        if (showPhone && phone.trim().isNotEmpty) '📞 โทร: ${phone.trim()}',
        if (showEmail && email.trim().isNotEmpty) '✉️ อีเมล: ${email.trim()}',
        '━━━━━━━━━━━━━━━━',
        'ออกบัตรผ่านแอปพลิเคชัน DSD E-Cer',
      ] else ...[
        '🪪 DSD Digital Technician E-Card',
        'Department of Skill Development (DSD E-Cer)',
        '━━━━━━━━━━━━━━━━',
        '👤 $fullName',
        '${isCertified ? '✅' : '🛡️'} Status: $status',
        '🆔 Member ID: $memberCodeDisplay',
        if (certificates.isNotEmpty)
          '🎓 Training: $trainingCount | Skill Test: $testingCount | Certified: $evalCount',
        if (highlights.isNotEmpty) '🏅 Credentials: ${highlights.join(' • ')}',
        if (showPhone && phone.trim().isNotEmpty) '📞 Phone: ${phone.trim()}',
        if (showEmail && email.trim().isNotEmpty) '✉️ Email: ${email.trim()}',
        '━━━━━━━━━━━━━━━━',
        'Issued via DSD E-Cer Mobile Application',
      ],
    ];
    return lines.join('\n');
  }
}

class TechnicianECardPage extends StatefulWidget {
  final TechnicianECardData data;

  /// Optional test/override hooks.
  final Future<List<Map<String, dynamic>>> Function(String idCard)?
  fetchCertificates;
  final Future<ECardShareOutcome> Function({
    required Uint8List pngBytes,
    required String caption,
    Rect? sharePositionOrigin,
  })?
  onShareImageToLine;
  final Future<ECardShareOutcome> Function({
    required Uint8List pngBytes,
    required String caption,
    Rect? sharePositionOrigin,
  })?
  onShareOtherApps;
  final Future<bool> Function(String message)? onShareTextToLine;

  const TechnicianECardPage({
    super.key,
    required this.data,
    this.fetchCertificates,
    this.onShareImageToLine,
    this.onShareOtherApps,
    this.onShareTextToLine,
  });

  @override
  State<TechnicianECardPage> createState() => _TechnicianECardPageState();
}

class _TechnicianECardPageState extends State<TechnicianECardPage>
    with TickerProviderStateMixin {
  final GlobalKey _cardBoundaryKey = GlobalKey();
  final GlobalKey _shareActionsKey = GlobalKey();

  late final AnimationController _sheenController;
  late final AnimationController _tiltResetController;

  ECardThemeStyle _selectedTheme = ECardThemeStyle.royalPurple;
  List<Map<String, dynamic>> _certificates = [];
  bool _loadingCertificates = false;
  bool _isSharing = false;
  late bool _showPhone;
  bool _showEmail = false;

  Offset _tiltOffset = Offset.zero;
  Offset _tiltResetStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _showPhone = widget.data.phone.trim().isNotEmpty;
    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _tiltResetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(() {
      final t = Curves.easeOutCubic.transform(_tiltResetController.value);
      setState(() {
        _tiltOffset = Offset.lerp(_tiltResetStart, Offset.zero, t)!;
      });
    });

    _loadCertificates();
  }

  @override
  void dispose() {
    _sheenController.dispose();
    _tiltResetController.dispose();
    super.dispose();
  }

  Future<void> _loadCertificates() async {
    final idCard = widget.data.idCard.trim();
    if (idCard.isEmpty) return;

    setState(() => _loadingCertificates = true);
    try {
      final result =
          widget.fetchCertificates != null
              ? await widget.fetchCertificates!(idCard)
              : await _defaultFetchCertificates(idCard);
      if (!mounted) return;
      setState(() {
        _certificates = result;
        _loadingCertificates = false;
      });
    } catch (error, stackTrace) {
      debugPrint(
        'TechnicianECardPage loadCertificates error: $error\n$stackTrace',
      );
      if (!mounted) return;
      setState(() => _loadingCertificates = false);
    }
  }

  Future<List<Map<String, dynamic>>> _defaultFetchCertificates(
    String idCard,
  ) async {
    final data = await postDio(getCert, {
      'idcard': idCard,
    }).timeout(const Duration(seconds: 15));
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  List<Map<String, dynamic>> get _highlightCertificates {
    final prioritized = List<Map<String, dynamic>>.from(_certificates)
      ..sort((a, b) {
        int rank(Map<String, dynamic> m) {
          switch (m['typeOfTrain']?.toString()) {
            case '3':
              return 0;
            case '2':
              return 1;
            default:
              return 2;
          }
        }

        return rank(a).compareTo(rank(b));
      });
    return prioritized
        .where((item) => (item['course'] ?? '').toString().trim().isNotEmpty)
        .take(2)
        .toList();
  }

  /// Safely checks `debugNeedsPaint` only inside `assert()` because Flutter's
  /// `RenderObject.debugNeedsPaint` throws `LateInitializationError` in
  /// release/profile builds where assertions are stripped.
  bool _needsPaintInDebug(RenderRepaintBoundary boundary) {
    var needsPaint = false;
    assert(() {
      needsPaint = boundary.debugNeedsPaint;
      return true;
    }());
    return needsPaint;
  }

  Future<Uint8List?> _captureCardPng() async {
    RenderRepaintBoundary? boundary;
    for (var attempt = 0; attempt < 6; attempt++) {
      WidgetsBinding.instance.ensureVisualUpdate();
      await WidgetsBinding.instance.endOfFrame;
      boundary =
          _cardBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary != null && !_needsPaintInDebug(boundary)) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 24));
    }

    if (boundary == null || _needsPaintInDebug(boundary)) return null;

    final targetRatio =
        mounted
            ? MediaQuery.of(context).devicePixelRatio.clamp(2.0, 3.0).toDouble()
            : 2.5;

    for (final ratio in <double>[targetRatio, 2.0, 1.5]) {
      try {
        final image = await boundary.toImage(pixelRatio: ratio);
        try {
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          final bytes = byteData?.buffer.asUint8List();
          if (bytes != null && bytes.isNotEmpty) {
            return bytes;
          }
        } finally {
          image.dispose();
        }
      } catch (error) {
        debugPrint('ECard toImage(ratio=$ratio) failed: $error');
      }
    }
    return null;
  }

  Rect _shareOrigin(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final buttonBox =
        _shareActionsKey.currentContext?.findRenderObject() as RenderBox?;
    if (buttonBox != null && buttonBox.hasSize) {
      final topLeft = buttonBox.localToGlobal(Offset.zero);
      final left =
          topLeft.dx.clamp(1.0, math.max(1.0, screenSize.width - 2)).toDouble();
      final top =
          topLeft.dy
              .clamp(1.0, math.max(1.0, screenSize.height - 2))
              .toDouble();
      final width =
          buttonBox.size.width
              .clamp(1.0, math.max(1.0, screenSize.width - left))
              .toDouble();
      final height =
          buttonBox.size.height
              .clamp(1.0, math.max(1.0, screenSize.height - top))
              .toDouble();
      return Rect.fromLTWH(left, top, width, height);
    }
    return Rect.fromLTWH(screenSize.width / 2, screenSize.height / 2, 1, 1);
  }

  String _buildCaption(BuildContext context) {
    final isThai = Localizations.localeOf(context).languageCode != 'en';
    return widget.data.buildShareMessage(
      certificates: _certificates,
      showPhone: _showPhone,
      showEmail: _showEmail,
      isThai: isThai,
    );
  }

  Future<void> _handleShareImage({required bool preferDirectLine}) async {
    if (_isSharing) return;
    final language = AppStrings.of(context);
    final caption = _buildCaption(context);
    final origin = _shareOrigin(context);

    _sheenController.stop();
    setState(() => _isSharing = true);
    try {
      final pngBytes = await _captureCardPng();
      if (pngBytes == null || pngBytes.isEmpty) {
        throw StateError('Unable to capture E-Card image');
      }

      if (preferDirectLine) {
        final handler =
            widget.onShareImageToLine ?? ECardShareService.shareImageToLine;
        await handler(
          pngBytes: pngBytes,
          caption: caption,
          sharePositionOrigin: origin,
        );
      } else {
        final handler =
            widget.onShareOtherApps ??
            ECardShareService.shareImageToSystemSheet;
        await handler(
          pngBytes: pngBytes,
          caption: caption,
          sharePositionOrigin: origin,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('TechnicianECardPage share error: $error\n$stackTrace');
      if (!mounted) return;
      final detail =
          kDebugMode ? '\n(${error.toString().split('\n').first})' : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${language.ecardShareFailed}$detail'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
        _sheenController.repeat();
      }
    }
  }

  Future<void> _handleShareTextToLine() async {
    if (_isSharing) return;
    final language = AppStrings.of(context);
    final caption = _buildCaption(context);
    final origin = _shareOrigin(context);

    setState(() => _isSharing = true);
    try {
      final launched =
          widget.onShareTextToLine != null
              ? await widget.onShareTextToLine!(caption)
              : await ECardShareService.shareTextDirectlyToLine(
                caption,
                sharePositionOrigin: origin,
              );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(language.ecardShareFailed),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('TechnicianECardPage share text error: $error\n$stackTrace');
      if (!mounted) return;
      final detail =
          kDebugMode ? '\n(${error.toString().split('\n').first})' : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${language.ecardShareFailed}$detail'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  String _formattedToday(BuildContext context) {
    final now = DateTime.now();
    final isThai = Localizations.localeOf(context).languageCode != 'en';
    if (isThai) {
      const months = [
        'ม.ค.',
        'ก.พ.',
        'มี.ค.',
        'เม.ย.',
        'พ.ค.',
        'มิ.ย.',
        'ก.ค.',
        'ส.ค.',
        'ก.ย.',
        'ต.ค.',
        'พ.ย.',
        'ธ.ค.',
      ];
      return '${now.day} ${months[now.month - 1]} ${now.year + 543}';
    }
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${monthsEn[now.month - 1]} ${now.year}';
  }

  _ECardPalette _paletteFor(ECardThemeStyle style) {
    switch (style) {
      case ECardThemeStyle.royalPurple:
        return const _ECardPalette(
          bgColors: [Color(0xFF140729), Color(0xFF31115E), Color(0xFF53208E)],
          borderColors: [
            Color(0xFFFFF0A8),
            Color(0xFFE4B433),
            Color(0xFF9F6E17),
            Color(0xFFFFF0A8),
          ],
          accentColor: Color(0xFFF6D64E),
          glowColor: Color(0xFFB36BFF),
          chipBg: Color(0x28FFFFFF),
          swatchColor: Color(0xFF4F1964),
        );
      case ECardThemeStyle.obsidianCarbon:
        return const _ECardPalette(
          bgColors: [Color(0xFF0C0F14), Color(0xFF1B2230), Color(0xFF10151F)],
          borderColors: [
            Color(0xFFF5D34C),
            Color(0xFF8C7430),
            Color(0xFF3E4A60),
            Color(0xFFF5D34C),
          ],
          accentColor: Color(0xFFEFCD03),
          glowColor: Color(0xFFEFCD03),
          chipBg: Color(0x22FFFFFF),
          swatchColor: Color(0xFF1B2230),
        );
      case ECardThemeStyle.goldPrestige:
        return const _ECardPalette(
          bgColors: [Color(0xFF281C06), Color(0xFF5E4311), Color(0xFF8B651A)],
          borderColors: [
            Color(0xFFFFF7CC),
            Color(0xFFE7BA3E),
            Color(0xFF8A6214),
            Color(0xFFFFF7CC),
          ],
          accentColor: Color(0xFFFFEC9E),
          glowColor: Color(0xFFFFD863),
          chipBg: Color(0x28000000),
          swatchColor: Color(0xFFD8A32B),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final palette = _paletteFor(_selectedTheme);

    return Scaffold(
      backgroundColor: AppColors.backgroundMain,
      appBar: appBar(
        title: language.ecardTitle,
        backBtn: true,
        rightBtn: false,
        backAction: () => Navigator.pop(context),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInteractiveCard(context, palette, language),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.touch_app_rounded,
                        size: 14,
                        color: AppColors.textgrey,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          language.ecardShareHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textgrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildThemeSelector(language),
                  if (widget.data.phone.trim().isNotEmpty ||
                      widget.data.email.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildContactToggles(language),
                  ],
                  const SizedBox(height: 20),
                  _buildShareActions(language),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveCard(
    BuildContext context,
    _ECardPalette palette,
    AppStrings language,
  ) {
    final rotateX = (-_tiltOffset.dy).clamp(-0.14, 0.14);
    final rotateY = (_tiltOffset.dx).clamp(-0.14, 0.14);

    return GestureDetector(
      onPanStart: (_) {
        if (_tiltResetController.isAnimating) {
          _tiltResetController.stop();
        }
      },
      onPanUpdate: (details) {
        setState(() {
          _tiltOffset = Offset(
            (_tiltOffset.dx + details.delta.dx * 0.0016).clamp(-0.14, 0.14),
            (_tiltOffset.dy + details.delta.dy * 0.0016).clamp(-0.14, 0.14),
          );
        });
      },
      onPanEnd: (_) {
        _tiltResetStart = _tiltOffset;
        _tiltResetController.forward(from: 0);
      },
      onPanCancel: () {
        _tiltResetStart = _tiltOffset;
        _tiltResetController.forward(from: 0);
      },
      child: Transform(
        alignment: Alignment.center,
        transform:
            Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateX(rotateX)
              ..rotateY(rotateY),
        child: RepaintBoundary(
          key: _cardBoundaryKey,
          child: _buildECardSurface(context, palette, language),
        ),
      ),
    );
  }

  Widget _buildECardSurface(
    BuildContext context,
    _ECardPalette palette,
    AppStrings language,
  ) {
    final trainingCount = _countCertificatesByType(_certificates, '1');
    final testingCount = _countCertificatesByType(_certificates, '2');
    final evalCount = _countCertificatesByType(_certificates, '3');
    final isCertified = evalCount > 0;
    final status = _ecardStatus(
      language,
      trainingCount: trainingCount,
      testingCount: testingCount,
      evalCount: evalCount,
    );
    final highlights = _highlightCertificates;
    final showContactBar =
        (_showPhone && widget.data.phone.trim().isNotEmpty) ||
        (_showEmail && widget.data.email.trim().isNotEmpty);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.borderColors,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.bgColors.first.withValues(alpha: 0.34),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: palette.accentColor.withValues(alpha: 0.16),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Base metallic gradient + custom circuit overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: palette.bgColors,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _sheenController,
                builder: (context, _) {
                  final shimmerProgress =
                      _isSharing
                          ? 0.42
                          : (_sheenController.value + _tiltOffset.dx * 1.4) %
                              1.0;
                  return CustomPaint(
                    painter: _ECardCircuitPainter(
                      accentColor: palette.accentColor,
                      glowColor: palette.glowColor,
                      sheenProgress: shimmerProgress,
                    ),
                  );
                },
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Official Header + Status Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: palette.accentColor.withValues(alpha: 0.8),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/DSD/imgs/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              language.ecardDepartment,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              language.ecardSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.accentColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusPill(isCertified, language),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // 2. Profile Hero Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: palette.borderColors,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: palette.accentColor.withValues(alpha: 0.3),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: SizedBox(
                            width: 70,
                            height: 70,
                            child: _buildAvatar(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.data.fullName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              status,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.accentColor,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _buildMicroBadge(
                                  icon: Icons.badge_outlined,
                                  label: widget.data.memberCodeDisplay,
                                  bg: palette.chipBg,
                                  accent: palette.accentColor,
                                ),
                                if (widget.data.idCard.trim().isNotEmpty)
                                  _buildMicroBadge(
                                    icon: Icons.shield_outlined,
                                    label: widget.data.maskedIdCard,
                                    bg: palette.chipBg,
                                    accent: Colors.white.withValues(alpha: 0.9),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // 3. Skill & Credential Stats Strip
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatTile(
                          label: language.ecardTrainingStat,
                          value: trainingCount,
                          palette: palette,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatTile(
                          label: language.ecardSkillStat,
                          value: testingCount,
                          palette: palette,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatTile(
                          label: language.ecardCertStat,
                          value: evalCount,
                          palette: palette,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 4. Highlights / Verified Statement Panel
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.accentColor.withValues(alpha: 0.28),
                      ),
                    ),
                    child:
                        highlights.isNotEmpty
                            ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 15,
                                      color: palette.accentColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        language.ecardHighlightsTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.accentColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...highlights.map((item) {
                                  final course =
                                      (item['course'] ?? '').toString().trim();
                                  final certNo =
                                      (item['certificateNo'] ?? '')
                                          .toString()
                                          .trim();
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4,
                                          ),
                                          child: Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: palette.accentColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: RichText(
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            text: TextSpan(
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                height: 1.35,
                                              ),
                                              children: [
                                                TextSpan(text: course),
                                                if (certNo.isNotEmpty)
                                                  TextSpan(
                                                    text: ' ($certNo)',
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.68,
                                                          ),
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            )
                            : Row(
                              children: [
                                Icon(
                                  isCertified
                                      ? Icons.workspace_premium_rounded
                                      : Icons.verified_user_rounded,
                                  size: 20,
                                  color: palette.accentColor,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    language.ecardVerifiedStatement,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                  ),

                  // 5. Optional Contact Row (toggled by user)
                  if (showContactBar) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        if (_showPhone && widget.data.phone.trim().isNotEmpty)
                          _buildContactChip(
                            icon: Icons.phone_rounded,
                            value: widget.data.phone.trim(),
                            palette: palette,
                          ),
                        if (_showEmail && widget.data.email.trim().isNotEmpty)
                          _buildContactChip(
                            icon: Icons.email_rounded,
                            value: widget.data.email.trim(),
                            palette: palette,
                          ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Metallic divider
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          palette.accentColor.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 6. Card Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              language.ecardIssuedBy,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formattedToday(context),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            colors: [
                              palette.accentColor.withValues(alpha: 0.22),
                              palette.accentColor.withValues(alpha: 0.08),
                            ],
                          ),
                          border: Border.all(
                            color: palette.accentColor.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 13,
                              color: palette.accentColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'DSD E-CER',
                              style: TextStyle(
                                color: palette.accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(bool isCertified, AppStrings language) {
    final color =
        isCertified ? const Color(0xFF34D399) : const Color(0xFFF6D64E);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCertified ? Icons.verified_rounded : Icons.verified_user_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            isCertified
                ? language.ecardCertifiedBadge
                : language.ecardVerifiedBadge,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    Widget fallback() => Container(
      color: const Color(0xFF2B194D),
      child: Image.asset(
        'assets/DSD/imgs/profile.png',
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) =>
                const Icon(Icons.person_rounded, size: 36, color: Colors.white),
      ),
    );

    final url = widget.data.imageUrl.trim();
    if (url.isEmpty) return fallback();

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }

  Widget _buildMicroBadge({
    required IconData icon,
    required String label,
    required Color bg,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: accent),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: accent,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required String label,
    required int value,
    required _ECardPalette palette,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          _loadingCertificates
              ? SizedBox(
                height: 22,
                width: 22,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: palette.accentColor,
                  ),
                ),
              )
              : Text(
                '$value',
                style: TextStyle(
                  color: palette.accentColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactChip({
    required IconData icon,
    required String value,
    required _ECardPalette palette,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.accentColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: palette.accentColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector(AppStrings language) {
    final options = [
      (ECardThemeStyle.royalPurple, language.ecardThemeRoyal),
      (ECardThemeStyle.obsidianCarbon, language.ecardThemeCarbon),
      (ECardThemeStyle.goldPrestige, language.ecardThemeGold),
    ];

    return Row(
      children:
          options.map((entry) {
            final style = entry.$1;
            final label = entry.$2;
            final selected = _selectedTheme == style;
            final palette = _paletteFor(style);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: style == ECardThemeStyle.goldPrestige ? 0 : 8,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedTheme = style),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : const Color(0xFFECECE4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            selected
                                ? palette.swatchColor
                                : const Color(0xFFD8D8CE),
                        width: selected ? 1.6 : 1,
                      ),
                      boxShadow:
                          selected
                              ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                              : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.swatchColor,
                            border: Border.all(
                              color: palette.accentColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildContactToggles(AppStrings language) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (widget.data.phone.trim().isNotEmpty)
          FilterChip(
            selected: _showPhone,
            onSelected: (value) => setState(() => _showPhone = value),
            avatar: Icon(
              Icons.phone_rounded,
              size: 16,
              color: _showPhone ? const Color(0xFF4F1964) : AppColors.textgrey,
            ),
            label: Text(
              language.ecardShowPhone,
              style: const TextStyle(fontSize: 12, color: AppColors.textDark),
            ),
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFF3E8FF),
            checkmarkColor: const Color(0xFF4F1964),
            side: BorderSide(
              color:
                  _showPhone ? const Color(0xFF6C4099) : AppColors.borderColor,
            ),
          ),
        if (widget.data.email.trim().isNotEmpty)
          FilterChip(
            selected: _showEmail,
            onSelected: (value) => setState(() => _showEmail = value),
            avatar: Icon(
              Icons.email_rounded,
              size: 16,
              color: _showEmail ? const Color(0xFF4F1964) : AppColors.textgrey,
            ),
            label: Text(
              language.ecardShowEmail,
              style: const TextStyle(fontSize: 12, color: AppColors.textDark),
            ),
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFF3E8FF),
            checkmarkColor: const Color(0xFF4F1964),
            side: BorderSide(
              color:
                  _showEmail ? const Color(0xFF6C4099) : AppColors.borderColor,
            ),
          ),
      ],
    );
  }

  Widget _buildShareActions(AppStrings language) {
    return Column(
      key: _shareActionsKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed:
                _isSharing
                    ? null
                    : () => _handleShareImage(preferDirectLine: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF06C755),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(
                0xFF06C755,
              ).withValues(alpha: 0.6),
              elevation: 2,
              shadowColor: const Color(0xFF06C755).withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child:
                _isSharing
                    ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _LineLogoBadge(),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            language.ecardShareLineImage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: _isSharing ? null : _handleShareTextToLine,
                  icon: const Icon(
                    Icons.chat_bubble_rounded,
                    size: 17,
                    color: Color(0xFF06C755),
                  ),
                  label: Text(
                    language.ecardShareLineText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F6E3D),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF06C755)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed:
                      _isSharing
                          ? null
                          : () => _handleShareImage(preferDirectLine: false),
                  icon: const Icon(
                    Icons.ios_share_rounded,
                    size: 17,
                    color: Color(0xFF4F1964),
                  ),
                  label: Text(
                    language.ecardShareOther,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4F1964),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF6C4099)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ECardPalette {
  final List<Color> bgColors;
  final List<Color> borderColors;
  final Color accentColor;
  final Color glowColor;
  final Color chipBg;
  final Color swatchColor;

  const _ECardPalette({
    required this.bgColors,
    required this.borderColors,
    required this.accentColor,
    required this.glowColor,
    required this.chipBg,
    required this.swatchColor,
  });
}

class _LineLogoBadge extends StatelessWidget {
  const _LineLogoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'LINE',
        style: TextStyle(
          color: Color(0xFF06C755),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ECardCircuitPainter extends CustomPainter {
  final Color accentColor;
  final Color glowColor;
  final double sheenProgress;

  const _ECardCircuitPainter({
    required this.accentColor,
    required this.glowColor,
    required this.sheenProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Soft radial corner glows
    final topGlow =
        Paint()
          ..shader = RadialGradient(
            colors: [
              glowColor.withValues(alpha: 0.28),
              glowColor.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.9, size.height * 0.1),
              radius: size.width * 0.65,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.1),
      size.width * 0.65,
      topGlow,
    );

    final bottomGlow =
        Paint()
          ..shader = RadialGradient(
            colors: [
              accentColor.withValues(alpha: 0.16),
              accentColor.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.12, size.height * 0.92),
              radius: size.width * 0.55,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.92),
      size.width * 0.55,
      bottomGlow,
    );

    // 2. Circuit trace motifs inspired by the DSD E-Cert crest
    final linePaint =
        Paint()
          ..color = accentColor.withValues(alpha: 0.12)
          ..strokeWidth = 1.1
          ..style = PaintingStyle.stroke;

    final nodePaint =
        Paint()
          ..color = accentColor.withValues(alpha: 0.24)
          ..style = PaintingStyle.fill;

    final traces = <List<Offset>>[
      [
        Offset(size.width * 0.66, 0),
        Offset(size.width * 0.66, size.height * 0.14),
        Offset(size.width * 0.78, size.height * 0.22),
        Offset(size.width, size.height * 0.22),
      ],
      [
        Offset(size.width * 0.74, 0),
        Offset(size.width * 0.74, size.height * 0.09),
        Offset(size.width * 0.86, size.height * 0.15),
      ],
      [
        Offset(0, size.height * 0.72),
        Offset(size.width * 0.18, size.height * 0.72),
        Offset(size.width * 0.26, size.height * 0.82),
        Offset(size.width * 0.26, size.height),
      ],
      [
        Offset(0, size.height * 0.8),
        Offset(size.width * 0.12, size.height * 0.8),
        Offset(size.width * 0.18, size.height * 0.88),
      ],
    ];

    for (final points in traces) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, linePaint);
      canvas.drawCircle(points.last, 2.5, nodePaint);
    }

    // 3. Subtle diagonal metallic holographic sheen
    final sheenX = -size.width * 0.5 + (size.width * 2.0 * sheenProgress);
    final sheenRect = Rect.fromLTWH(sheenX - 60, -40, 120, size.height + 80);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.35);
    canvas.translate(-size.width / 2, -size.height / 2);
    final sheenPaint =
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.09),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(sheenRect);
    canvas.drawRect(sheenRect, sheenPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ECardCircuitPainter oldDelegate) {
    return oldDelegate.sheenProgress != sheenProgress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.glowColor != glowColor;
  }
}
