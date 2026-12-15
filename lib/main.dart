import 'package:material_ui/material_ui.dart';
import 'screens/vehicle/vehicle_list_page.dart';

void main() => runApp(const VirtualGarage());

class VirtualGarage extends StatelessWidget {
  const VirtualGarage({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Virtual Garage',
      theme: ThemeData(
        // Material 3 genera tutta la palette (primario, secondario, sfondi...)
        // partendo da un solo colore "seme".
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const VehicleListPage(),
    );
  }
}
