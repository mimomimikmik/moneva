import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../theme/color_themes.dart' hide AppColors;
import '../theme/theme_manager.dart';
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
  final bool autoStartVoice;
  final bool autoStartScan;

  const AddScreen({
    super.key,
    this.onSaved,
    this.existingTransaction,
    this.autoStartVoice = false,
    this.autoStartScan = false,
  });

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();

  // ═══ VOICE STATE ═══
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  String _liveVoiceText = '';
  final ValueNotifier<String> _voiceNotifier = ValueNotifier<String>('');

  // ═══ SCAN STRUK STATE ═══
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
    _initSpeech();

    if (widget.autoStartVoice) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted && _speechAvailable) {
          _toggleVoiceInput();
        }
      });
    }

    if (widget.autoStartScan) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _pickAndScan(ImageSource.camera);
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

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() => _isListening = false);
            if (error.errorMsg == 'error_no_match') {
              _showSnackbar('🎤 Suara tidak terdeteksi. Coba lagi ya!',
                  ThemeManager.warning);
            } else if (error.errorMsg == 'error_speech_timeout') {
              _showSnackbar('⏱️ Tidak ada suara. Bicara lebih keras?',
                  ThemeManager.warning);
            } else if (error.errorMsg.contains('permission')) {
              _showSnackbar('⚠️ Izin mikrofon ditolak', ThemeManager.danger);
            } else {
              _showSnackbar('❌ Error: ${error.errorMsg}', ThemeManager.danger);
            }
          }
        },
      );
      if (mounted) {
        setState(() => _speechAvailable = available);
      }
    } catch (e) {
      debugPrint('Voice init error: $e');
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        final categories = _isIncome ? Categories.income : Categories.expense;

        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: Text(_isEditMode ? '✏️ Edit Transaksi' : 'Catat Transaksi'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
            leading: _isEditMode
                ? IconButton(
                    icon: Icon(Icons.close, color: theme.textDark),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            actions: [
              // Scan struk
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: IconButton(
                  icon: Icon(
                    _isScanning
                        ? Icons.hourglass_top
                        : Icons.document_scanner_outlined,
                    color: _isScanning ? theme.warning : theme.primary,
                    size: 26,
                  ),
                  tooltip: 'Scan struk',
                  onPressed: _isScanning ? null : _showScanOptions,
                ),
              ),
              // Voice
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Icon(
                    _isListening ? Icons.stop_circle : Icons.mic,
                    color: _isListening ? theme.danger : theme.primary,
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
                    color: theme.bgSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          child: _buildToggleBtn(
                              'Pengeluaran', !_isIncome, false, theme)),
                      Expanded(
                          child: _buildToggleBtn(
                              'Pemasukan', _isIncome, true, theme)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Tanggal
                Text('Tanggal',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 8),
                _buildDateSelector(context, theme),
                const SizedBox(height: 20),

                // Nominal
                Text('Nominal',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: theme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Text('Rp',
                          style: AppTextStyles.heading2
                              .copyWith(color: Colors.white)),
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
                Text('Keterangan',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  style: TextStyle(color: theme.textDark),
                  decoration: InputDecoration(
                    hintText: 'Makan siang, boba, dll',
                    hintStyle: TextStyle(color: theme.textLight),
                    filled: true,
                    fillColor: theme.bgCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Kategori
                Text('Kategori',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories
                      .map((cat) => _buildCategoryChip(cat, theme))
                      .toList(),
                ),
                const SizedBox(height: 24),

                // Wallet
                Text('Dompet',
                    style:
                        AppTextStyles.bodyBold.copyWith(color: theme.textDark)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: Categories.wallets
                      .map((w) => _buildWalletChip(w, theme))
                      .toList(),
                ),
                const SizedBox(height: 32),

                // Save
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _simpanTransaksi,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      _isEditMode
                          ? 'Update Transaksi 🔄'
                          : 'Simpan Transaksi 💾',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateSelector(BuildContext context, dynamic theme) {
    final today = DateTime.now();
    final isToday = _isSameDay(_selectedDate, today);
    final isYesterday =
        _isSameDay(_selectedDate, today.subtract(const Duration(days: 1)));
    final isTomorrow =
        _isSameDay(_selectedDate, today.add(const Duration(days: 1)));
    final isPast =
        _selectedDate.isBefore(DateTime(today.year, today.month, today.day));

    String label;
    Color bgColor;
    Color textColor;
    IconData icon;

    if (isToday) {
      label =
          'Hari Ini, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = theme.primaryLight;
      textColor = theme.primaryDark;
      icon = Icons.today;
    } else if (isYesterday) {
      label =
          'Kemarin, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = theme.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else if (isTomorrow) {
      label =
          'Besok, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = theme.success.withOpacity(0.2);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.schedule;
    } else if (isPast) {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = theme.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = theme.success.withOpacity(0.2);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.event;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: _buildQuickDateBtn(
                    'Hari Ini',
                    Icons.today,
                    isToday,
                    () => setState(() => _selectedDate = DateTime.now()),
                    theme)),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Kemarin',
                    Icons.history,
                    isYesterday,
                    () => setState(() => _selectedDate =
                        DateTime.now().subtract(const Duration(days: 1))),
                    theme)),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Besok',
                    Icons.schedule,
                    isTomorrow,
                    () => setState(() => _selectedDate =
                        DateTime.now().add(const Duration(days: 1))),
                    theme)),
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

  Widget _buildQuickDateBtn(String label, IconData icon, bool active,
      VoidCallback onTap, dynamic theme) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? theme.primary : theme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? theme.primaryDark : theme.primaryLight,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: active ? Colors.white : theme.primaryDark, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: AppTextStyles.caption.copyWith(
                  color: active ? Colors.white : theme.textDark,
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

  Widget _buildToggleBtn(
      String label, bool active, bool isIncome, dynamic theme) {
    return GestureDetector(
      onTap: () => setState(() {
        _isIncome = isIncome;
        _selectedCategory = null;
        _selectedEmoji = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? theme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyBold.copyWith(
              color: active ? Colors.white : theme.textMedium,
            )),
      ),
    );
  }

  Widget _buildCategoryChip(Map<String, dynamic> cat, dynamic theme) {
    final selected = _selectedCategory == cat['name'];
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = cat['name'];
        _selectedEmoji = cat['emoji'];
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? theme.primary : theme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? theme.primaryDark : theme.primaryLight,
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
                  color: selected ? Colors.white : theme.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletChip(Map<String, dynamic> w, dynamic theme) {
    final selected = _selectedWallet == w['name'];
    return GestureDetector(
      onTap: () => setState(() => _selectedWallet = w['name']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? theme.primary : theme.bgSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w['emoji'], style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(w['name'],
                style: AppTextStyles.body.copyWith(
                  color: selected ? Colors.white : theme.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _simpanTransaksi() async {
    final theme = ThemeManager.theme;
    final amountText = _amountController.text.trim();
    final title = _titleController.text.trim();

    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showSnackbar('⚠️ Nominal harus diisi dengan angka', theme.danger);
      return;
    }
    if (title.isEmpty) {
      _showSnackbar('⚠️ Keterangan harus diisi', theme.danger);
      return;
    }
    if (_selectedCategory == null) {
      _showSnackbar('⚠️ Pilih kategori dulu', theme.danger);
      return;
    }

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
                style: ElevatedButton.styleFrom(backgroundColor: theme.primary),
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
        _showSnackbar('✅ Transaksi diupdate!', theme.success);
        if (mounted) Navigator.pop(context, true);
      } else {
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
        _showSnackbar('✅ Transaksi tersimpan!', theme.success);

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
      _showSnackbar('❌ Gagal simpan: $e', theme.danger);
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎤 VOICE INPUT
  // ═══════════════════════════════════════════════════════════
  Future<void> _toggleVoiceInput() async {
    final status = await Permission.microphone.status;
    if (!status.isGranted) {
      final result = await Permission.microphone.request();
      if (!result.isGranted) {
        _showSnackbar('⚠️ Izin mikrofon dibutuhkan', ThemeManager.danger);
        return;
      }
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);

      if (_liveVoiceText.trim().isNotEmpty) {
        _processVoiceResult(_liveVoiceText);
      }
    } else {
      setState(() {
        _isListening = true;
        _liveVoiceText = '';
      });

      _showVoiceListeningSheet();

      final locales = await _speech.locales();
      debugPrint('🌐 Available locales: ${locales.length}');

      // Cari locale Indonesia (dua kemungkinan)
      String? indoLocale;
      for (final l in locales) {
        if (l.localeId == 'id_ID' ||
            l.localeId == 'in_ID' ||
            l.localeId.startsWith('id_') ||
            l.localeId.startsWith('in_')) {
          indoLocale = l.localeId;
          break;
        }
      }
      // Fallback ke English kalau Indonesia tidak ada
      final localeId = indoLocale ?? 'en_US';
      debugPrint('🌐 Using locale: $localeId');

      if (!_speechAvailable) {
        _showSnackbar('⚠️ Speech recognition tidak tersedia di HP ini',
            ThemeManager.danger);
        return;
      }

      await _speech.listen(
        onResult: (result) {
          setState(() => _liveVoiceText = result.recognizedWords);
          _voiceNotifier.value = result.recognizedWords;
        },
        localeId: localeId,
        listenFor: const Duration(minutes: 2),
        pauseFor: const Duration(seconds: 10),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          enableHapticFeedback: true,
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
        return ValueListenableBuilder(
          valueListenable: ThemeManager.current,
          builder: (context, theme, _) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.bg,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.textLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: theme.accentGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: theme.accent.withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.mic,
                            color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 16),
                      Text('🎤 Mendengarkan...',
                          style: AppTextStyles.heading3
                              .copyWith(color: theme.textDark)),
                      const SizedBox(height: 8),
                      Text('Coba ucapkan:',
                          style: AppTextStyles.caption
                              .copyWith(color: theme.textLight)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: theme.bgSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '"Tadi makan 25 ribu pakai GoPay"',
                          style: AppTextStyles.body.copyWith(
                            color: theme.textMedium,
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ValueListenableBuilder<String>(
                        valueListenable: _voiceNotifier,
                        builder: (context, value, _) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 80),
                            decoration: BoxDecoration(
                              color: theme.bgCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.primaryLight,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              value.isEmpty ? 'Mulai bicara...' : value,
                              style: value.isEmpty
                                  ? AppTextStyles.caption
                                      .copyWith(color: theme.textLight)
                                  : AppTextStyles.bodyBold
                                      .copyWith(color: theme.textDark),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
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
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                foregroundColor: theme.danger,
                                side: BorderSide(color: theme.danger),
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
                                  if (_liveVoiceText.trim().isNotEmpty) {
                                    _processVoiceResult(_liveVoiceText);
                                  }
                                }
                              },
                              icon: const Icon(Icons.check),
                              label: const Text('Selesai'),
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: theme.primary,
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
      },
    );
  }

  void _processVoiceResult(String text) {
    final result = VoiceParser.parse(text);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ValueListenableBuilder(
        valueListenable: ThemeManager.current,
        builder: (context, theme, _) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                      color: theme.textLight,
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
                          Text('Hasil Deteksi',
                              style: AppTextStyles.heading3
                                  .copyWith(color: theme.textDark)),
                          Text('Cek dulu sebelum diisi',
                              style: AppTextStyles.caption
                                  .copyWith(color: theme.textLight)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.bgSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.record_voice_over,
                          size: 18, color: theme.textMedium),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('"${result.rawText}"',
                            style: AppTextStyles.body.copyWith(
                              color: theme.textMedium,
                              fontStyle: FontStyle.italic,
                            )),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildPreviewRow(
                    '💰 Nominal',
                    result.amount != null
                        ? VoiceParser.formatAmount(result.amount!)
                        : '❌ Tidak terdeteksi',
                    result.amount != null,
                    theme),
                _buildPreviewRow(
                    '🏷️ Kategori',
                    result.category != null
                        ? '${result.emoji} ${result.category}'
                        : '❌ Tidak terdeteksi',
                    result.category != null,
                    theme),
                _buildPreviewRow(
                    '🏦 Wallet',
                    result.wallet ?? '💵 Cash (default)',
                    result.wallet != null,
                    theme),
                _buildPreviewRow(
                    '💸 Tipe',
                    result.isIncome == true
                        ? '💚 Pemasukan'
                        : result.isIncome == false
                            ? '❤️ Pengeluaran'
                            : '❤️ Pengeluaran (default)',
                    result.isIncome != null,
                    theme),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          foregroundColor: theme.textMedium,
                          side: BorderSide(color: theme.primaryLight),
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
                          backgroundColor: theme.primary,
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
          );
        },
      ),
    );
  }

  Widget _buildPreviewRow(
      String label, String value, bool detected, dynamic theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: AppTextStyles.body.copyWith(color: theme.textMedium)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: detected
                    ? theme.success.withOpacity(0.15)
                    : theme.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                value,
                style: AppTextStyles.bodyBold.copyWith(
                  color: detected ? theme.success : theme.danger,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyVoiceResult(VoiceParserResult result) {
    setState(() {
      if (result.amount != null) {
        _amountController.text = result.amount!.toInt().toString();
      }
      _titleController.text = result.cleanedTitle;
      if (result.isIncome != null) {
        _isIncome = result.isIncome!;
      }
      if (result.category != null) {
        _selectedCategory = result.category;
        _selectedEmoji = result.emoji;
      }
      if (result.wallet != null) {
        _selectedWallet = result.wallet;
      }
    });
    _showSnackbar('✅ Form terisi otomatis!', ThemeManager.success);
  }

  // ═══════════════════════════════════════════════════════════
  // 📸 SCAN STRUK
  // ═══════════════════════════════════════════════════════════
  void _showScanOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ValueListenableBuilder(
        valueListenable: ThemeManager.current,
        builder: (context, theme, _) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textLight,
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
                          Text('Scan Struk',
                              style: AppTextStyles.heading3
                                  .copyWith(color: theme.textDark)),
                          Text('Foto struk untuk isi otomatis',
                              style: AppTextStyles.caption
                                  .copyWith(color: theme.textLight)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildScanOption(
                  icon: Icons.camera_alt,
                  title: 'Ambil Foto',
                  subtitle: 'Foto struk langsung dari kamera',
                  color: theme.primary,
                  theme: theme,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndScan(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 12),
                _buildScanOption(
                  icon: Icons.photo_library,
                  title: 'Pilih dari Galeri',
                  subtitle: 'Pilih foto struk yang sudah ada',
                  color: theme.accent,
                  theme: theme,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndScan(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child:
                      Text('Batal', style: TextStyle(color: theme.textMedium)),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildScanOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required dynamic theme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.bgCard,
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
                  Text(title,
                      style: AppTextStyles.bodyBold
                          .copyWith(color: theme.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.caption
                          .copyWith(color: theme.textLight)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: theme.textLight, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndScan(ImageSource source) async {
    try {
      // ⬇️ TAMBAH INI
      if (source == ImageSource.camera) {
        final status = await Permission.camera.status;
        if (!status.isGranted) {
          final result = await Permission.camera.request();
          if (!result.isGranted) {
            _showSnackbar('⚠️ Izin kamera dibutuhkan', AppColors.danger);
            return;
          }
        }
      } else {
        // Galeri di Android 13+ tidak butuh izin, tapi di bawah itu butuh
        final status = await Permission.photos.status;
        if (!status.isGranted) {
          await Permission.photos.request();
        }
      }
      // ⬆️ SAMPAI SINI
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
      );

      if (picked == null) return;

      setState(() => _isScanning = true);
      _showScanningSheet();

      final imageFile = File(picked.path);

      final text = await OcrService.extractText(imageFile);
      final result = StrukParser.parse(text);

      if (mounted) Navigator.pop(context);
      setState(() => _isScanning = false);

      if (mounted) _showScanResult(result, imageFile);
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) {
        Navigator.pop(context);
        _showSnackbar('❌ Error scan: $e', ThemeManager.danger);
      }
    }
  }

  void _showScanningSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ValueListenableBuilder(
        valueListenable: ThemeManager.current,
        builder: (context, theme, _) {
          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: theme.bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation(theme.primary),
                  ),
                ),
                const SizedBox(height: 20),
                Text('🔍 Menganalisis struk...',
                    style:
                        AppTextStyles.heading3.copyWith(color: theme.textDark)),
                const SizedBox(height: 8),
                Text('Mohon tunggu sebentar',
                    style:
                        AppTextStyles.caption.copyWith(color: theme.textLight)),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showScanResult(StrukParserResult result, File imageFile) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ValueListenableBuilder(
        valueListenable: ThemeManager.current,
        builder: (context, theme, _) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                        color: theme.textLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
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
                            Text('Hasil Scan Struk',
                                style: AppTextStyles.heading3
                                    .copyWith(color: theme.textDark)),
                            Text('Cek dulu sebelum diisi',
                                style: AppTextStyles.caption
                                    .copyWith(color: theme.textLight)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
                  _buildPreviewRow(
                      '💰 Nominal',
                      result.amount != null
                          ? StrukParser.formatAmount(result.amount!)
                          : '❌ Tidak terdeteksi',
                      result.amount != null,
                      theme),
                  _buildPreviewRow(
                      '🏪 Merchant',
                      result.merchant ?? '❌ Tidak terdeteksi',
                      result.merchant != null,
                      theme),
                  _buildPreviewRow(
                      '📅 Tanggal',
                      result.date != null
                          ? DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                              .format(result.date!)
                          : '❌ Tidak terdeteksi',
                      result.date != null,
                      theme),
                  _buildPreviewRow(
                      '🏷️ Kategori',
                      result.category != null
                          ? '${result.emoji} ${result.category}'
                          : '❌ Tidak terdeteksi',
                      result.category != null,
                      theme),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: theme.textMedium,
                            side: BorderSide(color: theme.primaryLight),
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
                            backgroundColor: theme.primary,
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
        },
      ),
    );
  }

  void _applyScanResult(StrukParserResult result) {
    setState(() {
      if (result.amount != null) {
        _amountController.text = result.amount!.toInt().toString();
      }

      if (result.merchant != null) {
        _titleController.text = result.merchant!;
      } else if (result.items.isNotEmpty) {
        _titleController.text = result.items.first;
      }

      if (result.category != null) {
        _selectedCategory = result.category;
        _selectedEmoji = result.emoji;
      }

      if (result.date != null) {
        final now = DateTime.now();
        _selectedDate = DateTime(
          result.date!.year,
          result.date!.month,
          result.date!.day,
          now.hour,
          now.minute,
        );
      }

      _isIncome = false;
    });

    _showSnackbar('✅ Form terisi dari struk!', ThemeManager.success);
  }

  void _showSnackbar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
