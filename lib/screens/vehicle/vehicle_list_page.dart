import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_form_page.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_details_page.dart';

/// List of the vehicles in use or, with [archived], of the archived ones.
class VehicleListPage extends StatefulWidget {
  const VehicleListPage({super.key, this.archived = false});

  final bool archived;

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
    _vehicles = _loadVehicles();
  }

  Future<List<Vehicle>> _loadVehicles() {
    return widget.archived
        ? _vehicleRepository.getArchivedVehicles()
        : _vehicleRepository.getActiveVehicles();
  }

  Future<void> _openFormPage() async {
    // push() completes when the page is closed, with the value given to pop().
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const VehicleFormPage()),
    );
    if (saved == true) _reload();
  }

  Future<void> _openDetailsPage(Vehicle vehicle) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDetailsPage(vehicleId: vehicle.id!),
      ),
    );
    // The vehicle may have been edited, archived or deleted from there.
    _reload();
  }

  Future<void> _openArchivedPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VehicleListPage(archived: true),
      ),
    );
    // Some vehicles may have been restored from there.
    _reload();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _vehicles = _loadVehicles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.archived ? l10n.vehiclesArchivedTitle : l10n.vehiclesTitle,
        ),
        actions: [
          if (!widget.archived)
            IconButton(
              onPressed: _openArchivedPage,
              tooltip: l10n.vehiclesArchivedTitle,
              icon: const Icon(Icons.inventory_2_outlined),
            ),
        ],
      ),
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
            return _message(
              widget.archived ? l10n.vehiclesArchivedEmpty : l10n.vehiclesEmpty,
            );
          }
          return ListView.builder(
            // Extra space at the bottom, so the + button never covers a vehicle
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: vehicles.length,
            itemBuilder: (context, index) => _vehicleCard(vehicles[index]),
          );
        },
      ),
      floatingActionButton: widget.archived
          ? null
          : FloatingActionButton(
              onPressed: _openFormPage,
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
        onTap: () => _openDetailsPage(vehicle),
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
