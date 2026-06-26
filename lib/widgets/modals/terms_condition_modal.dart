import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class TermsAndConditionsModal extends StatefulWidget {
  final VoidCallback onAgree;

  const TermsAndConditionsModal({Key? key, required this.onAgree})
    : super(key: key);

  @override
  State<TermsAndConditionsModal> createState() =>
      _TermsAndConditionsModalState();
}

class _TermsAndConditionsModalState extends State<TermsAndConditionsModal> {
  late ScrollController _scrollController;

  bool _hasScrolledToBottom = false;
  bool _isCheckboxChecked = false;
  bool _isProcessing = false;
  bool _isLoading = true;
  String _termsContent = '';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);

    _fetchTermsAndConditions();
  }

  Future<void> _fetchTermsAndConditions() async {
    try {
      final data = await ApiService.getTermsAndConditions();
      if (data != null && data['items'] != null && data['items'].isNotEmpty) {
        if (mounted) {
          setState(() {
            _termsContent = data['items'][0]['content'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkIfAlreadyAtBottom();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_hasScrolledToBottom) return;

    final currentPosition = _scrollController.position.pixels;
    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    const threshold = 50.0;

    if (currentPosition >= (maxScrollExtent - threshold)) {
      setState(() {
        _hasScrolledToBottom = true;
      });
    }
  }

  void _checkIfAlreadyAtBottom() {
    if (_scrollController.hasClients) {
      final maxScrollExtent = _scrollController.position.maxScrollExtent;

      if (maxScrollExtent <= 0) {
        setState(() {
          _hasScrolledToBottom = true;
        });
      }
    }
  }

  void _handleCheckboxChanged(bool? value) {
    if (!_hasScrolledToBottom) return;

    setState(() {
      _isCheckboxChecked = value ?? false;
    });

    HapticFeedback.selectionClick();
  }

  void _handleAgreeAndContinue() {
    if (!_isCheckboxChecked || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    widget.onAgree();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 1),
          Expanded(child: _buildScrollableContent()),
          const Divider(height: 1),
          _buildBottomActionBar(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Syarat & Ketentuan Travel Buddies',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _isProcessing ? null : () => Navigator.pop(context),
            color: Colors.black54,
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableContent() {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTermsContent(),
          if (!_hasScrolledToBottom) ...[
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey[400],
                    size: 32,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scroll untuk melanjutkan',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTermsContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_termsContent.isEmpty) {
      return const Text(
        'Gagal memuat Syarat dan Ketentuan.',
        style: TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
      );
    }

    return Html(
      data: _termsContent,
      style: {"body": Style(fontSize: FontSize(14), color: Colors.black87)},
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _isCheckboxChecked,
                  onChanged: _hasScrolledToBottom
                      ? _handleCheckboxChanged
                      : null,
                  activeColor: Colors.blue,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _hasScrolledToBottom
                        ? () => _handleCheckboxChanged(!_isCheckboxChecked)
                        : null,
                    child: Text(
                      'Saya telah membaca dan menyetujui Syarat & Ketentuan.',
                      style: TextStyle(
                        fontSize: 14,
                        color: _hasScrolledToBottom
                            ? Colors.black87
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isCheckboxChecked && !_isProcessing
                    ? _handleAgreeAndContinue
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                  disabledForegroundColor: Colors.grey[600],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: _isCheckboxChecked ? 2 : 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Setuju & Lanjutkan Pembayaran',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
