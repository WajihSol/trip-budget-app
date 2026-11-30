// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  TripDao? _tripDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `trips_table` (`id` TEXT NOT NULL, `userId` TEXT NOT NULL, `title` TEXT NOT NULL, `destination` TEXT NOT NULL, `budget` REAL NOT NULL, `startDate` TEXT NOT NULL, `isSynced` INTEGER NOT NULL, PRIMARY KEY (`id`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `expenses_table` (`id` TEXT NOT NULL, `tripId` TEXT NOT NULL, `title` TEXT NOT NULL, `amount` REAL NOT NULL, `category` TEXT NOT NULL, `isSynced` INTEGER NOT NULL, FOREIGN KEY (`tripId`) REFERENCES `trips_table` (`id`) ON UPDATE NO ACTION ON DELETE NO ACTION, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  TripDao get tripDao {
    return _tripDaoInstance ??= _$TripDao(database, changeListener);
  }
}

class _$TripDao extends TripDao {
  _$TripDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _tripInsertionAdapter = InsertionAdapter(
            database,
            'trips_table',
            (Trip item) => <String, Object?>{
                  'id': item.id,
                  'userId': item.userId,
                  'title': item.title,
                  'destination': item.destination,
                  'budget': item.budget,
                  'startDate': item.startDate,
                  'isSynced': item.isSynced
                },
            changeListener),
        _expenseInsertionAdapter = InsertionAdapter(
            database,
            'expenses_table',
            (Expense item) => <String, Object?>{
                  'id': item.id,
                  'tripId': item.tripId,
                  'title': item.title,
                  'amount': item.amount,
                  'category': item.category,
                  'isSynced': item.isSynced
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Trip> _tripInsertionAdapter;

  final InsertionAdapter<Expense> _expenseInsertionAdapter;

  @override
  Stream<List<Trip>> getAllTrips() {
    return _queryAdapter.queryListStream('SELECT * FROM trips_table',
        mapper: (Map<String, Object?> row) => Trip(
            id: row['id'] as String,
            userId: row['userId'] as String,
            title: row['title'] as String,
            destination: row['destination'] as String,
            budget: row['budget'] as double,
            startDate: row['startDate'] as String,
            isSynced: row['isSynced'] as int),
        queryableName: 'trips_table',
        isView: false);
  }

  @override
  Future<List<Trip>> getUnsyncedTrips() async {
    return _queryAdapter.queryList(
        'SELECT * FROM trips_table WHERE isSynced = 0',
        mapper: (Map<String, Object?> row) => Trip(
            id: row['id'] as String,
            userId: row['userId'] as String,
            title: row['title'] as String,
            destination: row['destination'] as String,
            budget: row['budget'] as double,
            startDate: row['startDate'] as String,
            isSynced: row['isSynced'] as int));
  }

  @override
  Future<void> markTripAsSynced(String id) async {
    await _queryAdapter.queryNoReturn(
        'UPDATE trips_table SET isSynced = 1 WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Stream<List<Expense>> getExpensesForTrip(String tripId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM expenses_table WHERE tripId = ?1',
        mapper: (Map<String, Object?> row) => Expense(
            id: row['id'] as String,
            tripId: row['tripId'] as String,
            title: row['title'] as String,
            amount: row['amount'] as double,
            category: row['category'] as String,
            isSynced: row['isSynced'] as int),
        arguments: [tripId],
        queryableName: 'expenses_table',
        isView: false);
  }

  @override
  Future<List<Expense>> getUnsyncedExpenses() async {
    return _queryAdapter.queryList(
        'SELECT * FROM expenses_table WHERE isSynced = 0',
        mapper: (Map<String, Object?> row) => Expense(
            id: row['id'] as String,
            tripId: row['tripId'] as String,
            title: row['title'] as String,
            amount: row['amount'] as double,
            category: row['category'] as String,
            isSynced: row['isSynced'] as int));
  }

  @override
  Future<void> markExpenseAsSynced(String id) async {
    await _queryAdapter.queryNoReturn(
        'UPDATE expenses_table SET isSynced = 1 WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<void> insertTrip(Trip trip) async {
    await _tripInsertionAdapter.insert(trip, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertExpense(Expense expense) async {
    await _expenseInsertionAdapter.insert(expense, OnConflictStrategy.replace);
  }
}
