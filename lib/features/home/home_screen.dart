import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/local/trip_entity.dart';
import '../auth/auth_provider.dart';
import 'trip_card.dart';
import 'add_trip_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = Provider.of<TripRepository>(context, listen: false);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        repo.startRemoteSync(auth.user!.uid);
        repo.syncPendingData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tripRepo = Provider.of<TripRepository>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<Trip>>(
        stream: tripRepo.getTrips(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No trips yet. Add one!'));
          }
          final trips = snapshot.data!;
          return ListView.builder(
            itemCount: trips.length,
            itemBuilder: (context, index) {
              return TripCard(trip: trips[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const AddTripSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
