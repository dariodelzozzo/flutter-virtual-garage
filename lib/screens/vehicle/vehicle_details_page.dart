import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/models/vehicle_type.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_form_page.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_type_label.dart';

class VehicleDetailsPage extends StatefulWidget {
  const VehicleDetailsPage({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  State<VehicleDetailsPage> createState() => _VehicleDetailsPageState();
}

class _VehicleDetailsPageState extends State<VehicleDetailsPage> {
  late Future<(Vehicle, VehicleType?)> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  /// Reads the vehicle and its type. The result is a record: two values
  /// returned together, without creating a class just for them.
  Future<(Vehicle, VehicleType?)> _loadDetails() async {
    final vehicle = await VehicleRepository().getVehicleById(widget.vehicleId);
    if (vehicle == null) {
      throw StateError('Vehicle ${widget.vehicleId} not found');
    }

    final typeId = vehicle.vehicleTypeId;
    final type = typeId == null
        ? null
        : await VehicleTypeRepository().getVehicleTypeById(typeId);
    return (vehicle, type);
  }

  Future<void> _openFormPage(Vehicle vehicle) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => VehicleFormPage(vehicle: vehicle)),
    );
    if (saved != true || !mounted) return;

    setState(() {
      _details = _loadDetails();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FutureBuilder<(Vehicle, VehicleType?)>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.vehicleLoadError)),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final (vehicle, type) = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text(vehicle.name),
            actions: [
              IconButton(
                onPressed: () => _openFormPage(vehicle),
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit),
              ),
            ],
          ),
          body: _detailsList(vehicle, type),
        );
      },
    );
  }

  Widget _detailsList(Vehicle vehicle, VehicleType? type) {
    final l10n = AppLocalizations.of(context);
    final registrationDate = vehicle.registrationDate;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        const Image(height: 160, image: AssetImage('images/no_img.png')),
        const SizedBox(height: 16),
        _detail(
          Icons.category,
          l10n.vehicleType,
          type == null ? null : vehicleTypeLabel(l10n, type),
        ),
        _detail(Icons.pin, l10n.vehicleLicensePlate, vehicle.licensePlate),
        _detail(Icons.factory, l10n.vehicleBrand, vehicle.brand),
        _detail(Icons.sell, l10n.vehicleModel, vehicle.model),
        _detail(
          Icons.calendar_today,
          l10n.vehicleRegistrationDate,
          registrationDate == null
              ? null
              : MaterialLocalizations.of(context)
                  .formatCompactDate(registrationDate),
        ),
        _detail(Icons.notes, l10n.vehicleNotes, vehicle.notes),
      ],
    );
  }

  /// A row with a single detail. The ones not filled in show a dash.
  Widget _detail(IconData icon, String label, String? value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value ?? '—'),
    );
  }
}
