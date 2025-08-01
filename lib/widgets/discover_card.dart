// widgets/discover_card.dart
import 'package:flutter/material.dart';
import '../models/business.dart';
import '../screens/business_details_screen.dart';


class DiscoverCard extends StatelessWidget {
  final Business business;

  const DiscoverCard({Key? key, required this.business}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.amber[100],
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          'Discover: ${business.name}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${business.category} • ${business.location} • ⭐ ${business.averageRating.toStringAsFixed(1)}'),

        trailing: Icon(Icons.explore),
        onTap: () {
         Navigator.push(
         context,
         MaterialPageRoute(
         builder: (_) => BusinessDetailsScreen(business: business),
        ),
      );
        },

      ),
    );
  }
}
