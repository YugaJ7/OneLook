class TodayDoseItem {
  final String docId;
  final String name;
  final String form;
  final bool isMedication;
  final String meal;
  final int amount;
  final bool? reminderBefore;
  final bool? reminderAfter;
  final int doseIndex;
  final String time;
  final bool isChecked;
  final int dayIndex;

  TodayDoseItem({
    required this.docId,
    required this.name,
    required this.form,
    this.isMedication = false,
    required this.meal,
    required this.amount,
    this.reminderBefore,
    this.reminderAfter,
    required this.doseIndex,
    required this.time,
    required this.isChecked,
    required this.dayIndex,
  });

  TodayDoseItem copyWith({required bool isChecked}) => TodayDoseItem(
        docId: docId,
        name: name,
        form: form,
        isMedication: isMedication,
        meal: meal,
        amount: amount,
        reminderBefore: reminderBefore,
        reminderAfter: reminderAfter,
        doseIndex: doseIndex,
        time: time,
        isChecked: isChecked,
        dayIndex: dayIndex,
      );
}
