import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../local/trip_entity.dart';
import '../local/expense_entity.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Trips
  Future<void> saveTrip(Trip trip) async {
    await _db.collection(AppConstants.tripsTable).doc(trip.id).set({
      'userId': trip.userId,
      'title': trip.title,
      'destination': trip.destination,
      'budget': trip.budget,
      'startDate': trip.startDate,
    });
  }

  Future<void> deleteTrip(String tripId) async {
    await _db.collection(AppConstants.tripsTable).doc(tripId).delete();
  }

  Stream<List<Trip>> getTrips(String userId) {
    return _db
        .collection(AppConstants.tripsTable)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Trip(
              id: doc.id,
              userId: data['userId'],
              title: data['title'],
              destination: data['destination'],
              budget: (data['budget'] as num).toDouble(),
              startDate: data['startDate'],
              isSynced: 1, // Remote ones are always synced
            );
          }).toList();
        });
  }

  // Expenses
  Future<void> saveExpense(Expense expense) async {
    await _db.collection(AppConstants.expensesTable).doc(expense.id).set({
      'tripId': expense.tripId,
      'title': expense.title,
      'amount': expense.amount,
      'category': expense.category,
    });
  }

  Stream<List<Expense>> getExpensesForTrip(String tripId) {
    return _db
        .collection(AppConstants.expensesTable)
        .where('tripId', isEqualTo: tripId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Expense(
              id: doc.id,
              tripId: data['tripId'],
              title: data['title'],
              amount: (data['amount'] as num).toDouble(),
              category: data['category'],
              isSynced: 1,
            );
          }).toList();
        });
  }
}
