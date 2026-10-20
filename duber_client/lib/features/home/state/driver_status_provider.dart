import 'package:flutter_riverpod/flutter_riverpod.dart';

class DriverStatusState {
  const DriverStatusState({
    this.isOnline = false,
    this.driverName = 'Driver',
    this.driverGreeting = 'Stay safe. You\'re making a difference.',
    this.driverSubtext = 'Stay safe. You\'re making a difference.',
    this.todayRides = 0,
    this.onlineTime = '0h 00m',
    this.earningsGhs = 0,
    this.unreadNotificationsCount = 0,
    this.rating = 0,
  });

  final bool isOnline;
  final String driverName;
  final String driverGreeting;
  final String driverSubtext;
  final int todayRides;
  final String onlineTime;
  final double earningsGhs;
  final int unreadNotificationsCount;
  final double rating;

  /// Dynamic time-of-day greeting while preserving default
  String get dynamicGreeting {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning, $driverName';
    } else if (hour < 17) {
      return 'Good afternoon, $driverName';
    } else {
      return 'Good evening, $driverName';
    }
  }

  DriverStatusState copyWith({
    bool? isOnline,
    String? driverName,
    String? driverGreeting,
    String? driverSubtext,
    int? todayRides,
    String? onlineTime,
    double? earningsGhs,
    int? unreadNotificationsCount,
    double? rating,
  }) {
    return DriverStatusState(
      isOnline: isOnline ?? this.isOnline,
      driverName: driverName ?? this.driverName,
      driverGreeting: driverGreeting ?? this.driverGreeting,
      driverSubtext: driverSubtext ?? this.driverSubtext,
      todayRides: todayRides ?? this.todayRides,
      onlineTime: onlineTime ?? this.onlineTime,
      earningsGhs: earningsGhs ?? this.earningsGhs,
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
      rating: rating ?? this.rating,
    );
  }
}

class DriverStatusNotifier extends StateNotifier<DriverStatusState> {
  DriverStatusNotifier() : super(const DriverStatusState());

  void toggleOnline() {
    state = state.copyWith(isOnline: !state.isOnline);
  }

  void setOnline(bool online) {
    state = state.copyWith(isOnline: online);
  }

  void incrementRides(double fare) {
    state = state.copyWith(
      todayRides: state.todayRides + 1,
      earningsGhs: state.earningsGhs + fare,
    );
  }
}

final driverStatusProvider =
    StateNotifierProvider<DriverStatusNotifier, DriverStatusState>(
  (ref) => DriverStatusNotifier(),
);
