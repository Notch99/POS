import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/supabase/supabase_config.dart';

part 'staff_state.dart';

class StaffCubit extends Cubit<StaffState> {
  StaffCubit() : super(StaffInitial());

  List<Map<String, dynamic>> staffList = [];
  int selectedIndex = 0;
  String enteredPin = '';
  bool clockInActiveShift = true;
  String selectedStation = 'Main Espresso Bar';

  Future<void> fetchStaff() async {
    emit(StaffLoading());
    try {
      final rows = await SupabaseConfig.client
          .from('staff')
          .select()
          .order('order', ascending: true);
      staffList = rows.map((doc) => Map<String, dynamic>.from(doc)).toList();
      if (!isClosed) {
        emit(StaffLoaded(staffList));
      }
    } catch (e) {
      if (!isClosed) {
        emit(StaffError(e.toString()));
      }
    }
  }

  void selectStaff(int index) {
    selectedIndex = index;
    enteredPin = '';
    emit(StaffLoaded(staffList));
  }

  void addDigit(String digit) {
    if (enteredPin.length >= 4) return;
    enteredPin += digit;
    emit(StaffLoaded(staffList));
  }

  void removeDigit() {
    if (enteredPin.isEmpty) return;
    enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    emit(StaffLoaded(staffList));
  }

  void toggleClockIn() {
    clockInActiveShift = !clockInActiveShift;
    emit(StaffLoaded(staffList));
  }

  void changeStation(String station) {
    selectedStation = station;
    emit(StaffLoaded(staffList));
  }

  void verifyPin() {
    if (staffList.isEmpty) return;
    final staff = staffList[selectedIndex];
    final correctPin = staff['pin']?.toString() ?? '';

    if (enteredPin == correctPin) {
      emit(StaffAuthenticated(staff));
      enteredPin = '';
      emit(StaffLoaded(staffList));
    } else {
      enteredPin = '';
      emit(StaffPinError('Incorrect PIN. Please try again.'));
      emit(StaffLoaded(staffList));
    }
  }
}
