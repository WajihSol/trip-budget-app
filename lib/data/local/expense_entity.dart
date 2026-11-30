import 'package:floor/floor.dart';
import '../../core/constants.dart';
import 'trip_entity.dart';

@Entity(
  tableName: AppConstants.expensesTable,
  foreignKeys: [
    ForeignKey(childColumns: ['tripId'], parentColumns: ['id'], entity: Trip),
  ],
)
class Expense {
  @PrimaryKey()
  final String id;
  final String tripId;
  final String title;
  final double amount;
  final String category;
  final int isSynced;

  Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.category,
    this.isSynced = 0,
  });
}
