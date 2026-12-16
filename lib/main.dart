import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/vehicle/vehicle_list_page.dart';

void main() => runApp(const VirtualGarage());

class VirtualGarage extends StatelessWidget {
  const VirtualGarage({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Our texts, plus the ones built into Flutter (date picker, tooltips...).
      // Do not use AppLocalizations.localizationsDelegates: it refers to the
      // old Material library, not to material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // The phone language is used if supported, otherwise the first one (en).
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        // Material 3 generates the whole palette (primary, secondary, surfaces...)
        // from a single "seed" color.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const VehicleListPage(),
    );
  }
}
