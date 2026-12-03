import 'package:dsd/blank_page/textfield.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';

String scheduleSite(Map<String, dynamic> item) {
  final site = item['site'];
  return site is String ? site.trim() : '';
}

class ScheduleSiteFilter extends StatefulWidget {
  const ScheduleSiteFilter({
    super.key,
    required this.rows,
    required this.builder,
  });

  final List<Map<String, dynamic>> rows;
  final Widget Function(BuildContext, List<Map<String, dynamic>>) builder;

  @override
  State<ScheduleSiteFilter> createState() => _ScheduleSiteFilterState();
}

class _ScheduleSiteFilterState extends State<ScheduleSiteFilter> {
  String _site = '';
  List<String> _sites = [];

  @override
  void initState() {
    super.initState();
    _updateSites();
  }

  @override
  void didUpdateWidget(covariant ScheduleSiteFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rows != widget.rows) _updateSites();
  }

  void _updateSites() {
    _sites =
        widget.rows
            .map(scheduleSite)
            .where((site) => site.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    if (!_sites.contains(_site)) _site = '';
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final options = ['', ..._sites];
    final enabled = _sites.isNotEmpty;
    final items =
        _site.isEmpty
            ? widget.rows
            : widget.rows.where((row) => scheduleSite(row) == _site).toList();

    String labelFor(String site) =>
        site.isEmpty ? language.allOrganizations : site;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          language.organization,
          style: const TextStyle(
            fontFamily: 'Kanit',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return MenuAnchor(
              alignmentOffset: const Offset(0, 6),
              crossAxisUnconstrained: false,
              style: MenuStyle(
                alignment: AlignmentDirectional.bottomStart,
                minimumSize: WidgetStatePropertyAll(Size(width, 0)),
                maximumSize: WidgetStatePropertyAll(Size(width, 320)),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                surfaceTintColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 4),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              menuChildren: [
                for (final site in options)
                  MenuItemButton(
                    style: const ButtonStyle(
                      minimumSize: WidgetStatePropertyAll(Size(0, 52)),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    trailingIcon:
                        site == _site
                            ? const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: AppColors.primarysecond,
                            )
                            : null,
                    onPressed: () => setState(() => _site = site),
                    child: Text(
                      labelFor(site),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appTextFieldStyle,
                    ),
                  ),
              ],
              builder:
                  (context, controller, _) => Semantics(
                    button: true,
                    enabled: enabled,
                    expanded: enabled ? controller.isOpen : null,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap:
                          !enabled
                              ? null
                              : () {
                                if (controller.isOpen) {
                                  controller.close();
                                } else {
                                  controller.open();
                                }
                              },
                      child: InputDecorator(
                        isFocused: controller.isOpen,
                        decoration: appTextFieldDecoration(),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                labelFor(_site),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: appTextFieldStyle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: AppColors.textgrey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            );
          },
        ),
        const SizedBox(height: 12),
        Expanded(child: widget.builder(context, items)),
      ],
    );
  }
}
