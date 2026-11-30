import 'dart:async';
import '../local/trip_dao.dart';
import '../local/trip_entity.dart';
import '../local/expense_entity.dart';
import '../remote/firestore_service.dart';

class TripRepository {
  final TripDao _tripDao;
  final FirestoreService _firestoreService;

  TripRepository(this._tripDao, this._firestoreService);

  // Trips
  Stream<List<Trip>> getTrips() {
    return _tripDao.getAllTrips();
  }

  Future<void> addTrip(Trip trip) async {
    // 1. Save Local
    await _tripDao.insertTrip(trip);

    // 2. Try Sync
    try {
      await _firestoreService.saveTrip(trip);
      await _tripDao.markTripAsSynced(trip.id);
    } catch (e) {
      // Ignore error, remains unsynced
      print('Sync failed for trip ${trip.id}: $e');
    }
  }

  // Expenses
  Stream<List<Expense>> getExpensesForTrip(String tripId) {
    return _tripDao.getExpensesForTrip(tripId);
  }

  Future<void> addExpense(Expense expense) async {
    // 1. Save Local
    await _tripDao.insertExpense(expense);

    // 2. Try Sync
    try {
      await _firestoreService.saveExpense(expense);
      await _tripDao.markExpenseAsSynced(expense.id);
    } catch (e) {
      print('Sync failed for expense ${expense.id}: $e');
    }
  }

  // Sync Logic
  Future<void> syncPendingData() async {
    // Trips
    final unsyncedTrips = await _tripDao.getUnsyncedTrips();
    for (final trip in unsyncedTrips) {
      try {
        await _firestoreService.saveTrip(trip);
        await _tripDao.markTripAsSynced(trip.id);
      } catch (e) {
        print('Sync retry failed for trip ${trip.id}: $e');
      }
    }

    // Expenses
    final unsyncedExpenses = await _tripDao.getUnsyncedExpenses();
    for (final expense in unsyncedExpenses) {
      try {
        await _firestoreService.saveExpense(expense);
        await _tripDao.markExpenseAsSynced(expense.id);
      } catch (e) {
        print('Sync retry failed for expense ${expense.id}: $e');
      }
    }
  }

  // Pull Changes Logic
  void startRemoteSync(String userId) {
    _firestoreService.getTrips(userId).listen((remoteTrips) async {
      for (final trip in remoteTrips) {
        await _tripDao.insertTrip(trip);
      }
    });
  }
}
