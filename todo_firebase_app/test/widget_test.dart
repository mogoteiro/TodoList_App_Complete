import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_firebase_app/main.dart';
import 'package:mockito/mockito.dart';

// Create a mock for FirebasePlatform
class MockFirebasePlatform extends Mock implements FirebasePlatform {}

void main() {
  // We need to ensure the binding is initialized.
  TestWidgetsFlutterBinding.ensureInitialized();

  // We'll use a mock for FirebasePlatform instead of the real one.
  late MockFirebasePlatform mockFirebasePlatform;

  // Before the tests, we'll set up the mock FirebasePlatform.
  setUp(() {
    mockFirebasePlatform = MockFirebasePlatform();
    Firebase.delegatePackingProperty = mockFirebasePlatform;
  });

  testWidgets('Todo list smoke test', (WidgetTester tester) async {
    // Use the fake firestore instance
    final firestore = FakeFirebaseFirestore();

    // Add a sample task to the fake database
    await firestore.collection('todos').add({
      'task': 'Test Task',
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MaterialApp(
        home: TodoListScreen(firestore: firestore),
      ),
    );

    // Let the stream load the data
    await tester.pumpAndSettle();

    // Verify that our task is displayed.
    expect(find.text('Test Task'), findsOneWidget);

    // Verify that the checkbox is not checked.
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });
}
