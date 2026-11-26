import 'package:dsd/blank_page/format.dart';
import 'package:dsd/blank_page/webview.dart';
import 'package:dsd/news/news_html.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _hiddenOnKey = 'main_popup_hidden_on';

String _today() => DateUtils.dateOnly(DateTime.now()).toIso8601String();

Future<void> showStartupPopups(BuildContext context) async {
  final SharedPreferences preferences;
  final List<_MainPopup> popups;
  try {
    preferences = await SharedPreferences.getInstance();
    if (preferences.getString(_hiddenOnKey) == _today()) return;

    final response = await postapi('${dsd_server}mainpopup/read', {
      'skip': 0,
      'limit': 10,
      'keySearch': '',
      'permission': 'all',
      'imageUrlCreateBy':
          'https://khubdeedlt.we-builds.com/khubdeedlt-document/images/member/member_261624381.jpg',
      'updateBy': 'admincms',
      'lv0': '',
      'lv1': '',
      'lv2': '',
      'lv3': '',
      'lv4': '',
      'organization': [
        {
          'title': 'admincms',
          'lv0': '',
          'lv1': '',
          'lv2': '',
          'lv3': '',
          'lv4': '',
          'lv5': '',
          'status': 'A',
        },
      ],
    }).timeout(const Duration(seconds: 8));
    if (response is! Map || response['status'] != 'S') return;
    final data = response['objectData'];
    if (data is! List) return;
    popups =
        data
            .whereType<Map<String, dynamic>>()
            .where((item) => item['isActive'] != false)
            .map(_MainPopup.new)
            .toList();
  } catch (_) {
    return;
  }

  if (popups.isEmpty ||
      !context.mounted ||
      ModalRoute.of(context)?.isCurrent != true) {
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (_) => _MainPopupDialog(popups: popups, preferences: preferences),
  );
}

Uri? _webUri(String? value) {
  final uri = newsLinkUri(value);
  return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
      ? uri
      : null;
}

class _MainPopup {
  const _MainPopup(this.data);

  final Map<String, dynamic> data;

  String _text(String key) => data[key]?.toString().trim() ?? '';

  String _localizedText(BuildContext context, String key) {
    final english = _text('${key}EN');
    if (Localizations.localeOf(context).languageCode == 'en' &&
        english.isNotEmpty) {
      return english;
    }
    return _text(key);
  }

  String title(BuildContext context) =>
      cleanNewsText(_localizedText(context, 'title'));

  String description(BuildContext context) =>
      _localizedText(context, 'description');

  String get date {
    final value = _text('createDate');
    return formatDate(
      RegExp(r'^\d{14}$').hasMatch(value) ? value.substring(0, 8) : value,
    );
  }

  Uri? get image => _webUri(_text('imageUrl'));

  Widget? detailPage(BuildContext context) {
    switch (_text('action').toLowerCase()) {
      case 'in':
        return _MainPopupDetail(popup: this);
      case 'out':
        final url = _webUri(_text('linkUrl'));
        if (url != null) {
          return WebViewPage(url: url.toString(), title: title(context));
        }
    }
    return null;
  }
}

class _MainPopupDialog extends StatefulWidget {
  const _MainPopupDialog({required this.popups, required this.preferences});

  final List<_MainPopup> popups;
  final SharedPreferences preferences;

  @override
  State<_MainPopupDialog> createState() => _MainPopupDialogState();
}

class _MainPopupDialogState extends State<_MainPopupDialog> {
  int _index = 0;
  bool _hideToday = false;

  void _goTo(int index) {
    if (index >= 0 && index < widget.popups.length) {
      setState(() => _index = index);
    }
  }

  Future<void> _setHideToday(bool value) async {
    setState(() => _hideToday = value);
    if (value) {
      await widget.preferences.setString(_hiddenOnKey, _today());
    } else {
      await widget.preferences.remove(_hiddenOnKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final thai = Localizations.localeOf(context).languageCode == 'th';
    final popup = widget.popups[_index];
    final title = popup.title(context);
    final image = popup.image;
    final detailPage = popup.detailPage(context);
    final hasMultiplePopups = widget.popups.length > 1;
    final titleCard = Container(
      constraints: const BoxConstraints(minWidth: 180, minHeight: 100),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(title, textAlign: TextAlign.center, maxLines: 3),
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: 452),
      insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: GestureDetector(
                    onHorizontalDragEnd:
                        hasMultiplePopups
                            ? (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity != 0) {
                                _goTo(_index + (velocity < 0 ? 1 : -1));
                              }
                            }
                            : null,
                    child: Material(
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      color: Colors.transparent,
                      child: InkWell(
                        onTap:
                            detailPage == null
                                ? null
                                : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => detailPage,
                                  ),
                                ),
                        child:
                            image == null
                                ? titleCard
                                : Image.network(
                                  image.toString(),
                                  key: ValueKey(image),
                                  semanticLabel: title,
                                  fit: BoxFit.contain,
                                  frameBuilder: (_, child, frame, _) {
                                    if (frame != null) return child;
                                    return const SizedBox(
                                      width: 180,
                                      height: 120,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        ),
                                      ),
                                    );
                                  },
                                  errorBuilder: (_, _, _) => titleCard,
                                ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: labels.closeButtonTooltip,
                    padding: EdgeInsets.zero,
                    icon: const Material(
                      color: AppColors.primary,
                      elevation: 3,
                      shape: CircleBorder(),
                      child: SizedBox.square(
                        dimension: 34,
                        child: Icon(Icons.close, color: Colors.black, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasMultiplePopups)
            Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              children: List.generate(widget.popups.length, (index) {
                final selected = index == _index;
                return Semantics(
                  label:
                      thai
                          ? 'ประกาศ ${index + 1}'
                          : 'Announcement ${index + 1}',
                  selected: selected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _goTo(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SizedBox(
                        height: 32,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeOut,
                          width: selected ? 20 : 7,
                          alignment: Alignment.center,
                          child: Container(
                            height: 7,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color:
                                  selected
                                      ? AppColors.primary
                                      : AppColors.borderColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          SizedBox(
            width: 224,
            child: CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              side: const BorderSide(color: AppColors.primary, width: 2),
              activeColor: AppColors.primary,
              checkColor: Colors.black,
              title: Text(
                thai ? 'ไม่ต้องแสดงอีกในวันนี้' : 'Don’t show again today',
                style: const TextStyle(color: Colors.white),
              ),
              value: _hideToday,
              onChanged: (value) => _setHideToday(value ?? false),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainPopupDetail extends StatelessWidget {
  const _MainPopupDetail({required this.popup});

  final _MainPopup popup;

  @override
  Widget build(BuildContext context) {
    final labels = AppStrings.of(context);
    final image = popup.image;
    final date = popup.date;
    final title = popup.title(context);
    final description = popup.description(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundMain,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 72,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        title:
            title.isEmpty
                ? null
                : Tooltip(
                  message: title,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                if (image != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: _PopupImage(image: image),
                  ),
                if (image != null && (date != '-' || description.isNotEmpty))
                  const SizedBox(height: 16),
                if (date != '-' || description.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.borderColor),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (date != '-')
                          // Row(
                          //   children: [
                          //     const Icon(
                          //       Icons.calendar_today_outlined,
                          //       size: 16,
                          //       color: AppColors.textDark,
                          //     ),
                          //     const SizedBox(width: 8),
                          //     Flexible(
                          //       child: Text(
                          //         '${labels.dateposting} $date',
                          //         style: theme.textTheme.bodySmall?.copyWith(
                          //           color: AppColors.textDark,
                          //         ),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          // if (date != '-' && description.isNotEmpty)
                          //   const Padding(
                          //     padding: EdgeInsets.symmetric(vertical: 12),
                          //     child: Divider(
                          //       height: 1,
                          //       color: AppColors.borderColor,
                          //     ),
                          //   ),
                          if (description.isNotEmpty)
                            Html(
                              data: normalizeNewsHtml(description),
                              style: {
                                'body': Style(
                                  margin: Margins.zero,
                                  padding: HtmlPaddings.zero,
                                  color: AppColors.textDark,
                                  fontSize: FontSize(16),
                                  lineHeight: const LineHeight(1.6),
                                ),
                                'p': Style(margin: Margins.only(bottom: 12)),
                                'a': Style(
                                  color: AppColors.textDark,
                                  textDecoration: TextDecoration.underline,
                                ),
                              },
                              onLinkTap: (url, _, _) {
                                final uri = _webUri(url);
                                if (uri != null) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder:
                                          (_) => WebViewPage(
                                            url: uri.toString(),
                                            title: title,
                                          ),
                                    ),
                                  );
                                }
                              },
                            ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PopupImage extends StatelessWidget {
  const _PopupImage({required this.image});

  final Uri image;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        image.toString(),
        width: double.infinity,
        fit: BoxFit.contain,
        frameBuilder: (_, child, frame, _) {
          if (frame != null) return child;
          return const ColoredBox(
            color: Colors.white,
            child: SizedBox(
              height: 140,
              child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
            ),
          );
        },
        errorBuilder:
            (_, __, ___) => const ColoredBox(
              color: Colors.white,
              child: SizedBox(
                height: 100,
                child: Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textgrey,
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
