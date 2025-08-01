import 'package:flutter/material.dart';
import '../models/business.dart';
import '../screens/business_details_screen.dart';

class BusinessCard extends StatelessWidget {
  final Business business;

  const BusinessCard({Key? key, required this.business}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BusinessDetailsScreen(business: business),
          ),
        );
      },
      child: Card(
        elevation: 4,
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          title: Text(business.name),
          subtitle: Text(business.location),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, color: Colors.orangeAccent, size: 18),
              Text('${business.averageRating.toStringAsFixed(1)} ⭐'),

            ],
          ),
        ),
      ),
    );
  }
}
