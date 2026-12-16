import 'package:material_ui/material_ui.dart';
import 'package:virtual_garage/domain/models/vehicle.dart';
import 'package:virtual_garage/domain/models/vehicle_type.dart';
import 'package:virtual_garage/domain/repository/vehicle_repository.dart';
import 'package:virtual_garage/domain/repository/vehicle_type_repository.dart';
import 'package:virtual_garage/l10n/app_localizations.dart';
import 'package:virtual_garage/screens/vehicle/vehicle_type_label.dart';
import 'package:virtual_garage/widgets/date_field.dart';
import 'package:virtual_garage/widgets/form_helpers.dart';

/// Form to add a vehicle, or to edit the given one.
/// Closes with `true` when the vehicle is saved.
class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key, this.vehicle});

  /// The vehicle to edit, or null to add a new one.
  final Vehicle? vehicle;

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  // Gives access to the Form from outside, to validate all its fields at once.
  final _formKey = GlobalKey<FormState>();

  // A controller holds the text of a field.
  final _nameController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _notesController = TextEditingController();

  late final Future<List<VehicleType>> _vehicleTypes;
  int? _vehicleTypeId;
  DateTime? _registrationDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _vehicleTypes = VehicleTypeRepository().getAllVehicleTypes();

    // When editing, start from the current data.
    final vehicle = widget.vehicle;
    if (vehicle != null) {
      _nameController.text = vehicle.name;
      _licensePlateController.text = vehicle.licensePlate ?? '';
      _brandController.text = vehicle.brand ?? '';
      _modelController.text = vehicle.model ?? '';
      _notesController.text = vehicle.notes ?? '';
      _vehicleTypeId = vehicle.vehicleTypeId;
      _registrationDate = vehicle.registrationDate;
    }
  }

  // Controllers must be released when the page is closed.
  @override
  void dispose() {
    _nameController.dispose();
    _licensePlateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Disables the button, so a double tap cannot save the vehicle twice.
    setState(() => _saving = true);

    final oldVehicle = widget.vehicle;
    final vehicle = Vehicle(
      // Not in the form: keep the values of the vehicle we are editing.
      id: oldVehicle?.id,
      createDate: oldVehicle?.createDate,
      archivedAt: oldVehicle?.archivedAt,
      vehicleTypeId: _vehicleTypeId,
      name: _nameController.text.trim(),
      licensePlate: textOrNull(_licensePlateController)?.toUpperCase(),
      brand: textOrNull(_brandController),
      model: textOrNull(_modelController),
      registrationDate: _registrationDate,
      notes: textOrNull(_notesController),
    );

    try {
      if (oldVehicle == null) {
        await VehicleRepository().insertVehicle(vehicle);
      } else {
        await VehicleRepository().updateVehicle(vehicle);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).vehicleSaveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.vehicle == null ? l10n.vehicleNewTitle : l10n.vehicleEditTitle,
        ),
        leading: const CloseButton(),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Scrolls when the keyboard covers part of the page
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.vehicleName,
                  hintText: l10n.vehicleNameHint,
                ),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                // Updates the error message while the user is typing
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) => validateRequired(context, value),
              ),
              gap,
              TextFormField(
                controller: _licensePlateController,
                decoration:
                    InputDecoration(labelText: l10n.vehicleLicensePlate),
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                textInputAction: TextInputAction.next,
              ),
              gap,
              FutureBuilder<List<VehicleType>>(
                future: _vehicleTypes,
                builder: (context, snapshot) {
                  // Until the types are loaded the list is empty, and Flutter
                  // shows the field as disabled.
                  final types = snapshot.data ?? [];
                  return DropdownButtonFormField<int>(
                    // Keeps long names inside the width of the field
                    isExpanded: true,
                    initialValue: _vehicleTypeId,
                    decoration: InputDecoration(labelText: l10n.vehicleType),
                    items: [
                      for (final type in types)
                        DropdownMenuItem(
                          value: type.id,
                          child: Text(vehicleTypeLabel(l10n, type)),
                        ),
                    ],
                    onChanged: (id) => _vehicleTypeId = id,
                  );
                },
              ),
              gap,
              TextFormField(
                controller: _brandController,
                decoration: InputDecoration(labelText: l10n.vehicleBrand),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              gap,
              TextFormField(
                controller: _modelController,
                decoration: InputDecoration(labelText: l10n.vehicleModel),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              ),
              gap,
              DateField(
                label: l10n.vehicleRegistrationDate,
                value: _registrationDate,
                onChanged: (date) => setState(() => _registrationDate = date),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              ),
              gap,
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.vehicleNotes),
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
