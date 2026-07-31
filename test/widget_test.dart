import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pelikuboxd/app.dart';
import 'package:pelikuboxd/providers/movie_provider.dart';

void main() {
  testWidgets('Pelikuboxd app loads successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MovieProvider(),
        child: const MovieApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Movies'), findsWidgets);
    expect(find.text('Favorites'), findsWidgets);
  });
}