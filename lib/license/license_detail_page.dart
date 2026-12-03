import 'package:background_downloader/background_downloader.dart';
import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/blank_page/dialog_fail.dart';
import 'package:dsd/blank_page/format.dart';
import 'package:dsd/blank_page/gallery_viewer.dart';
import 'package:dsd/license/certificate_data.dart';
import 'package:dsd/shared/api_provider.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class LicenseDetailPage extends StatefulWidget {
  final Map<String, dynamic> license;
  final String title;
  final Future<dynamic> Function(String, Map<String, dynamic>)? request;

  const LicenseDetailPage({
    super.key,
    required this.license,
    required this.title,
    this.request,
  });

  @override
  State<LicenseDetailPage> createState() => _LicenseDetailPageState();
}

class _LicenseDetailPageState extends State<LicenseDetailPage> {
  late Future<Map<String, dynamic>?> _document;
  bool _isDownloading = false;
  bool _previewFailed = false;

  String? get _type => certificateText(widget.license['typeOfTrain']);

  @override
  void initState() {
    super.initState();
    _document = _loadDocument();
  }

  Future<Map<String, dynamic>?> _loadDocument() async {
    final fallback =
        certificatePdfUrl(widget.license) == null ? null : widget.license;

    const apis = {
      '1': getCretTraining,
      '2': getCretTesting,
      '3': getCretEvaluations,
    };
    final api = apis[_type];
    final idField = certificateIdFields[_type];
    final certificateNo = certificateText(widget.license['certificateNo']);
    final recordId = certificateText(widget.license[idField]);
    if (api == null || (certificateNo == null && recordId == null)) {
      return fallback;
    }

    const storage = FlutterSecureStorage();
    final idcard = certificateText(await storage.read(key: 'idcard'));
    if (idcard == null) return fallback;

    try {
      final rows = certificateRows(
        await (widget.request ?? postDio)(api, {'idcard': idcard}).timeout(
          const Duration(seconds: 15),
        ),
      );
      for (final row in rows) {
        final rowId = certificateText(row[idField]);
        final matches =
            recordId != null && rowId != null
                ? recordId == rowId
                : certificateNo != null &&
                    certificateText(row['certificateNo']) == certificateNo;
        if (matches && certificatePdfUrl(row) != null) return row;
      }
    } catch (_) {
      if (fallback == null) rethrow;
    }
    return fallback;
  }

  Future<void> _downloadPdf(String url, Map<String, dynamic>? document) async {
    if (_isDownloading) return;
    final idField = certificateIdFields[_type];
    final name =
        certificateText(document?[idField]) ??
        certificateText(widget.license['certificateNo']) ??
        'certificate';
    final filename = name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final safeFilename =
        filename.toLowerCase().endsWith('.pdf') ? filename : '$filename.pdf';

    setState(() => _isDownloading = true);
    try {
      final result = await FileDownloader().download(
        DownloadTask(
          url: url,
          filename: safeFilename,
          baseDirectory: BaseDirectory.applicationDocuments,
        ),
      );
      if (result.status != TaskStatus.complete) {
        throw StateError('Download failed');
      }
      final directory = await getApplicationDocumentsDirectory();
      if (mounted) {
        await SharePlus.instance.share(
          ShareParams(files: [XFile('${directory.path}/$safeFilename')]),
        );
      }
    } catch (_) {
      if (!mounted) return;
      final language = AppStrings.of(context);
      showDialogFail(
        context,
        title: language.failed,
        description: language.loaddata,
        onConfirm: () => Navigator.pop(context),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final thai = Localizations.localeOf(context).languageCode == 'th';
    return Scaffold(
      appBar: appBar(
        title: widget.title,
        rightBtn: false,
        backAction: () => Navigator.pop(context, false),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _document,
        builder: (context, snapshot) {
          final path = certificatePdfUrl(snapshot.data);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (snapshot.connectionState == ConnectionState.waiting)
                const SizedBox(
                  height: 180,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError || _previewFailed)
                _buildFileMessage(
                  thai
                      ? 'เปิดไฟล์ใบรับรองไม่สำเร็จ'
                      : 'Unable to open the certificate file',
                  language.licensePdfUnavailableDescription,
                  retryLabel: language.calendarRetry,
                )
              else if (path == null)
                _buildFileMessage(
                  language.licensePdfUnavailable,
                  language.licensePdfUnavailableDescription,
                )
              else
                Center(child: _buildPdfCard(path)),
              const SizedBox(height: 20),
              _buildDetailCard(
                language,
                path:
                    snapshot.connectionState == ConnectionState.done
                        ? path
                        : null,
                document: snapshot.data,
                downloadLabel:
                    thai ? 'ดาวน์โหลดเอกสาร' : 'Download certificate',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFileMessage(
    String title,
    String description, {
    String? retryLabel,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.description_outlined,
            size: 40,
            color: AppColors.primarysecond,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDark),
          ),
          if (retryLabel != null)
            TextButton(
              onPressed: () {
                final document = _loadDocument();
                setState(() {
                  _document = document;
                  _previewFailed = false;
                });
              },
              child: Text(retryLabel),
            ),
        ],
      ),
    );
  }

  Widget _buildPdfCard(String path) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.4,
      width: MediaQuery.sizeOf(context).width * 0.6,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: SfPdfViewer.network(
                path,
                onDocumentLoadFailed: (_) {
                  if (mounted) setState(() => _previewFailed = true);
                },
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => PdfViewerDialog.open(context, pdfUrl: path),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(
    AppStrings language, {
    required String? path,
    required Map<String, dynamic>? document,
    required String downloadLabel,
  }) {
    final course = certificateText(widget.license['course']);
    final site = certificateText(widget.license['site']);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _detailRow(
            language.cardholdernumber,
            certificateText(widget.license['personalId']) ?? '—',
          ),
          const Divider(color: AppColors.backgroundMain),
          _detailRow(course ?? language.licenseUntitledCourse, site ?? '—'),
          const Divider(color: AppColors.backgroundMain),
          _detailRow(
            language.dateIssue,
            formatDate(certificateText(widget.license['certificateDate'])),
          ),
          const Divider(color: AppColors.backgroundMain),
          _detailRow(
            language.licenseExpiryDate,
            formatDate(certificateText(widget.license['cerExpire'])),
          ),
          if (path != null && !_previewFailed) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed:
                  _isDownloading ? null : () => _downloadPdf(path, document),
              icon:
                  _isDownloading
                      ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.download_rounded),
              label: Text(downloadLabel),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }
}
