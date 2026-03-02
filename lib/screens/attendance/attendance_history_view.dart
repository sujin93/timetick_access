import 'package:facetick/screens/attendance/controller/history_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../modals/punch_modal.dart';


class AttendanceHistoryView extends StatelessWidget {
  AttendanceHistoryView({super.key});

  final AttendanceHistoryController controller =
  Get.put(AttendanceHistoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance History")),
      body: GetBuilder<AttendanceHistoryController>(
        builder: (v) {
          final grouped = v.groupByDateAndUser();

          final dates = grouped.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          if (dates.isEmpty) {
            return const Center(child: Text("No attendance found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final date = dates[index];
              final users = grouped[date]!;

              final formattedDate =
              DateFormat("EEE, dd MMM yyyy").format(date);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// DATE HEADER
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      formattedDate,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),

                  /// LOOP EACH EMPLOYEE
                  ...users.values.map((dayPunches) {
                    dayPunches.sort((a, b) => a.time.compareTo(b.time));

                    final name = dayPunches.first.name;

                    /// Build sessions
                    final sessions = <Map<String, PunchModel?>>[];
                    PunchModel? tempIn;

                    for (var p in dayPunches) {
                      if (p.type == PunchType.checkIn) {
                        tempIn = p;
                      } else if (p.type == PunchType.checkOut) {
                        sessions.add({"in": tempIn, "out": p});
                        tempIn = null;
                      }
                    }

                    if (tempIn != null) {
                      sessions.add({"in": tempIn, "out": null});
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          /// EMPLOYEE NAME
                          Text(
                            name,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600),
                          ),

                          const SizedBox(height: 8),

                          /// MULTI SESSIONS
                          ...sessions.map((s) {
                            final checkIn = s["in"];
                            final checkOut = s["out"];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Text("In: "),
                                  Text(
                                    checkIn == null
                                        ? "--"
                                        : DateFormat("hh:mm a")
                                        .format(checkIn.time),
                                    style:
                                    const TextStyle(color: Colors.green),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text("Out: "),
                                  Text(
                                    checkOut == null
                                        ? "--"
                                        : DateFormat("hh:mm a")
                                        .format(checkOut.time),
                                    style:
                                    const TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),

                          const SizedBox(height: 6),

                          /// LOCATION
                          Text(
                            "Location: ${dayPunches.first.latitude.toStringAsFixed(4)}, "
                                "${dayPunches.first.longitude.toStringAsFixed(4)}",
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          );
        },
      ),

    );
  }
}

