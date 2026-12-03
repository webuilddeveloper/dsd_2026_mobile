import 'dart:async';

import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/blank_page/dialog_fail.dart';

import 'package:dsd/menu.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class Interests extends StatefulWidget {
  const Interests({super.key, required this.isEdit, this.request});
  final bool isEdit;
  final Future<dynamic> Function(String, Map<String, dynamic>)? request;

  @override
  State<Interests> createState() => _InterestsState();
}

class _InterestsState extends State<Interests> {
  final storage = FlutterSecureStorage();
  final TextEditingController interestController = TextEditingController();

  List<dynamic> categories = [];
  List<String> selectedItems = [];
  Map<String, ImageProvider> _readyImages = {};
  bool _isPreparing = true;
  bool _loadFailed = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  @override
  void dispose() {
    interestController.dispose();
    super.dispose();
  }

  Future<void> _loadInterests() async {
    try {
      final request = widget.request ?? postDio;
      final items =
          await request('${trainingCategoryApi}read', {
                'skip': 0,
                'limit': 999,
                'permission': 'all',
              }).timeout(const Duration(seconds: 15))
              as List;
      final selection = widget.isEdit ? await _readInterest() : <String>[];
      if (!mounted) return;

      final urls =
          items
              .map((item) => _imageUrl(item['imageUrl']))
              .whereType<String>()
              .toSet();
      final images = <String, ImageProvider>{};
      final pixelSize = (80 * MediaQuery.devicePixelRatioOf(context)).round();
      await Future.wait(
        urls.map((url) async {
          final provider = ResizeImage(
            NetworkImage(url),
            width: pixelSize,
            height: pixelSize,
            policy: ResizeImagePolicy.fit,
          );
          var failed = false;
          try {
            await precacheImage(
              provider,
              context,
              onError: (_, _) => failed = true,
            ).timeout(const Duration(seconds: 8));
            if (!failed) images[url] = provider;
          } on TimeoutException {
            // Use a placeholder for this category.
          }
        }),
      );
      if (!mounted) return;

      setState(() {
        categories = items;
        selectedItems = selection;
        _readyImages = images;
        _isPreparing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPreparing = false;
        _loadFailed = true;
      });
    }
  }

  String? _imageUrl(Object? value) {
    final url = value?.toString().trim() ?? '';
    final uri = Uri.tryParse(url);
    return uri != null &&
            (uri.scheme == 'http' || uri.scheme == 'https') &&
            uri.host.isNotEmpty
        ? url
        : null;
  }

  Future<List<String>> _readInterest() async {
    final request = widget.request ?? postDio;
    final result = await request('${register}readInterest', {
      'profileCode': await storage.read(key: 'profileCode'),
    }).timeout(const Duration(seconds: 15));

    final data = result is Map ? result['objectData'] : result;
    if (data is! List) return [];
    return data
        .where((item) => item['isActive'] == true)
        .map<String>((item) => item['trainingCategory'].toString())
        .toList();
  }

  void toggleItem(String code) {
    setState(() {
      selectedItems.contains(code)
          ? selectedItems.remove(code)
          : selectedItems.add(code);
    });
  }

  List<Map<String, dynamic>> buildTrainingCategory() {
    return categories
        .map(
          (item) => {
            "code": item['code'],
            "isActive": selectedItems.contains(item['code']),
          },
        )
        .toList();
  }

  Future<void> updateInterests() async {
    final language = AppStrings.of(context);
    if (isLoading || _isPreparing || _loadFailed) return;
    setState(() => isLoading = true);

    try {
      final profileCode = await storage.read(key: 'profileCode') ?? '';
      final profileFirstName =
          await storage.read(key: 'profileFirstName') ?? '';

      final response = await postapi('${register}CraterInterest', {
        "profileCode": profileCode,
        "trainingCategory": buildTrainingCategory(),
        "updateBy": profileFirstName,
      });

      if (mounted && response['status'] == 'S') {
        widget.isEdit
            ? showCustomDialog(
              context,
              title: language.successfully,
              description: language.interestSkip,
              cencelable: true,
              onConfirm: () {
                Navigator.pop(context);
              },
            )
            : Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => Menu()),
              (route) => false,
            );
      }
    } catch (e) {
      debugPrint('❌ updateInterests error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> skipAll() async {
    setState(() => selectedItems.clear());
    await updateInterests();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final provider = context.watch<LocaleProvider>();
    final selectedCode = provider.locale.languageCode;
    final isReady = !_isPreparing && !_loadFailed;
    final hasCategories = isReady && categories.isNotEmpty;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:
          widget.isEdit
              ? appBar(
                title: language.interest,
                rightBtn: false,
                backAction: () => Navigator.pop(context),
              )
              : AppBar(
                backgroundColor: Colors.white,
                title: Column(
                  children: [
                    Text(
                      language.selectinterests,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      language.recommendations,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: isLoading || !isReady ? null : skipAll,
                    child: Text(
                      language.skip,
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
      body:
          _isPreparing
              ? const Center(child: CircularProgressIndicator())
              : _loadFailed
              ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(language.loaddata),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isPreparing = true;
                          _loadFailed = false;
                        });
                        _loadInterests();
                      },
                      child: Text(language.calendarRetry),
                    ),
                  ],
                ),
              )
              : categories.isEmpty
              ? Center(
                child: Text(
                  selectedCode == 'th'
                      ? 'ไม่มีหมวดหมู่ความสนใจ'
                      : 'No interest categories',
                ),
              )
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                    itemBuilder: (context, index) {
                      final item = categories[index];
                      final isSelected = selectedItems.contains(item['code']);
                      final image = _readyImages[_imageUrl(item['imageUrl'])];

                      return GestureDetector(
                        onTap: () => toggleItem(item['code']),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          isSelected
                                              ? AppColors.primary
                                              : Colors.grey.withOpacity(0.25),
                                      width: isSelected ? 2.5 : 1.5,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundColor: AppColors.backgroundMain,
                                    foregroundImage: image,
                                    onForegroundImageError:
                                        image == null ? null : (_, _) {},
                                    child: const Icon(
                                      Icons.image_outlined,
                                      color: AppColors.textgrey,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primary,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedCode == "th"
                                  ? item['title']
                                  : item['titleEN'] ?? "",
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
      bottomNavigationBar:
          !hasCategories
              ? null
              : Container(
                height: 100,
                padding: const EdgeInsets.all(24),
                child: InkWell(
                  onTap: isLoading ? null : updateInterests,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child:
                          isLoading
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              : Text(
                                widget.isEdit ? language.save : language.next,

                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                  ),
                ),
              ),

      floatingActionButton:
          !isReady
              ? null
              : FloatingActionButton(
                onPressed:
                    () => showAddInterestDialog(
                      context,
                      controller: interestController,
                      onConfirm: () {},
                    ),
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.add, color: Colors.white),
              ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
