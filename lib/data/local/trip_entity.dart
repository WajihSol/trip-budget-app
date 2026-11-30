import 'package:floor/floor.dart';
import '../../core/constants.dart';

@Entity(tableName: AppConstants.tripsTable)
class Trip {
  @PrimaryKey()
  final String id;
  final String userId;
  final String title;
  final String destination;
  final double budget;
  final String startDate;
  final int isSynced; // 0 = false, 1 = true

  Trip({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.budget,
    required this.startDate,
    this.isSynced = 0,
  });
}
