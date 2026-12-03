import 'package:dsd/blank_page/appbar.dart';

import 'package:dsd/blank_page/format.dart';
import 'package:dsd/blank_page/gallery_viewer.dart';
import 'package:dsd/news/news_html.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

class NewsDetailPage extends StatefulWidget {
  final Map<String, dynamic> news; //
  const NewsDetailPage({super.key, required this.news});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  void goBack() {
    Navigator.pop(context);
  }

  @override
  void initState() {
    _readGallery();
    super.initState();
  }

  List<Map<String, dynamic>> _gallery = [];

  _readGallery() async {
    final data = await postDio('${newsGallery}read', {
      'limit': 10,
      // "skip": 0,
      'code': widget.news['code'],
    });
    setState(() {
      _gallery = (data as List).cast<Map<String, dynamic>>();

      if (widget.news['imageUrl'] != null) {
        _gallery.insert(0, {'imageUrl': widget.news['imageUrl']});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final provider = context.watch<LocaleProvider>();
    final selectedCode = provider.locale.languageCode;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: appBar(title: '--', rightBtn: false, backAction: () => goBack()),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 55,
                  ),
                  child:
                      _gallery.isNotEmpty
                          ? GestureDetector(
                            onTap:
                                () => GalleryViewer.open(
                                  context,
                                  gallery: _gallery,
                                  initialIndex: 0, // ✅ รูปแรก
                                ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                _gallery[0]['imageUrl'],
                                width: double.infinity,
                                height: 350,
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                          : SizedBox(),
                ),

                // Badge 1/2
                // Positioned(
                //   bottom: MediaQuery.of(context).padding.bottom + 0,
                //   right: 12,
                //   child: Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 8,
                //       vertical: 4,
                //     ),
                //     decoration: BoxDecoration(
                //       color: Colors.black54,
                //       borderRadius: BorderRadius.circular(12),
                //     ),
                //     child: const Text(
                //       '1/2',
                //       style: TextStyle(color: Colors.white, fontSize: 12),
                //     ),
                //   ),
                // ),
              ],
            ),

            Transform.translate(
              offset: const Offset(0, -16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cleanNewsText(
                          (selectedCode == "th"
                                  ? widget.news['title']
                                  : widget.news['titleEN'] ?? "")
                              .toString(),
                        ),

                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 16),
                      Divider(color: AppColors.borderColor),
                      SizedBox(height: 16),
                      if (_gallery.length > 1)
                        SizedBox(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _gallery.length - 1,
                            itemBuilder: (context, index) {
                              final item = _gallery[index + 1];

                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: GestureDetector(
                                  onTap:
                                      () => GalleryViewer.open(
                                        context,
                                        gallery: _gallery,
                                        initialIndex:
                                            index + 1, // ✅ ตรงนี้ใช้ได้
                                      ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      item['imageUrl'],
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      SizedBox(height: 16),
                      Text(
                        language.thedetails,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${language.dateposting} : ${formatDate(widget.news['docDate'])}',
                        style: const TextStyle(fontSize: 15),
                      ),
                      SizedBox(height: 16),

                      // Html(data: widget.news['description']),
                      // Html(
                      //   data: widget.news['description'] ?? '',
                      //   onLinkTap: (url, attributes, element) async {
                      //     await _openNewsLink(url);
                      //   },
                      // ),
                      Html(
                        data: normalizeNewsHtml(
                          widget.news['description']?.toString() ?? '',
                        ),
                        style: {
                          'body': Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            fontSize: FontSize(15),
                            lineHeight: const LineHeight(1.6),
                            textAlign: TextAlign.start,
                          ),
                          'p': Style(margin: Margins.only(bottom: 12, top: 0)),
                          'a': Style(
                            color: const Color(0xFF1565C0),
                            textDecoration: TextDecoration.underline,
                          ),
                        },
                        onLinkTap: (url, attributes, element) async {
                          await _openNewsLink(url);
                        },
                      ),
                      SizedBox(height: 32),
                      (widget.news['textButton']
                                  ?.toString()
                                  .trim()
                                  .isNotEmpty ??
                              false)
                          ? Center(
                            child: InkWell(
                              onTap: () {
                                final link = widget.news['linkUrl'];
                                _openNewsLink(link?.toString());
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: EdgeInsetsGeometry.symmetric(
                                    vertical: 8,
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    selectedCode == "th"
                                        ? widget.news['title']
                                        : widget.news['titleEN'] ?? "",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          : SizedBox(),
                      SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNewsLink(String? value) async {
    final uri = newsLinkUri(value);
    try {
      if (uri == null ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('Unable to open news link');
      }
    } catch (_) {
      if (!mounted) return;
      final thai = context.read<LocaleProvider>().locale.languageCode == 'th';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            thai ? 'ไม่สามารถเปิดลิงก์นี้ได้' : 'Unable to open this link',
          ),
        ),
      );
    }
  }
}
