import 'package:flutter/material.dart';
import 'screens/vehicle/vehicle_list_page.dart';
import 'package:flutter/widgets.dart';
import 'database/DatabaseService.dart';

void main() => runApp(VirtualGarage());

class VirtualGarage extends StatelessWidget {
  const VirtualGarage({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    DatabaseService helper = DatabaseService();
    // TODO Remove me!!!
    helper.testDb();
    return MaterialApp(
      title: 'Virtual Garage',
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: VehicleListPage(),
    );
  }
}
