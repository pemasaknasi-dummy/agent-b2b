import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class InvoicePreviewPage extends StatefulWidget {
  final int bookingId;
  final String invoiceNumber;

  const InvoicePreviewPage({
    super.key,
    required this.bookingId,
    required this.invoiceNumber,
  });

  @override
  State<InvoicePreviewPage> createState() => _InvoicePreviewPageState();
}

class _InvoicePreviewPageState extends State<InvoicePreviewPage> {
  bool _isLoading = true;
  bool _hasError = false;
  String? _tempFilePath;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final Uint8List? bytes = await ApiService.getInvoicePdf(
        bookingId: widget.bookingId,
        invoiceNumber: widget.invoiceNumber,
      );

      if (bytes == null || bytes.isEmpty) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
        return;
      }

      //* Save to temp file
      final tempDir = await getTemporaryDirectory();
      final safeInvoiceNumber = widget.invoiceNumber.replaceAll(
        RegExp(r'[^a-zA-Z0-9\-]'),
        '_',
      );
      final file = File('${tempDir.path}/$safeInvoiceNumber.pdf');
      await file.writeAsBytes(bytes);

      if (!mounted) return;

      if (mounted) {
        setState(() {
          _tempFilePath = file.path;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading invoice PDF: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _shareInvoice() async {
    if (_tempFilePath == null) return;

    setState(() => _isSharing = true);

    try {
      final size = MediaQuery.of(context).size;
      await Share.shareXFiles(
        [XFile(_tempFilePath!, mimeType: 'application/pdf')],
        subject: 'Invoice ${widget.invoiceNumber}',
        text: 'Invoice pembayaran Travel Buddies - ${widget.invoiceNumber}',
        sharePositionOrigin: Rect.fromLTWH(0, 0, size.width, size.height / 2),
      );
    } catch (e) {
      debugPrint('Error sharing invoice: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membagikan invoice. Coba lagi.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              'Preview Invoice',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              widget.invoiceNumber,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          if (!_isLoading && !_hasError && _tempFilePath != null)
            _isSharing
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(
                      Icons.download_rounded,
                      color: Colors.black87,
                    ),
                    tooltip: 'Download / Bagikan',
                    onPressed: _shareInvoice,
                  ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFFE5E00).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFE5E00)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Memuat Invoice...',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Harap tunggu sebentar',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.description_outlined,
                  size: 40,
                  color: Colors.red.shade300,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Invoice Tidak Tersedia',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Invoice belum tersedia atau terjadi kesalahan saat memuat. Coba lagi beberapa saat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: _loadPdf,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFE5E00),
                  side: const BorderSide(color: Color(0xFFFE5E00)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_tempFilePath == null) {
      return const SizedBox.shrink();
    }

    return PDFView(
      filePath: _tempFilePath!,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      fitEachPage: true,
      fitPolicy: FitPolicy.WIDTH,
      backgroundColor: Colors.grey.shade100,
      onError: (error) {
        debugPrint(error.toString());
      },
      onPageError: (page, error) {
        debugPrint('$page: ${error.toString()}');
      },
    );
  }
}
