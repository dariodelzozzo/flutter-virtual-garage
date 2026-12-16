import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/models/vehicle_type.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/document/document_list_tab.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_form_page.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_type_label.dart';
import 'package:virtual_garage/widgets/confirm_delete.dart';
import 'package:virtual_garage/widgets/detail_row.dart';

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
      MaterialPageRoute(
          builder: (context) => VehicleFormPage(vehicle: vehicle)),
    );
    if (saved != true || !mounted) return;

    setState(() {
      _details = _loadDetails();
    });
  }

  Future<void> _setArchived(Vehicle vehicle, bool archived) async {
    final l10n = AppLocalizations.of(context);
    vehicle.archivedAt = archived ? DateTime.now() : null;
    await _runAndClose(
      () => VehicleRepository().updateVehicle(vehicle),
      archived ? l10n.vehicleArchived : l10n.vehicleRestored,
    );
  }

  Future<void> _delete(Vehicle vehicle) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await confirmDelete(
      context,
      name: vehicle.name,
      message: l10n.vehicleDeleteMessage,
    );
    if (!confirmed || !mounted) return;

    await _runAndClose(
      () => VehicleRepository().deleteVehicle(vehicle.id!),
      l10n.vehicleDeleted,
    );
  }

  /// Runs a DB operation, then goes back to the list showing [message].
  Future<void> _runAndClose(
    Future<void> Function() operation,
    String message,
  ) async {
    // Shows the messages above all the pages, so they stay visible after pop().
    final messenger = ScaffoldMessenger.of(context);
    try {
      await operation();
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on Exception {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).vehicleUpdateError)),
      );
      // Show again what is really saved in the DB.
      setState(() {
        _details = _loadDetails();
      });
    }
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
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(vehicle.name),
              bottom: TabBar(
                tabs: [
                  Tab(text: l10n.vehicleTabDetails),
                  Tab(text: l10n.vehicleTabDocuments),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () => _openFormPage(vehicle),
                  tooltip: l10n.edit,
                  icon: const Icon(Icons.edit),
                ),
                _menu(vehicle),
              ],
            ),
            body: TabBarView(
              children: [
                _detailsList(vehicle, type),
                DocumentListTab(vehicleId: vehicle.id!),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Menu with the less frequent actions (the three dots).
  Widget _menu(Vehicle vehicle) {
    final l10n = AppLocalizations.of(context);
    final isArchived = vehicle.archivedAt != null;

    return PopupMenuButton<void>(
      itemBuilder: (context) => [
        PopupMenuItem(
          onTap: () => _setArchived(vehicle, !isArchived),
          child: Text(isArchived ? l10n.restore : l10n.archive),
        ),
        PopupMenuItem(
          onTap: () => _delete(vehicle),
          child: Text(l10n.delete),
        ),
      ],
    );
  }

  Widget _detailsList(Vehicle vehicle, VehicleType? type) {
    final l10n = AppLocalizations.of(context);
    final registrationDate = vehicle.registrationDate;
    final archivedAt = vehicle.archivedAt;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        const Image(height: 160, image: AssetImage('images/no_img.png')),
        const SizedBox(height: 16),
        if (archivedAt != null)
          DetailRow(
            icon: Icons.inventory_2_outlined,
            label: l10n.vehicleArchivedAt,
            value:
                MaterialLocalizations.of(context).formatCompactDate(archivedAt),
          ),
        DetailRow(
          icon: Icons.category,
          label: l10n.vehicleType,
          value: type == null ? null : vehicleTypeLabel(l10n, type),
        ),
        DetailRow(
            icon: Icons.pin,
            label: l10n.vehicleLicensePlate,
            value: vehicle.licensePlate),
        DetailRow(
            icon: Icons.factory,
            label: l10n.vehicleBrand,
            value: vehicle.brand),
        DetailRow(
            icon: Icons.sell, label: l10n.vehicleModel, value: vehicle.model),
        DetailRow(
          icon: Icons.calendar_today,
          label: l10n.vehicleRegistrationDate,
          value: registrationDate == null
              ? null
              : MaterialLocalizations.of(context)
                  .formatCompactDate(registrationDate),
        ),
        DetailRow(
            icon: Icons.notes, label: l10n.vehicleNotes, value: vehicle.notes),
      ],
    );
  }
}
