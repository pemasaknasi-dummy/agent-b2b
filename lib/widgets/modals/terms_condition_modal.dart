import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsAndConditionsModal extends StatefulWidget {
  final VoidCallback onAgree;

  const TermsAndConditionsModal({
    Key? key,
    required this.onAgree,
  }) : super(key: key);

  @override
  State<TermsAndConditionsModal> createState() =>
      _TermsAndConditionsModalState();
}

class _TermsAndConditionsModalState extends State<TermsAndConditionsModal> {
  late ScrollController _scrollController;
  
  bool _hasScrolledToBottom = false;
  bool _isCheckboxChecked = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfAlreadyAtBottom();
    });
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
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 1),
          Expanded(
            child: _buildScrollableContent(),
          ),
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dengan melakukan pemesanan atau pembayaran, Anda dianggap telah membaca, memahami, dan menyetujui syarat & ketentuan yang tercantum.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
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
    return const Text(
      '''A. Pembayaran dan Pembatalan

1. Permintaan reschedule oleh Peserta atas perubahan jadwal keberangkatan tidak mengembalikan pembayaran yang telah dilakukan.

2. Jika terjadi Force Majeure, pembayaran tidak dapat dikembalikan, namun Peserta berhak melakukan reschedule ke jadwal lain yang tersedia.

3. Apabila trip dibatalkan oleh pihak Travel Buddies karena kuota tidak mencukupi, Peserta berhak memilih antara pengembalian dana 100% atau reschedule ke jadwal berikutnya.

B. Pelaksanaan

1. Travel Buddies tidak bertanggung jawab atas kehilangan, kerusakan, atau kerugian terhadap barang pribadi Peserta selama perjalanan.

2. Travel Buddies tidak bertanggung jawab atas keterlambatan atau pembatalan jadwal transportasi umum yang menyebabkan keterlambatan atau ketidakhadiran Peserta.

3. Perubahan atau pengurangan program perjalanan akibat kondisi yang tidak memungkinkan (Force Majeure) dapat terjadi; jika demikian, tidak ada pengembalian dana (refund).

4. Travel Buddies tidak bertanggung jawab secara langsung atas penyakit, cedera, atau kecelakaan yang dialami Peserta selama kegiatan trip berlangsung. Namun demikian, setiap Peserta telah mendapatkan perlindungan asuransi perjalanan yang termasuk dalam paket trip, sesuai dengan ketentuan dan cakupan yang berlaku pada polis asuransi tersebut.

5. Program trip ini direkomendasikan bagi wisatawan mandiri dengan rentang usia 17–45 tahun. Peserta di luar rentang usia tersebut tetap dapat mengikuti trip dengan pendampingan orang tua, wali, atau pendamping yang bertanggung jawab.

6. Harga trip berlaku untuk Warga Negara Indonesia (WNI). Penyesuaian harga dapat dikenakan untuk Warga Negara Asing (WNA).

7. Peserta dilarang membawa benda tajam, minuman beralkohol, obat-obatan terlarang, atau hewan peliharaan. Pelanggaran dapat berakibat pada pengeluaran peserta dari grup tanpa pengembalian dana.

8. Perubahan kondisi atau fasilitas (akomodasi, transportasi, dll.) dapat terjadi selama perjalanan. Peserta wajib mematuhi penyesuaian yang diberlakukan.

9. Peserta yang terlambat hadir dari waktu yang telah ditetapkan dan yang telah diberi toleransi akan ditinggalkan tanpa penggantian dana.

10. Peserta wajib menjaga kebersihan lingkungan selama kegiatan berlangsung.

Force Majeure

Force Majeure adalah kejadian di luar kemampuan manusia dan tidak dapat dihindarkan yang menyebabkan kegiatan tidak dapat dilaksanakan sebagaimana mestinya. Contoh: bencana alam, wabah penyakit, kerusuhan, kebijakan pemerintah, kondisi cuaca ekstrem, penutupan akses transportasi, dan keadaan darurat lainnya.

Persetujuan Peserta

Dengan melakukan pembayaran uang muka (DP) maupun pelunasan, Peserta dianggap telah membaca, memahami, dan menyetujui seluruh Syarat & Ketentuan Travel Buddies yang tercantum di halaman ini. Versi dokumen: 1.0 — Terakhir diperbarui: 16 Oktober 2025. Jika Anda memiliki pertanyaan terkait syarat & ketentuan ini, silakan hubungi tim Travel Buddies melalui:
+6282258401785''',
      style: TextStyle(
        fontSize: 14,
        height: 1.6,
        color: Colors.black87,
      ),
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
                  onChanged: _hasScrolledToBottom ? _handleCheckboxChanged : null,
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
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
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