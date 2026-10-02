import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/voice_parser.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/ocr_service.dart';
import '../services/struk_parser.dart';

class AddScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  final Map<String, dynamic>? existingTransaction;
  final bool autoStartVoice; // ⬅️ BARU

  const AddScreen({
    super.key,
    this.onSaved,
    this.existingTransaction,
    this.autoStartVoice = false, // ⬅️ BARU
  });

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();

  // ═══ STATE BARU UNTUK VOICE ═══
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  String _liveVoiceText = '';
  final ValueNotifier<String> _voiceNotifier = ValueNotifier<String>('');

  // ═══ SCAN STRUK STATE ═══ (BARU)
  final ImagePicker _picker = ImagePicker();
  bool _isScanning = false;

  bool _isIncome = false;
  String? _selectedCategory;
  String? _selectedEmoji;
  String? _selectedWallet = 'Cash';
  DateTime _selectedDate = DateTime.now();

  bool get _isEditMode => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    _initSpeech(); // ⬅️ INIT VOICE

    // Auto-start voice kalau dipanggil dari tombol Home
    if (widget.autoStartVoice) {
      // Delay dikit biar speech init selesai dulu
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted && _speechAvailable) {
          _toggleVoiceInput();
        }
      });
    }

    if (_isEditMode) {
      final t = widget.existingTransaction!;
      _amountController.text = (t['amount'] as num).toInt().toString();
      _titleController.text = t['title'] ?? '';
      _isIncome = t['isIncome'] ?? false;
      _selectedCategory = t['category'];
      _selectedEmoji = t['emoji'];
      _selectedWallet = t['wallet'] ?? 'Cash';
      _selectedDate = DateTime.parse(t['date']);
    }
  }

  // ═══ INIT SPEECH ═══
  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          print('[VOICE] Status: $status');
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (error) {
          print(
              '[VOICE] Error: ${error.errorMsg}, permanent: ${error.permanent}');
          if (mounted) {
            setState(() => _isListening = false);

            // Kalau error_no_match, jangan tampilkan error ke user
            if (error.errorMsg == 'error_no_match') {
              _showSnackbar('🎤 Suara tidak terdeteksi. Coba lagi ya!',
                  AppColors.warning);
            } else if (error.errorMsg == 'error_speech_timeout') {
              _showSnackbar(
                  '⏱️ Tidak ada suara. Bicara lebih keras?', AppColors.warning);
            } else if (error.errorMsg.contains('permission')) {
              _showSnackbar('⚠️ Izin mikrofon ditolak', AppColors.danger);
            } else {
              _showSnackbar('❌ Error: ${error.errorMsg}', AppColors.danger);
            }
          }
        },
      );
      if (mounted) {
        setState(() => _speechAvailable = available);
      }
    } catch (e) {
      print('[VOICE] Init error: $e');
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _speech.stop(); // ⬅️ STOP SPEECH
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isIncome ? Categories.income : Categories.expense;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(_isEditMode ? '✏️ Edit Transaksi' : 'Catat Transaksi'),
        backgroundColor: AppColors.bg,
        leading: _isEditMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          // ⬇️ TOMBOL SCAN STRUK (BARU)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              icon: Icon(
                _isScanning
                    ? Icons.hourglass_top
                    : Icons.document_scanner_outlined,
                color: _isScanning ? AppColors.warning : AppColors.primary,
                size: 26,
              ),
              tooltip: 'Scan struk',
              onPressed: _isScanning ? null : _showScanOptions,
            ),
          ),
          // ⬇️ TOMBOL VOICE
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(
                _isListening ? Icons.stop_circle : Icons.mic,
                color: _isListening ? AppColors.danger : AppColors.primary,
                size: 28,
              ),
              tooltip: 'Bicara untuk isi form',
              onPressed: _speechAvailable ? _toggleVoiceInput : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.bgSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                      child: _buildToggleBtn('Pengeluaran', !_isIncome, false)),
                  Expanded(
                      child: _buildToggleBtn('Pemasukan', _isIncome, true)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tanggal
            Text('Tanggal', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            _buildDateSelector(context),
            const SizedBox(height: 20),

            // Nominal
            Text('Nominal', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text('Rp',
                      style:
                          AppTextStyles.heading2.copyWith(color: Colors.white)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: AppTextStyles.heading2.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: '0',
                        hintStyle: AppTextStyles.heading2.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Keterangan
            Text('Keterangan', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Makan siang, boba, dll',
                filled: true,
                fillColor: AppColors.bgCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Kategori
            Text('Kategori', style: AppTextStyles.bodyBold),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  categories.map((cat) => _buildCategoryChip(cat)).toList(),
            ),
            const SizedBox(height: 24),

            // Wallet
            Text('Dompet', style: AppTextStyles.bodyBold),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  Categories.wallets.map((w) => _buildWalletChip(w)).toList(),
            ),
            const SizedBox(height: 32),

            // Save
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpanTransaksi,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(
                  _isEditMode ? 'Update Transaksi 🔄' : 'Simpan Transaksi 💾',
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    final today = DateTime.now();
    final isToday = _isSameDay(_selectedDate, today);
    final isYesterday =
        _isSameDay(_selectedDate, today.subtract(const Duration(days: 1)));
    final isTomorrow =
        _isSameDay(_selectedDate, today.add(const Duration(days: 1)));
    final isPast =
        _selectedDate.isBefore(DateTime(today.year, today.month, today.day));
    final isFuture = _selectedDate
        .isAfter(DateTime(today.year, today.month, today.day, 23, 59, 59));

    String label;
    Color bgColor;
    Color textColor;
    IconData icon;

    if (isToday) {
      label =
          'Hari Ini, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.primaryLight;
      textColor = AppColors.primaryDark;
      icon = Icons.today;
    } else if (isYesterday) {
      label =
          'Kemarin, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else if (isTomorrow) {
      label =
          'Besok, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.mint.withOpacity(0.3);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.schedule;
    } else if (isPast) {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = AppColors.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = AppColors.mint.withOpacity(0.3);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.event;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: _buildQuickDateBtn('Hari Ini', Icons.today, isToday,
                    () => setState(() => _selectedDate = DateTime.now()))),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Kemarin',
                    Icons.history,
                    isYesterday,
                    () => setState(() => _selectedDate =
                        DateTime.now().subtract(const Duration(days: 1))))),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Besok',
                    Icons.schedule,
                    isTomorrow,
                    () => setState(() => _selectedDate =
                        DateTime.now().add(const Duration(days: 1))))),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: textColor.withOpacity(0.3), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(icon, color: textColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: AppTextStyles.bodyBold
                              .copyWith(color: textColor)),
                      const SizedBox(height: 2),
                      Text('Tap untuk ganti tanggal',
                          style: AppTextStyles.caption
                              .copyWith(color: textColor.withOpacity(0.7))),
                    ],
                  ),
                ),
                Icon(Icons.edit_calendar, color: textColor, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickDateBtn(
      String label, IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.primaryDark : AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: active ? Colors.white : AppColors.primaryDark, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: AppTextStyles.caption.copyWith(
                  color: active ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: const Locale('id', 'ID'),
    );

    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
          now.second,
        );
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildToggleBtn(String label, bool active, bool isIncome) {
    return GestureDetector(
      onTap: () => setState(() {
        _isIncome = isIncome;
        _selectedCategory = null;
        _selectedEmoji = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyBold.copyWith(
              color: active ? Colors.white : AppColors.textMedium,
            )),
      ),
    );
  }

  Widget _buildCategoryChip(Map<String, dynamic> cat) {
    final selected = _selectedCategory == cat['name'];
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = cat['name'];
        _selectedEmoji = cat['emoji'];
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cat['emoji'], style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(cat['name'],
                style: AppTextStyles.bodyBold.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletChip(Map<String, dynamic> w) {
    final selected = _selectedWallet == w['name'];
    return GestureDetector(
      onTap: () => setState(() => _selectedWallet = w['name']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.bgSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w['emoji'], style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(w['name'],
                style: AppTextStyles.body.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _simpanTransaksi() async {
    final amountText = _amountController.text.trim();
    final title = _titleController.text.trim();

    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showSnackbar('⚠️ Nominal harus diisi dengan angka', AppColors.danger);
      return;
    }
    if (title.isEmpty) {
      _showSnackbar('⚠️ Keterangan harus diisi', AppColors.danger);
      return;
    }
    if (_selectedCategory == null) {
      _showSnackbar('⚠️ Pilih kategori dulu', AppColors.danger);
      return;
    }

    // Konfirmasi kalau bukan hari ini (hanya untuk mode tambah baru)
    if (!_isEditMode) {
      final today = DateTime.now();
      final isToday = _isSameDay(_selectedDate, today);

      if (!isToday) {
        final konfirmasi = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(_selectedDate.isBefore(today)
                ? '⏪ Catat Backdate?'
                : '⏩ Catat Masa Depan?'),
            content: Text(
              'Kamu akan mencatat transaksi untuk tanggal:\n\n'
              '📅 ${DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate)}\n\n'
              'Lanjut?',
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Batal')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                child: const Text('Ya, Lanjut'),
              ),
            ],
          ),
        );
        if (konfirmasi != true) return;
      }
    }

    try {
      if (_isEditMode) {
        // Mode edit — update existing
        await DatabaseService.updateTransaction(
          widget.existingTransaction!['id'],
          {
            'title': title,
            'amount': double.parse(amountText),
            'category': _selectedCategory,
            'emoji': _selectedEmoji,
            'wallet': _selectedWallet,
            'isIncome': _isIncome,
            'date': _selectedDate.toIso8601String(),
          },
        );
        _showSnackbar('✅ Transaksi diupdate!', AppColors.success);
        if (mounted) Navigator.pop(context, true);
      } else {
        // Mode tambah baru
        await DatabaseService.addTransaction({
          'title': title,
          'amount': double.parse(amountText),
          'category': _selectedCategory,
          'emoji': _selectedEmoji,
          'wallet': _selectedWallet,
          'isIncome': _isIncome,
          'date': _selectedDate,
        });
        await DatabaseService.updateStreak();
        _showSnackbar('✅ Transaksi tersimpan!', AppColors.success);

        _amountController.clear();
        _titleController.clear();
        setState(() {
          _selectedCategory = null;
          _selectedEmoji = null;
          _selectedDate = DateTime.now();
        });

        widget.onSaved?.call();
      }
    } catch (e) {
      _showSnackbar('❌ Gagal simpan: $e', AppColors.danger);
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎤 VOICE INPUT
  // ═══════════════════════════════════════════════════════════
  Future<void> _toggleVoiceInput() async {
    // Cek izin mikrofon
    final status = await Permission.microphone.status;
    if (!status.isGranted) {
      final result = await Permission.microphone.request();
      if (!result.isGranted) {
        _showSnackbar('⚠️ Izin mikrofon dibutuhkan', AppColors.danger);
        return;
      }
    }

    if (_isListening) {
      // Stop
      await _speech.stop();
      setState(() => _isListening = false);

      // Kalau ada hasil, proses
      if (_liveVoiceText.trim().isNotEmpty) {
        _processVoiceResult(_liveVoiceText);
      }
    } else {
      // Start
      setState(() {
        _isListening = true;
        _liveVoiceText = '';
      });

      // Tampilkan bottom sheet
      _showVoiceListeningSheet();

      // Coba id_ID dulu, fallback ke en_US
      final locales = await _speech.locales();
      final hasIndonesian = locales.any((l) => l.localeId.startsWith('id'));
      final localeId = hasIndonesian ? 'id_ID' : 'en_US';

      // Cek availability
      if (!_speechAvailable) {
        _showSnackbar(
            '⚠️ Speech recognition tidak tersedia di HP ini', AppColors.danger);
        return;
      }

      // Cek izin mikrofon
      final status = await Permission.microphone.status;
      if (!status.isGranted) {
        final result = await Permission.microphone.request();
        if (!result.isGranted) {
          _showSnackbar('⚠️ Izin mikrofon dibutuhkan', AppColors.danger);
          return;
        }
      }

      await _speech.listen(
        onResult: (result) {
          setState(() => _liveVoiceText = result.recognizedWords);
          _voiceNotifier.value = result.recognizedWords;
        },
        localeId: 'id_ID',
        listenFor: const Duration(minutes: 2), // ⬅️ Perpanjang total
        pauseFor: const Duration(seconds: 10), // ⬅️ Perpanjang jeda
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false, // ⬅️ Jangan cancel kalau error
          enableHapticFeedback: true, // ⬅️ Vibrate feedback
        ),
      );
    }
  }

  void _showVoiceListeningSheet() {
    _voiceNotifier.value = _liveVoiceText;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Mic animasi
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.pinkGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.mic, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 16),

                  Text('🎤 Mendengarkan...', style: AppTextStyles.heading3),
                  const SizedBox(height: 8),
                  Text('Coba ucapkan:', style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.bgSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '"Tadi makan 25 ribu pakai GoPay"',
                      style: AppTextStyles.body.copyWith(
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Live text
                  ValueListenableBuilder<String>(
                    valueListenable: _voiceNotifier,
                    builder: (context, value, _) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 80),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryLight,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          value.isEmpty ? 'Mulai bicara...' : value,
                          style: value.isEmpty
                              ? AppTextStyles.caption
                              : AppTextStyles.bodyBold,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Tombol
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _speech.stop();
                            if (mounted) {
                              setState(() => _isListening = false);
                              Navigator.pop(ctx);
                            }
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Batal'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: AppColors.danger,
                            side: BorderSide(color: AppColors.danger),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _speech.stop();
                            if (mounted) {
                              setState(() => _isListening = false);
                              Navigator.pop(ctx);
                              // Proses hasil
                              if (_liveVoiceText.trim().isNotEmpty) {
                                _processVoiceResult(_liveVoiceText);
                              }
                            }
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Selesai'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ═══ Proses Hasil Voice ═══
  void _processVoiceResult(String text) {
    final result = VoiceParser.parse(text);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                const Text('🎤', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hasil Deteksi', style: AppTextStyles.heading3),
                      Text('Cek dulu sebelum diisi',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Raw text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over,
                      size: 18, color: AppColors.textMedium),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('"${result.rawText}"',
                        style: AppTextStyles.body.copyWith(
                          fontStyle: FontStyle.italic,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Parsed fields
            _buildPreviewRow(
                '💰 Nominal',
                result.amount != null
                    ? VoiceParser.formatAmount(result.amount!)
                    : '❌ Tidak terdeteksi',
                result.amount != null),
            _buildPreviewRow(
                '🏷️ Kategori',
                result.category != null
                    ? '${result.emoji} ${result.category}'
                    : '❌ Tidak terdeteksi',
                result.category != null),
            _buildPreviewRow('🏦 Wallet', result.wallet ?? '💵 Cash (default)',
                result.wallet != null),
            _buildPreviewRow(
                '💸 Tipe',
                result.isIncome == true
                    ? '💚 Pemasukan'
                    : result.isIncome == false
                        ? '❤️ Pengeluaran'
                        : '❤️ Pengeluaran (default)',
                result.isIncome != null),

            const SizedBox(height: 20),

            // Tombol
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      foregroundColor: AppColors.textMedium,
                      side: BorderSide(color: AppColors.primaryLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _applyVoiceResult(result);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Isi Form'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(String label, String value, bool detected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTextStyles.body),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: detected
                    ? AppColors.mint.withOpacity(0.2)
                    : AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                value,
                style: AppTextStyles.bodyBold.copyWith(
                  color: detected ? AppColors.success : AppColors.danger,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══ Apply Hasil Parser ke Form ═══
  void _applyVoiceResult(VoiceParserResult result) {
    setState(() {
      // Nominal
      if (result.amount != null) {
        _amountController.text = result.amount!.toInt().toString();
      }

      // Keterangan
      _titleController.text = result.cleanedTitle;

      // Tipe
      if (result.isIncome != null) {
        _isIncome = result.isIncome!;
      }

      // Kategori
      if (result.category != null) {
        _selectedCategory = result.category;
        _selectedEmoji = result.emoji;
      }

      // Wallet
      if (result.wallet != null) {
        _selectedWallet = result.wallet;
      }
    });

    _showSnackbar('✅ Form terisi otomatis!', AppColors.success);
  }

  // ═══════════════════════════════════════════════════════════
  // 📸 SCAN STRUK
  // ═══════════════════════════════════════════════════════════

  /// Tampilkan pilihan sumber: Kamera atau Galeri
  void _showScanOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                const Text('📸', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Scan Struk', style: AppTextStyles.heading3),
                      Text('Foto struk untuk isi otomatis',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Tombol Kamera
            _buildScanOption(
              icon: Icons.camera_alt,
              title: 'Ambil Foto',
              subtitle: 'Foto struk langsung dari kamera',
              color: AppColors.primary,
              onTap: () {
                Navigator.pop(ctx);
                _pickAndScan(ImageSource.camera);
              },
            ),
            const SizedBox(height: 12),

            // Tombol Galeri
            _buildScanOption(
              icon: Icons.photo_library,
              title: 'Pilih dari Galeri',
              subtitle: 'Pilih foto struk yang sudah ada',
              color: AppColors.accent,
              onTap: () {
                Navigator.pop(ctx);
                _pickAndScan(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),

            // Batal
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildScanOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyBold),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: AppColors.textLight, size: 16),
          ],
        ),
      ),
    );
  }

  /// Pilih gambar & proses OCR
  Future<void> _pickAndScan(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
      );

      if (picked == null) return;

      setState(() => _isScanning = true);
      _showScanningSheet();

      final imageFile = File(picked.path);

      // 1. OCR
      final text = await OcrService.extractText(imageFile);

      // 2. Parse
      final result = StrukParser.parse(text);

      // 3. Tutup loading sheet
      if (mounted) Navigator.pop(context);

      setState(() => _isScanning = false);

      // 4. Tampilkan hasil
      if (mounted) _showScanResult(result, imageFile);
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) {
        Navigator.pop(context);
        _showSnackbar('❌ Error scan: $e', AppColors.danger);
      }
    }
  }

  /// Bottom sheet loading saat scan
  void _showScanningSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(strokeWidth: 4),
            ),
            const SizedBox(height: 20),
            Text('🔍 Menganalisis struk...', style: AppTextStyles.heading3),
            const SizedBox(height: 8),
            Text('Mohon tunggu sebentar', style: AppTextStyles.caption),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Tampilkan hasil scan dengan preview
  void _showScanResult(StrukParserResult result, File imageFile) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  const Text('📸', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hasil Scan Struk', style: AppTextStyles.heading3),
                        Text('Cek dulu sebelum diisi',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Preview gambar
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  imageFile,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),

              // Parsed fields
              _buildScanPreviewRow(
                  '💰 Nominal',
                  result.amount != null
                      ? StrukParser.formatAmount(result.amount!)
                      : '❌ Tidak terdeteksi',
                  result.amount != null),
              _buildScanPreviewRow(
                  '🏪 Merchant',
                  result.merchant ?? '❌ Tidak terdeteksi',
                  result.merchant != null),
              _buildScanPreviewRow(
                  '📅 Tanggal',
                  result.date != null
                      ? DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                          .format(result.date!)
                      : '❌ Tidak terdeteksi',
                  result.date != null),
              _buildScanPreviewRow(
                  '🏷️ Kategori',
                  result.category != null
                      ? '${result.emoji} ${result.category}'
                      : '❌ Tidak terdeteksi',
                  result.category != null),

              const SizedBox(height: 20),

              // Tombol
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: AppColors.textMedium,
                        side: BorderSide(color: AppColors.primaryLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Tutup'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _applyScanResult(result);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Isi Form'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanPreviewRow(String label, String value, bool detected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.body),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: detected
                    ? AppColors.mint.withOpacity(0.2)
                    : AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                value,
                style: AppTextStyles.bodyBold.copyWith(
                  color: detected ? AppColors.success : AppColors.danger,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Apply hasil scan ke form
  void _applyScanResult(StrukParserResult result) {
    setState(() {
      // Nominal
      if (result.amount != null) {
        _amountController.text = result.amount!.toInt().toString();
      }

      // Keterangan — pakai merchant atau item pertama
      if (result.merchant != null) {
        _titleController.text = result.merchant!;
      } else if (result.items.isNotEmpty) {
        _titleController.text = result.items.first;
      }

      // Kategori
      if (result.category != null) {
        _selectedCategory = result.category;
        _selectedEmoji = result.emoji;
      }

      // Tanggal
      if (result.date != null) {
        // Gabung dengan jam sekarang
        final now = DateTime.now();
        _selectedDate = DateTime(
          result.date!.year,
          result.date!.month,
          result.date!.day,
          now.hour,
          now.minute,
        );
      }

      // Set sebagai pengeluaran
      _isIncome = false;
    });

    _showSnackbar('✅ Form terisi dari struk!', AppColors.success);
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
