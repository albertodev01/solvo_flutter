// Just temporary for this placeholder project
// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';

// coverage:ignore-start
void main() {
  runApp(const MyApp());
}
// coverage:ignore-end

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Flutter Demo',
      home: Center(
        child: Text(
          'Flutter Demo Home Page',
        ),
      ),
    );
  }
}
