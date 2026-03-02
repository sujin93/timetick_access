import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../modals/punch_modal.dart';

class AttendanceHistoryController extends GetxController {
  List<PunchModel> punches = [];

  @override
  void onInit() {
    loadHistory();
    super.onInit();
  }

  void loadHistory() {
    final box = Hive.box('attendance');

    punches =
        box.values
            .map((e) => PunchModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => b.time.compareTo(a.time));

    update();
  }

  Map<DateTime, Map<String, List<PunchModel>>> groupByDateAndUser() {
    final grouped = <DateTime, Map<String, List<PunchModel>>>{};

    for (final punch in punches) {
      final day = DateTime(punch.time.year, punch.time.month, punch.time.day);

      grouped.putIfAbsent(day, () => {});

      final userMap = grouped[day]!;

      userMap.putIfAbsent(punch.userId, () => []);
      userMap[punch.userId]!.add(punch);
    }

    return grouped;
  }

}
