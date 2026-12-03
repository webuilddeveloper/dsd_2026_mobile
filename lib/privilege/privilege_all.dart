import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/blank_page/format.dart';
import 'package:dsd/blank_page/textfield.dart';
import 'package:dsd/privilege/privilege_detail.dart';
import 'package:dsd/privilege/privilege_empty.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PrivilegeAll extends StatefulWidget {
  const PrivilegeAll({super.key, this.request});

  final Future<dynamic> Function(String, Map<String, dynamic>)? request;

  @override
  State<PrivilegeAll> createState() => _PrivilegeAllState();
}

class _PrivilegeAllState extends State<PrivilegeAll> {
  void goBack() {
    Navigator.pop(context);
  }

  bool isLoading = true;
  bool _loadFailed = false;
  List<Map<String, dynamic>> privilegesAll = [];
  List<Map<String, dynamic>> category = [];

  @override
  void initState() {
    super.initState();
    _privilegeApi();
    _privilegeCategoryApi();
  }

  /*===============================>> API <<=============================== */
  Future<void> _privilegeApi() async {
    try {
      final request = widget.request ?? postDio;
      final data = await request('${privilegeApi}read', {'limit': 10});
      final items = (data as List).cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        privilegesAll = items;
        isLoading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _privilegeCategoryApi() async {
    try {
      final request = widget.request ?? postDio;
      final data = await request('${privilegeCategoryApi}read', {'limit': 10});
      if (!mounted) return;
      setState(() {
        category = [
          {'code': '', 'title': 'ทั้งหมด', 'titleEN': 'All'},
          ...(data as List).cast<Map<String, dynamic>>(),
        ];
      });
    } catch (_) {
      // The list remains available without category filters.
    }
  }
  /*===============================>> API <<=============================== */

  // 🔥 controller ต้องอยู่นอก build
  final TextEditingController privilegeSearch = TextEditingController();

  @override
  void dispose() {
    privilegeSearch.dispose();
    super.dispose();
  }

  int selectedIndex = 0;

  List<Map<String, dynamic>> getFilteredList() {
    List<Map<String, dynamic>> privilegeslist = privilegesAll;
    if (selectedIndex != 0) {
      final selectedCode = category[selectedIndex]['code'];
      privilegeslist =
          privilegeslist.where((e) => e['category'] == selectedCode).toList();
    }
    if (privilegeSearch.text.isNotEmpty) {
      final keyword = privilegeSearch.text.toLowerCase();

      privilegeslist =
          privilegeslist.where((e) {
            final title = (e['title'] ?? '').toString().toLowerCase();
            final titleEN = (e['titleEN'] ?? '').toString().toLowerCase();

            return title.contains(keyword) || titleEN.contains(keyword);
          }).toList();
    }

    return privilegeslist;
  }

  Widget? _buildFeedback(AppStrings language, bool noMatches) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(language.loaddata),
            TextButton(
              onPressed: () {
                setState(() => isLoading = true);
                _privilegeApi();
              },
              child: Text(language.calendarRetry),
            ),
          ],
        ),
      );
    }
    if (privilegesAll.isEmpty) return const Center(child: PrivilegeEmpty());
    if (noMatches) {
      return Center(
        child: Text(language.privilegeNoMatches, textAlign: TextAlign.center),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final provider = context.watch<LocaleProvider>();
    final selectedCode = provider.locale.languageCode;
    final items = getFilteredList();
    final feedback = _buildFeedback(language, items.isEmpty);
    return Scaffold(
      appBar: appBar(
        title: language.privilege,
        rightBtn: false,
        backBtn: true,
        backAction: () => goBack(),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 search
            buildSearch(
              hintText: "Search",
              controller: privilegeSearch,
              rightBtn: false,
              onFilterTap: () {},
              onChanged: (value) {
                setState(() {}); // 🔥 ตัวนี้สำคัญสุด
              },
            ),

            const SizedBox(height: 12),

            // 🔥 tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(category.length, (index) {
                  final isSelected = selectedIndex == index;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          border: Border.all(
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            selectedCode == 'th'
                                ? category[index]['title']
                                : category[index]['titleEN'] ?? '',
                            style: TextStyle(fontSize: 14, color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(child: feedback ?? _buildGrid(items, selectedCode)),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<Map<String, dynamic>> items, String selectedCode) {
    return GridView.builder(
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PrivilegeDetail(privilege: item),
              ),
            );
          },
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
                    item['imageUrl'] ?? '',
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
                        selectedCode == 'th'
                            ? item['title'] ?? ''
                            : item['titleEN'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),

                      item['dateStart'] != null &&
                              item['dateStart'] != '' &&
                              item['dateStart'] != 'Invalid date'
                          ? Row(
                            children: [
                              Image.asset(
                                'assets/DSD/icon/icon date.png',
                                width: 14,
                                color: AppColors.borderColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formatDate(item['dateStart']),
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
        );
      },
    );
  }
}
