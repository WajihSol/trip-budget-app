import 'package:flutter/material.dart';
import '../../data/local/trip_entity.dart';
import '../../core/utils.dart';
import '../details/trip_detail_screen.dart';

class TripCard extends StatelessWidget {
  final Trip trip;

  const TripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip)),
          );
        },
        leading: CircleAvatar(child: Text(trip.title[0].toUpperCase())),
        title: Text(trip.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${trip.destination} • ${trip.startDate}'),
            Text('Budget: ${AppUtils.formatCurrency(trip.budget)}'),
          ],
        ),
        trailing: trip.isSynced == 1
            ? const Icon(Icons.cloud_done, color: Colors.green)
            : const Icon(Icons.cloud_off, color: Colors.grey),
      ),
    );
  }
}
