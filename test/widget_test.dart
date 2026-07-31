import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/ui/pages/task/task_list_screen.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    setupLocator();
  });

  testWidgets('TaskListScreen muestra el AppBar con el workspace activo', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TaskListScreen())),
    );
    await tester.pump(); // deja correr la carga inicial (seed + fetch)

    expect(find.text('Tareas'), findsOneWidget);
  });
}