import 'package:flutter/material.dart';
import '../models/user.dart';

class NotificationScreen extends StatelessWidget {
  final User user;
  const NotificationScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.favorite)), title: Text('Welcome!'), subtitle: Text('Your account is ready.'))),
          Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.comment)), title: Text('Comments'), subtitle: Text('Open a post to view its comments.'))),
        ],
      );
}
