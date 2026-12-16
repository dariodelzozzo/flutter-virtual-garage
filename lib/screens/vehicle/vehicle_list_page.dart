import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_create_page.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_details_page.dart';

class VehicleListPage extends StatefulWidget {
  const VehicleListPage({super.key});

  @override
  State<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends State<VehicleListPage> {
  final _vehicleRepository = VehicleRepository();

  // Kept in the state and not created inside build(): build() can run many
  // times, and each time it would read the DB again.
  late Future<List<Vehicle>> _vehicles;

  @override
  void initState() {
    super.initState();
    _vehicles = _vehicleRepository.getAllVehicles();
  }

  Future<void> _openCreatePage() async {
    // push() completes when the page is closed, with the value given to pop().
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const VehicleCreatePage()),
    );
    if (saved != true || !mounted) return;

    setState(() {
      _vehicles = _vehicleRepository.getAllVehicles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vehiclesTitle)),
      body: FutureBuilder<List<Vehicle>>(
        future: _vehicles,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _message(l10n.vehiclesLoadError);
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final vehicles = snapshot.data!;
          if (vehicles.isEmpty) {
            return _message(l10n.vehiclesEmpty);
          }
          return ListView.builder(
            // Extra space at the bottom, so the + button never covers a vehicle
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: vehicles.length,
            itemBuilder: (context, index) => _vehicleCard(vehicles[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreatePage,
        tooltip: l10n.vehicleAdd,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _message(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _vehicleCard(Vehicle vehicle) {
    final textTheme = Theme.of(context).textTheme;
    final brandAndModel =
        [vehicle.brand, vehicle.model].whereType<String>().join(' ');

    return Card(
      margin: const EdgeInsets.all(8),
      // Keeps the touch effect inside the rounded corners
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // TODO (Phase 2, step 2) Show the data of this vehicle
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => VehicleDetailsPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              const Image(width: 100, image: AssetImage('images/no_img.png')),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.name, style: textTheme.titleMedium),
                    if (vehicle.licensePlate != null)
                      Text(vehicle.licensePlate!),
                    if (brandAndModel.isNotEmpty)
                      Text(brandAndModel, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
