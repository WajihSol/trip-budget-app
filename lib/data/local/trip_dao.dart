import 'package:floor/floor.dart';
import 'trip_entity.dart';
import 'expense_entity.dart';
import '../../core/constants.dart';

@dao
abstract class TripDao {
  // Trip Operations
  @Query('SELECT * FROM ${AppConstants.tripsTable}')
  Stream<List<Trip>> getAllTrips();

  @Query('SELECT * FROM ${AppConstants.tripsTable} WHERE isSynced = 0')
  Future<List<Trip>> getUnsyncedTrips();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertTrip(Trip trip);

  @Query('UPDATE ${AppConstants.tripsTable} SET isSynced = 1 WHERE id = :id')
  Future<void> markTripAsSynced(String id);

  // Expense Operations
  @Query('SELECT * FROM ${AppConstants.expensesTable} WHERE tripId = :tripId')
  Stream<List<Expense>> getExpensesForTrip(String tripId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertExpense(Expense expense);

  @Query('SELECT * FROM ${AppConstants.expensesTable} WHERE isSynced = 0')
  Future<List<Expense>> getUnsyncedExpenses();

  @Query('UPDATE ${AppConstants.expensesTable} SET isSynced = 1 WHERE id = :id')
  Future<void> markExpenseAsSynced(String id);
}
