import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/color_themes.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemePalette>(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('⚙️ Pengaturan'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ═══ TEMA ═══
                _sectionHeader('🎨 Tema Aplikasi', theme),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih tema favoritmu 💜',
                        style: AppTextStyles.bodyBold,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Setiap tema punya warna & nuansa berbeda',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 16),
                      ...MonevaThemes.all
                          .map((t) => _buildThemeOption(t, theme)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ═══ BAHASA ═══
                _sectionHeader('🌐 Bahasa', theme),
                const SizedBox(height: 12),
                _buildLanguageSelector(theme),
                const SizedBox(height: 24),

                // ═══ PREFERENSI ═══
                _sectionHeader('👤 Profil', theme),
                const SizedBox(height: 12),
                _buildTextFieldItem(
                  label: 'Nama Kamu',
                  value: DatabaseService.settings
                      .get('user_name', defaultValue: 'Cantik') as String,
                  emoji: '🌸',
                  theme: theme,
                  onSave: (v) async {
                    await DatabaseService.settings.put('user_name', v);
                    _showSnackbar('✅ Nama tersimpan', theme);
                  },
                ),
                _buildTextFieldItem(
                  label: 'Nama Pet',
                  value: DatabaseService.getPetName(),
                  emoji: '🐱',
                  theme: theme,
                  onSave: (v) async {
                    await DatabaseService.setPetName(v);
                    _showSnackbar('✅ Nama pet tersimpan', theme);
                  },
                ),
                const SizedBox(height: 24),

                // ═══ BUDGET ═══
                _sectionHeader('💰 Budget & Target', theme),
                const SizedBox(height: 12),
                _buildTextFieldItem(
                  label: 'Budget Bulanan',
                  value: ((DatabaseService.settings
                          .get('monthly_budget', defaultValue: 5000000) as int))
                      .toString(),
                  emoji: '💸',
                  isNumber: true,
                  prefix: 'Rp ',
                  theme: theme,
                  onSave: (v) async {
                    final num = int.tryParse(v);
                    if (num != null) {
                      await DatabaseService.settings.put('monthly_budget', num);
                      _showSnackbar('✅ Budget tersimpan', theme);
                    }
                  },
                ),
                const SizedBox(height: 24),

                // ═══ INFO APP ═══
                _sectionHeader('ℹ️ Info', theme),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Moneva', style: AppTextStyles.bodyBold),
                      const SizedBox(height: 4),
                      Text('Versi 1.0.0', style: AppTextStyles.caption),
                      const SizedBox(height: 4),
                      Text('Dibuat oleh HM Production',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🎨 THEME OPTION — Kartu pilihan tema
  // ═══════════════════════════════════════════════════════════
  Widget _buildThemeOption(AppThemePalette t, AppThemePalette current) {
    final isSelected = t.id == current.id;

    return GestureDetector(
      onTap: () async {
        await DatabaseService.setThemeId(t.id);
        ThemeManager.setTheme(t.id);
        _showSnackbar('✨ Tema diganti ke ${t.name}', t);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? t.primaryLight.withOpacity(0.4) : t.bgSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? t.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            // Preview gradient
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: t.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.bgCard, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: t.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(t.emoji, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(t.name, style: AppTextStyles.bodyBold),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle, color: t.primary, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(t.description, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🌐 BAHASA SELECTOR
  // ═══════════════════════════════════════════════════════════
  Widget _buildLanguageSelector(AppThemePalette theme) {
    final current = DatabaseService.getLanguage();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.bgSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
              child: _buildLangBtn('🇮🇩 Indonesia', 'id', current, theme)),
          Expanded(child: _buildLangBtn('🇬🇧 English', 'en', current, theme)),
        ],
      ),
    );
  }

  Widget _buildLangBtn(
      String label, String code, String current, AppThemePalette theme) {
    final isActive = current == code;
    return GestureDetector(
      onTap: () async {
        await DatabaseService.setLanguage(code);
        setState(() {});
        _showSnackbar(
          '✅ Bahasa diganti ke ${code == 'id' ? 'Indonesia' : 'English'}',
          theme,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? theme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyBold.copyWith(
            color: isActive ? Colors.white : theme.textMedium,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 📝 TEXT FIELD ITEM
  // ═══════════════════════════════════════════════════════════
  Widget _buildTextFieldItem({
    required String label,
    required String value,
    required String emoji,
    required Function(String) onSave,
    required AppThemePalette theme,
    bool isNumber = false,
    String? prefix,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.bgSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 20)),
        ),
        title: Text(label, style: AppTextStyles.bodyBold),
        subtitle: Text(
          isNumber ? '$prefix${_formatNum(value)}' : value,
          style: AppTextStyles.caption,
        ),
        trailing: Icon(Icons.edit, size: 18, color: theme.textLight),
        onTap: () => _editValue(label, value, onSave, theme, isNumber, prefix),
      ),
    );
  }

  String _formatNum(String value) {
    final num = int.tryParse(value);
    if (num == null) return value;
    return num.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _editValue(
    String label,
    String currentValue,
    Function(String) onSave,
    AppThemePalette theme,
    bool isNumber,
    String? prefix,
  ) async {
    final controller = TextEditingController(text: currentValue);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('✏️ Edit $label'),
        content: TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            prefixText: prefix,
            filled: true,
            fillColor: theme.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: theme.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await onSave(result);
      if (mounted) setState(() {});
    }
  }

  // ═══ HELPERS ═══
  Widget _sectionHeader(String title, AppThemePalette theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppTextStyles.bodyBold.copyWith(color: theme.textDark),
      ),
    );
  }

  void _showSnackbar(String msg, AppThemePalette theme) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: theme.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
