import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';

class StaffManagementScreen extends StatefulWidget {
  final String currentBaristaName;

  const StaffManagementScreen({
    super.key,
    required this.currentBaristaName,
  });

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _staffList = [];
  final Set<String> _revealedPinIds = {};

  static const _rolePresets = <Map<String, dynamic>>[
    {'role': 'Barista', 'level': 1},
    {'role': 'Head Barista', 'level': 2},
    {'role': 'Store Manager', 'level': 3},
  ];

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await SupabaseConfig.client
          .from('staff')
          .select()
          .order('order', ascending: true);
      if (!mounted) return;
      setState(() {
        _staffList = rows.map((e) => Map<String, dynamic>.from(e)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _generatePin() {
    return (1000 + Random().nextInt(9000)).toString();
  }

  String _levelDescription(int level, AppStrings s) {
    if (level >= 3) {
      return s.isAr
          ? 'صلاحية كاملة: التقارير، المخزون، الموظفين'
          : 'Full Access: Reports, Stock & Team';
    }
    if (level == 2) {
      return s.isAr
          ? 'متوسط: الطلبات، الكاشير، والمخزون'
          : 'Supervisor: Orders, Register & Stock';
    }
    return s.isAr
        ? 'أساسي: طابور الطلبات والكاشير'
        : 'Standard: Order Queue & POS Register';
  }

  Future<void> _openStaffFormDialog(
    AppStrings s, {
    Map<String, dynamic>? existing,
  }) async {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(
      text: existing?['name']?.toString() ?? '',
    );
    final pinCtrl = TextEditingController(
      text: existing?['pin']?.toString() ?? _generatePin(),
    );
    String role = existing?['role']?.toString() ?? 'Barista';
    int level = (existing?['level'] as num?)?.toInt() ?? 1;
    bool saving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: _bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isEdit
                ? (s.isAr ? 'تعديل بيانات الموظف' : 'Edit Staff Member')
                : s.addStaffBtn,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: s.name,
                      hintText: s.isAr ? 'مثال: محمود أحمد' : 'e.g. Mahmoud Ali',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.isAr ? 'الدور الوظيفي' : 'Staff Role',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _rolePresets.map((preset) {
                      final pRole = preset['role'] as String;
                      final pLevel = preset['level'] as int;
                      final active = role == pRole;
                      return ChoiceChip(
                        label: Text(s.translateStaffRole(pRole)),
                        selected: active,
                        selectedColor: _brown,
                        backgroundColor: Colors.white,
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : _darkText,
                        ),
                        onSelected: (_) {
                          setDlg(() {
                            role = pRole;
                            level = pLevel;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.isAr ? 'مستوى الصلاحية' : 'Access Level',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [1, 2, 3].map((lvl) {
                      final active = level == lvl;
                      return ChoiceChip(
                        label: Text(s.levelShort(lvl)),
                        selected: active,
                        selectedColor: _brown,
                        backgroundColor: Colors.white,
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : _darkText,
                        ),
                        onSelected: (_) => setDlg(() => level = lvl),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _levelDescription(level, s),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: _brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pinCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: s.isAr
                                ? 'الرقم السري (4 أرقام)'
                                : '4-Digit Passcode (PIN)',
                            filled: true,
                            fillColor: Colors.white,
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 54,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setDlg(() => pinCtrl.text = _generatePin());
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _brown,
                            side: const BorderSide(color: Color(0xFFD7C9BC)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.casino_outlined, size: 18),
                          label: Text(s.isAr ? 'توليد' : 'Auto'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _brown,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: saving
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final pin = pinCtrl.text.trim();
                      if (name.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.isAr
                                  ? 'من فضلك أدخل اسم الموظف'
                                  : 'Please enter staff name',
                            ),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                        return;
                      }
                      if (pin.length != 4) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.isAr
                                  ? 'الرقم السري يجب أن يكون 4 أرقام بالضبط'
                                  : 'PIN must be exactly 4 digits',
                            ),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                        return;
                      }

                      setDlg(() => saving = true);
                      try {
                        if (isEdit) {
                          await SupabaseConfig.client
                              .from('staff')
                              .update({
                                'name': name,
                                'role': role,
                                'level': level,
                                'pin': pin,
                              })
                              .eq('id', existing['id'].toString());
                        } else {
                          final maxOrder = _staffList.fold<int>(
                            0,
                            (acc, item) {
                              final o = (item['order'] as num?)?.toInt() ?? 0;
                              return o > acc ? o : acc;
                            },
                          );
                          await SupabaseConfig.client.from('staff').insert({
                            'name': name,
                            'role': role,
                            'level': level,
                            'pin': pin,
                            'order': maxOrder + 1,
                          });
                        }

                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        await _loadStaff();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEdit
                                  ? (s.isAr
                                      ? 'تم تحديث بيانات $name'
                                      : '$name updated')
                                  : (s.isAr
                                      ? 'تم إضافة $name (PIN: $pin)'
                                      : '$name added (PIN: $pin)'),
                            ),
                            backgroundColor: _green,
                          ),
                        );
                      } catch (e) {
                        setDlg(() => saving = false);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$e'),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                      }
                    },
              child: Text(
                saving
                    ? (s.isAr ? 'جاري الحفظ...' : 'Saving...')
                    : (isEdit
                        ? s.saveChanges
                        : s.addStaffBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteStaff(AppStrings s, Map<String, dynamic> staff) async {
    final id = staff['id']?.toString() ?? '';
    final name = staff['name']?.toString() ?? '';
    final level = (staff['level'] as num?)?.toInt() ?? 1;
    final managersCount =
        _staffList.where((m) => ((m['level'] as num?)?.toInt() ?? 1) >= 3).length;

    if (level >= 3 && managersCount <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.isAr
                ? 'لا يمكن حذف آخر مدير في النظام'
                : 'Cannot remove the last manager',
          ),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgColor,
        title: Text(s.isAr ? 'حذف موظف؟' : 'Remove Staff Member?'),
        content: Text(
          s.isAr
              ? 'هل أنت متأكد من حذف $name من قائمة العاملين؟'
              : 'Are you sure you want to remove $name from Staff POS?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.isAr ? 'حذف' : 'Remove'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await SupabaseConfig.client.from('staff').delete().eq('id', id);
    await _loadStaff();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.manageStaffTitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: _darkText,
                          ),
                        ),
                        Text(
                          s.isAr
                              ? '${_staffList.length} موظف مسجل في Supabase'
                              : '${_staffList.length} team members synced with Supabase',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: _mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openStaffFormDialog(s),
                    icon: const Icon(Icons.person_add_alt_1, size: 17),
                    label: Text(
                      s.addStaffBtn,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brown,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _brown),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_error!, textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: _loadStaff,
                                  icon: const Icon(Icons.refresh),
                                  label: Text(s.isAr ? 'إعادة المحاولة' : 'Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: _brown,
                          onRefresh: _loadStaff,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: _staffList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final staff = _staffList[index];
                              final id = staff['id']?.toString() ?? '$index';
                              final name =
                                  staff['name']?.toString() ?? s.staffFallback;
                              final role = staff['role']?.toString() ?? 'Barista';
                              final level =
                                  (staff['level'] as num?)?.toInt() ?? 1;
                              final pin = staff['pin']?.toString() ?? '----';
                              final revealed = _revealedPinIds.contains(id);

                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0A7C5E43),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundColor:
                                          const Color(0xFFF3EAE0),
                                      child: Icon(
                                        level >= 3
                                            ? Icons.admin_panel_settings
                                            : Icons.person,
                                        color: _brown,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: _darkText,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: level >= 3
                                                      ? const Color(0xFFE3F3E6)
                                                      : const Color(0xFFF3EAE0),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  s.levelShort(level),
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: level >= 3
                                                        ? _green
                                                        : _brown,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            s.translateStaffRole(role),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: _mutedText,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                if (revealed) {
                                                  _revealedPinIds.remove(id);
                                                } else {
                                                  _revealedPinIds.add(id);
                                                }
                                              });
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFDF8F2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color:
                                                      const Color(0xFFE8DDD2),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    revealed
                                                        ? Icons.visibility_off
                                                        : Icons.visibility,
                                                    size: 13,
                                                    color: _brown,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    revealed
                                                        ? 'PIN: $pin'
                                                        : 'PIN: ••••',
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: _darkText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: s.edit,
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: _brown,
                                        size: 20,
                                      ),
                                      onPressed: () => _openStaffFormDialog(
                                        s,
                                        existing: staff,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: s.isAr ? 'حذف' : 'Remove',
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: Colors.red.shade700,
                                        size: 20,
                                      ),
                                      onPressed: () => _deleteStaff(s, staff),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
