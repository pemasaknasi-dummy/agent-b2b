// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/helpers/formatter.dart';
import 'package:travel_buddies_apps/pages/private_order_summary.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

class PrivateAddParticipant extends StatefulWidget {
  final int bookingId;
  final int? tripId;
  final int? destinationId;
  final List<Map<String, dynamic>> meetingPoints;
  final String? tripImage;
  final String? tripDate;
  final String? tripTitle;
  final String? tripSubtitle;
  final int pricePerPax;

  const PrivateAddParticipant({
    super.key,
    required this.bookingId,
    this.tripId,
    this.destinationId,
    required this.meetingPoints,
    this.tripImage,
    this.tripDate,
    this.tripTitle,
    this.tripSubtitle,
    this.pricePerPax = 0,
  });

  @override
  State<PrivateAddParticipant> createState() => _PrivateAddParticipantState();
}

class _PrivateAddParticipantState extends State<PrivateAddParticipant> {
  int _count = 1;
  // null = belum diisi, Map = sudah diisi
  late List<Map<String, dynamic>?> _participants;
  bool _isSubmitting = false;

  int _totalDiffAmount = 0;
  bool _isLoadingSummaryPrice = false;

  @override
  void initState() {
    super.initState();
    _participants = [null];
    _fetchSummaryPrice();
  }

  Future<void> _fetchSummaryPrice() async {
    setState(() {
      _isLoadingSummaryPrice = true;
    });

    final summary = await ApiService.getAddParticipantsSummaryPrice(
      widget.bookingId,
      {
        "addedSlots": _count,
        "participants": List.generate(_count, (_) => {}),
        "additional": [],
      },
    );

    if (mounted) {
      setState(() {
        _isLoadingSummaryPrice = false;
        if (summary != null && summary['totalDiffAmount'] != null) {
          _totalDiffAmount = (summary['totalDiffAmount'] as num).toInt();
        } else {
          // Fallback if API fails
          _totalDiffAmount = widget.pricePerPax * _count;
        }
      });
    }
  }

  void _increment() {
    setState(() {
      _count++;
      _participants.add(null);
    });
    _fetchSummaryPrice();
  }

  void _decrement() {
    if (_count <= 1) return;
    setState(() {
      _count--;
      _participants.removeLast();
    });
    _fetchSummaryPrice();
  }

  bool get _allFilled => _participants.every((p) => p != null);

  String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> _openParticipantForm(int index) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ParticipantFormSheet(
        meetingPoints: widget.meetingPoints,
        initialData: _participants[index],
        participantNumber: index + 1,
      ),
    );
    if (result != null) {
      setState(() => _participants[index] = result);
    }
  }

  void _submit() {
    if (!_allFilled) return;

    final List<Map<String, dynamic>> finalParticipants = [];
    for (final p in _participants) {
      if (p == null) continue;

      String meetingPointStr = "-";
      final mpId = p['meetingPointId'];
      if (mpId != null) {
        final mp = widget.meetingPoints.firstWhere(
          (m) => (m['id'] as num?)?.toInt() == mpId,
          orElse: () => <String, dynamic>{},
        );
        if (mp.isNotEmpty) {
          final loc = mp['location']?.toString() ?? '';
          final time = mp['time']?.toString() ?? '';
          meetingPointStr = time.isNotEmpty ? '$time WIB - $loc' : loc;
        }
      }

      finalParticipants.add({
        'name': p['name'],
        'noKtp': p['noKtp'],
        'dateOfBirth': p['dateOfBirth'],
        'phone': p['phone'],
        'email': p['email'],
        'gender': p['gender'],
        'meetingPointId': mpId,
        'meetingPoint': meetingPointStr,
        'customerType': 'ADULT',
      });
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrivateOrderSummary(
          bookingId: widget.bookingId,
          tripId: widget.tripId,
          destinationId: widget.destinationId,
          participants: finalParticipants,
          tripImage: widget.tripImage,
          tripDate: _formatDate(widget.tripDate),
          tripTitle: widget.tripTitle,
          tripSubtitle: widget.tripSubtitle,
          pricePerPax: widget.pricePerPax,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = _totalDiffAmount;
    final formattedDate = _formatDate(widget.tripDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Tambah Peserta',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Trip Info Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Trip image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: widget.tripImage != null
                              ? Image.network(
                                  widget.tripImage!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _imagePlaceholder(),
                                )
                              : _imagePlaceholder(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (formattedDate.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        formattedDate,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              if (formattedDate.isNotEmpty)
                                const SizedBox(height: 6),
                              if (widget.tripTitle != null)
                                Text(
                                  widget.tripTitle!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF555555),
                                  ),
                                ),
                              if (widget.tripSubtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  widget.tripSubtitle!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  //* Jumlah Peserta
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Jumlah Peserta',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        // Minus button
                        _CounterButton(
                          label: '-',
                          enabled: _count > 1,
                          onTap: _decrement,
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 48,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_count',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Plus button
                        _CounterButton(
                          label: '+',
                          enabled: true,
                          onTap: _increment,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  //* Data Peserta
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Data Peserta',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(_count, (i) {
                          final p = _participants[i];
                          final isFilled = p != null;
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i < _count - 1 ? 10 : 0,
                            ),
                            child: GestureDetector(
                              onTap: () => _openParticipantForm(i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (isFilled) ...[
                                      // Person icon
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE9EFF6),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          size: 22,
                                          color: Color(0xFF1B75BC),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Name
                                      Expanded(
                                        child: Text(
                                          p['name'] ?? '-',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Ubah Data button
                                      Container(
                                        width: 75,
                                        height: 35,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Text(
                                          'Ubah Data',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF1B75BC),
                                          ),
                                        ),
                                      ),
                                    ] else ...[
                                      // Empty state
                                      Expanded(
                                        child: Text(
                                          'Masukkan data peserta ${i + 1}',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.add_circle,
                                        color: const Color(0xFF1B75BC),
                                        size: 25,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Fixed Bottom Bar
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Total harga
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Total Harga',
                      style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
                    ),
                    const SizedBox(height: 2),
                    _isLoadingSummaryPrice
                        ? const Padding(
                            padding: EdgeInsets.only(top: 2.0),
                            child: SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: widget.pricePerPax > 0
                                      ? Formatter.formatPrice(totalPrice)
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
                const SizedBox(width: 16),

                //* Selanjutnya button
                SizedBox(
                  width: 160,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _allFilled && !_isSubmitting ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      disabledBackgroundColor: const Color(0xFFBBBBBB),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Selanjutnya',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.image_outlined, color: Colors.grey, size: 32),
    );
  }
}

// Counter Button

class _CounterButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _CounterButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFE8F4FF) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: enabled ? Colors.black : const Color(0xFFBBBBBB),
          ),
        ),
      ),
    );
  }
}

//* Participant Form Bottom Sheet

class _ParticipantFormSheet extends StatefulWidget {
  final List<Map<String, dynamic>> meetingPoints;
  final Map<String, dynamic>? initialData;
  final int participantNumber;

  const _ParticipantFormSheet({
    required this.meetingPoints,
    this.initialData,
    required this.participantNumber,
  });

  @override
  State<_ParticipantFormSheet> createState() => _ParticipantFormSheetState();
}

class _ParticipantFormSheetState extends State<_ParticipantFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ktpCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _dobCtrl;

  final _nameFocus = FocusNode();
  final _ktpFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();

  String? _gender;
  int? _meetingPointId;
  String? _selectedDateIso;

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    _nameCtrl = TextEditingController(text: d?['name'] ?? '');
    _ktpCtrl = TextEditingController(text: d?['noKtp'] ?? '');
    _phoneCtrl = TextEditingController(text: d?['phone'] ?? '');
    _emailCtrl = TextEditingController(text: d?['email'] ?? '');
    _dobCtrl = TextEditingController(text: d?['dobDisplay'] ?? '');
    _gender = d?['gender'];
    _meetingPointId = d?['meetingPointId'];
    _selectedDateIso = d?['dateOfBirth'];

    _nameCtrl.addListener(_rebuild);
    _ktpCtrl.addListener(_rebuild);
    _phoneCtrl.addListener(_rebuild);
    _emailCtrl.addListener(_rebuild);
    _dobCtrl.addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ktpCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _dobCtrl.dispose();
    _nameFocus.dispose();
    _ktpFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  bool _isValidEmail(String e) =>
      RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(e);

  bool _isValidPhone(String p) => RegExp(r'^\d{10,13}$').hasMatch(p);

  bool _isValidKtp(String k) =>
      RegExp(r'^([a-zA-Z0-9]{8,9}|[a-zA-Z0-9]{16})$').hasMatch(k);

  bool get _isFormValid =>
      _nameCtrl.text.isNotEmpty &&
      _isValidKtp(_ktpCtrl.text) &&
      _dobCtrl.text.isNotEmpty &&
      _isValidPhone(_phoneCtrl.text) &&
      _isValidEmail(_emailCtrl.text) &&
      _gender != null &&
      (widget.meetingPoints.isEmpty || _meetingPointId != null);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Colors.blue,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
        _selectedDateIso = picked.toIso8601String().split('T').first;
      });
    }
  }

  InputDecoration _dec({
    required String hint,
    Widget? prefixIcon,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)),
      errorText: errorText,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD0D0D0)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  String? get _selectedMeetingLabel {
    if (_meetingPointId == null) return null;
    final mp = widget.meetingPoints.firstWhere(
      (m) => (m['id'] as num?)?.toInt() == _meetingPointId,
      orElse: () => {},
    );
    if (mp.isEmpty) return null;
    final loc = mp['location']?.toString() ?? '';
    final time = mp['time']?.toString() ?? '';
    return time.isNotEmpty ? '$time WIB - $loc' : loc;
  }

  @override
  Widget build(BuildContext context) {
    final isInvalidKtp =
        _ktpCtrl.text.isNotEmpty && !_isValidKtp(_ktpCtrl.text);
    final isInvalidPhone =
        _phoneCtrl.text.isNotEmpty && !_isValidPhone(_phoneCtrl.text);
    final isInvalidEmail =
        _emailCtrl.text.isNotEmpty && !_isValidEmail(_emailCtrl.text);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle + Header
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Data Peserta',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 32), // balance
              ],
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey.shade200),

          // Scrollable Form
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: Color(0xFF998000),
                          size: 25,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Data pribadimu dienkripsi dan hanya digunakan untuk keperluan pemesanan tiket, manifest perjalanan, dan asuransi',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF998000),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nama Lengkap
                  TextField(
                    controller: _nameCtrl,
                    focusNode: _nameFocus,
                    textCapitalization: TextCapitalization.words,
                    decoration: _dec(hint: 'Nama Lengkap'),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pastikan sesuai dengan KTP',
                    style: TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  // Nomor KTP
                  TextField(
                    controller: _ktpCtrl,
                    focusNode: _ktpFocus,
                    keyboardType: TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                      LengthLimitingTextInputFormatter(16),
                    ],
                    decoration: _dec(
                      hint: 'Nomor KTP/KIA/Passpor',
                      errorText: isInvalidKtp ? 'Nomor tidak valid' : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Diperuntukkan bagi keperluan pihak asuransi perjalanan.',
                    style: TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  // Tanggal Lahir
                  GestureDetector(
                    onTap: _pickDate,
                    child: AbsorbPointer(
                      child: TextField(
                        controller: _dobCtrl,
                        readOnly: true,
                        decoration: _dec(
                          hint: 'Tanggal Lahir',
                          prefixIcon: const Icon(
                            Icons.calendar_month_outlined,
                            size: 20,
                            color: Color(0xFFAAAAAA),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Jenis Kelamin
                  _buildPickerField(
                    value: _gender == null
                        ? null
                        : _gender == 'Male'
                        ? 'Laki-laki'
                        : 'Perempuan',
                    hint: 'Jenis Kelamin',
                    onTap: () async {
                      final result =
                          await _showOptionsSheet(context, 'Jenis Kelamin', [
                            _OptionItem('Laki-laki', 'Male'),
                            _OptionItem('Perempuan', 'Female'),
                          ]);
                      if (result != null) {
                        setState(() => _gender = result);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Nomor Handphone
                  TextField(
                    controller: _phoneCtrl,
                    focusNode: _phoneFocus,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    decoration: _dec(
                      hint: 'Nomor Handphone',
                      errorText: isInvalidPhone
                          ? 'Nomor tidak valid (10-13 digit)'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Alamat Email
                  TextField(
                    controller: _emailCtrl,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _dec(
                      hint: 'Alamat Email',
                      errorText: isInvalidEmail
                          ? 'Format email tidak valid'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Meeting Point
                  if (widget.meetingPoints.isNotEmpty) ...[
                    _buildPickerField(
                      value: _selectedMeetingLabel,
                      hint: 'Meeting Point',
                      onTap: () async {
                        final result = await _showMeetingPointSheet(context);
                        if (result != null) {
                          setState(() => _meetingPointId = result);
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Biar gampang, meeting point bisa disesuaikan sama lokasi peserta yang paling dekat.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF888888)),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Tambahkan button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isFormValid ? _save : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        disabledBackgroundColor: const Color(0xFF9E9E9E),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Tambahkan',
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
          ),
          const SizedBox(height: 35),
        ],
      ),
    );
  }

  void _save() {
    Navigator.pop(context, {
      'name': _nameCtrl.text,
      'noKtp': _ktpCtrl.text,
      'dateOfBirth': _selectedDateIso ?? _dobCtrl.text,
      'dobDisplay': _dobCtrl.text,
      'phone': _phoneCtrl.text,
      'email': _emailCtrl.text,
      'gender': _gender,
      'meetingPointId': _meetingPointId,
    });
  }

  Widget _buildPickerField({
    required String hint,
    required VoidCallback onTap,
    String? value,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value ?? hint,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: value == null
                      ? const Color(0xFFAAAAAA)
                      : Colors.black87,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFFAAAAAA),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showOptionsSheet(
    BuildContext context,
    String title,
    List<_OptionItem> options,
  ) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...options.map(
              (opt) => ListTile(
                title: Text(opt.label),
                onTap: () => Navigator.pop(context, opt.value),
                trailing: (_gender == opt.value)
                    ? const Icon(Icons.check, color: Colors.blue)
                    : null,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<int?> _showMeetingPointSheet(BuildContext context) {
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Meeting Point',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: widget.meetingPoints.length,
                itemBuilder: (_, i) {
                  final mp = widget.meetingPoints[i];
                  final id = (mp['id'] as num?)?.toInt() ?? 0;
                  final loc = mp['location']?.toString() ?? '';
                  final time = mp['time']?.toString() ?? '';
                  final label = time.isNotEmpty ? '$time WIB - $loc' : loc;
                  return ListTile(
                    title: Text(label, style: const TextStyle(fontSize: 13)),
                    onTap: () => Navigator.pop(context, id),
                    trailing: _meetingPointId == id
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//* Helper

class _OptionItem {
  final String label;
  final String value;
  const _OptionItem(this.label, this.value);
}
