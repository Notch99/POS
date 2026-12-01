import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../staff_pos/pos_dashboard_screen.dart';
import 'cubits/staff_cubit.dart';

class BaristaPasskeyScreen extends StatelessWidget {
  const BaristaPasskeyScreen({super.key});

  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  static const _stations = [
    'Main Espresso Bar',
    'Roastery Counter 2',
    'Pastry & Pickup',
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return BlocProvider(
      create: (_) => StaffCubit()..fetchStaff(),
      child: BlocConsumer<StaffCubit, StaffState>(
        listener: (context, state) {
          if (state is StaffAuthenticated) {
            final name = state.staff['name']?.toString() ?? 'Barista';
            final role = state.staff['role']?.toString() ?? '';
            final level = (state.staff['level'] as num?)?.toInt() ?? 1;
            final station = context.read<StaffCubit>().selectedStation;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PosDashboardScreen(
                  baristaName: name,
                  baristaRole: role,
                  baristaLevel: level,
                  station: station,
                ),
              ),
            );
          } else if (state is StaffPinError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<StaffCubit>();

          return Scaffold(
            backgroundColor: _bgColor,
            body: SafeArea(
              child: state is StaffLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _brown),
                    )
                  : state is StaffError
                      ? Center(
                          child: Text(
                            'Failed to load staff: ${state.message}',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                          child: Column(
                            children: [
                              // Top Status Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Row(
                                      children: [
                                        const CircleAvatar(
                                          radius: 4,
                                          backgroundColor: _green,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'POS 01 • ${cubit.selectedStation}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: _mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: cubit.changeStation,
                                    itemBuilder: (_) => _stations
                                        .map(
                                          (s) => PopupMenuItem(
                                            value: s,
                                            child: Text(s),
                                          ),
                                        )
                                        .toList(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEDE4DA),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            'Change Station',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: _darkText,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          const Icon(
                                            Icons.keyboard_arrow_down,
                                            size: 14,
                                            color: _darkText,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // App Icon Badge
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDE4DA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.coffee,
                                  color: _brown,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'ATELIER ROAST POS',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  color: _mutedText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.baristaPasskey,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: _darkText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.schedule,
                                    size: 13,
                                    color: _mutedText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Morning Shift • 07:00 AM – 03:30 PM',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: _mutedText,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Rostered Staff Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'ROSTERED STAFF TODAY',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: _mutedText,
                                    ),
                                  ),
                                  Text(
                                    '${cubit.staffList.length} On Duty',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _brown,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Staff Horizontal List from Firebase
                              SizedBox(
                                height: 62,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: cubit.staffList.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (context, index) {
                                    final staff = cubit.staffList[index];
                                    final name =
                                        staff['name']?.toString() ?? 'Staff';
                                    final role =
                                        staff['role']?.toString() ?? '';
                                    final level =
                                        (staff['level'] as num?)?.toInt() ?? 1;
                                    final avatar =
                                        staff['avatar']?.toString() ?? '';
                                    final isSelected =
                                        cubit.selectedIndex == index;

                                    return GestureDetector(
                                      onTap: () => cubit.selectStaff(index),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? _brown
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(14),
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
                                              radius: 18,
                                              backgroundColor:
                                                  const Color(0xFFF3EAE0),
                                              backgroundImage: avatar.isNotEmpty
                                                  ? NetworkImage(avatar)
                                                  : null,
                                              child: avatar.isEmpty
                                                  ? const Icon(
                                                      Icons.person,
                                                      size: 18,
                                                      color: _brown,
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 10),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : _darkText,
                                                  ),
                                                ),
                                                Text(
                                                  '$role • Lv.$level',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10.5,
                                                    color: isSelected
                                                        ? Colors.white70
                                                        : _mutedText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 16),

                              // PIN Entry Card
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0F7C5E43),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5EDE4),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.lock_outline,
                                            size: 13,
                                            color: _brown,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${cubit.staffList.isNotEmpty ? cubit.staffList[cubit.selectedIndex]['name'] : 'Staff'} • Enter 4-Digit PIN',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: _darkText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // 4 PIN Dots
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(4, (i) {
                                        final filled =
                                            i < cubit.enteredPin.length;
                                        return Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: filled
                                                ? _brown
                                                : const Color(0xFFE8DDD2),
                                          ),
                                        );
                                      }),
                                    ),
                                    const SizedBox(height: 18),

                                    // Numeric Keypad
                                    _keypadRow(cubit, ['1', '2', '3']),
                                    const SizedBox(height: 10),
                                    _keypadRow(cubit, ['4', '5', '6']),
                                    const SizedBox(height: 10),
                                    _keypadRow(cubit, ['7', '8', '9']),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _keypadAction(
                                            Icons.backspace_outlined,
                                            cubit.removeDigit,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _keypadDigit(cubit, '0'),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _keypadAction(
                                            Icons.contactless_outlined,
                                            () {},
                                            iconColor: _brown,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 14),

                                    // Clock-in & Synced row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        GestureDetector(
                                          onTap: cubit.toggleClockIn,
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(
                                                  color: cubit
                                                          .clockInActiveShift
                                                      ? _brown
                                                      : Colors.transparent,
                                                  border: Border.all(
                                                    color: _brown,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: cubit.clockInActiveShift
                                                    ? const Icon(
                                                        Icons.check,
                                                        size: 12,
                                                        color: Colors.white,
                                                      )
                                                    : null,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Clock-in for active shift',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 11.5,
                                                  color: _mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle_outline,
                                              size: 13,
                                              color: _green,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Synced',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: _green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Open Till Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: cubit.enteredPin.length == 4
                                      ? cubit.verifyPin
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _brown,
                                    disabledBackgroundColor:
                                        const Color(0xFFD6C9BD),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        s.openTill,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward, size: 17),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Offline Mode & Manager Passcode
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.wifi_off,
                                        size: 13,
                                        color: _mutedText,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Offline Mode',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: _mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.key_outlined,
                                        size: 13,
                                        color: _mutedText,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Manager Passcode',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: _mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Barista Smart Badge
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3E6D8),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.badge_outlined,
                                        size: 20,
                                        color: _brown,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Barista Smart Badge',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: _darkText,
                                            ),
                                          ),
                                          Text(
                                            'Hold RFID ring or tag over camera',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10.5,
                                              color: _mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.wifi_tethering,
                                      size: 18,
                                      color: _brown,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 12),
                              Text(
                                'Kitchen Display System (KDS) & Roastery sync online • Shift #402',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          );
        },
      ),
    );
  }

  Widget _keypadRow(StaffCubit cubit, List<String> digits) {
    return Row(
      children: [
        Expanded(child: _keypadDigit(cubit, digits[0])),
        const SizedBox(width: 10),
        Expanded(child: _keypadDigit(cubit, digits[1])),
        const SizedBox(width: 10),
        Expanded(child: _keypadDigit(cubit, digits[2])),
      ],
    );
  }

  Widget _keypadDigit(StaffCubit cubit, String digit) {
    return InkWell(
      onTap: () => cubit.addDigit(digit),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF6EFE7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            digit,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _darkText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _keypadAction(
    IconData icon,
    VoidCallback onTap, {
    Color iconColor = _darkText,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFEFE6DC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}
