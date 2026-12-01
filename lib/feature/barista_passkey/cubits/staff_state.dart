part of 'staff_cubit.dart';

@immutable
sealed class StaffState {}

final class StaffInitial extends StaffState {}

final class StaffLoading extends StaffState {}

final class StaffLoaded extends StaffState {
  final List<Map<String, dynamic>> staffList;

  StaffLoaded(this.staffList);
}

final class StaffError extends StaffState {
  final String message;

  StaffError(this.message);
}

final class StaffAuthenticated extends StaffState {
  final Map<String, dynamic> staff;

  StaffAuthenticated(this.staff);
}

final class StaffPinError extends StaffState {
  final String message;

  StaffPinError(this.message);
}
