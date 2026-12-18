// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Virtual Garage'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get fieldRequired;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @vehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Vehicles'**
  String get vehiclesTitle;

  /// No description provided for @vehiclesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet.\nTap + to add the first one.'**
  String get vehiclesEmpty;

  /// No description provided for @vehiclesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vehicles.'**
  String get vehiclesLoadError;

  /// No description provided for @vehiclesArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived Vehicles'**
  String get vehiclesArchivedTitle;

  /// No description provided for @vehiclesArchivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived vehicles.'**
  String get vehiclesArchivedEmpty;

  /// No description provided for @vehicleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get vehicleAdd;

  /// No description provided for @vehicleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vehicle.'**
  String get vehicleLoadError;

  /// No description provided for @vehicleUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. The vehicle was not changed.'**
  String get vehicleUpdateError;

  /// No description provided for @vehicleArchivedAt.
  ///
  /// In en, this message translates to:
  /// **'Archived on'**
  String get vehicleArchivedAt;

  /// No description provided for @vehicleArchived.
  ///
  /// In en, this message translates to:
  /// **'Vehicle archived'**
  String get vehicleArchived;

  /// No description provided for @vehicleRestored.
  ///
  /// In en, this message translates to:
  /// **'Vehicle restored'**
  String get vehicleRestored;

  /// No description provided for @vehicleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Vehicle deleted'**
  String get vehicleDeleted;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// No description provided for @vehicleDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'All its documents will be deleted too. This cannot be undone.\n\nTo keep the history, for example after a sale, archive it instead.'**
  String get vehicleDeleteMessage;

  /// No description provided for @vehicleNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Vehicle'**
  String get vehicleNewTitle;

  /// No description provided for @vehicleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Vehicle'**
  String get vehicleEditTitle;

  /// No description provided for @vehicleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get vehicleName;

  /// No description provided for @vehicleNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Family car'**
  String get vehicleNameHint;

  /// No description provided for @vehicleLicensePlate.
  ///
  /// In en, this message translates to:
  /// **'License plate'**
  String get vehicleLicensePlate;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get vehicleType;

  /// No description provided for @vehicleBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get vehicleBrand;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleModel;

  /// No description provided for @vehicleRegistrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration date'**
  String get vehicleRegistrationDate;

  /// No description provided for @vehicleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vehicleNotes;

  /// No description provided for @vehicleSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the vehicle.'**
  String get vehicleSaveError;

  /// No description provided for @vehicleTypeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleTypeCar;

  /// No description provided for @vehicleTypeMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get vehicleTypeMotorcycle;

  /// No description provided for @vehicleTypeVan.
  ///
  /// In en, this message translates to:
  /// **'Van'**
  String get vehicleTypeVan;

  /// No description provided for @vehicleTypeCamper.
  ///
  /// In en, this message translates to:
  /// **'Motorhome'**
  String get vehicleTypeCamper;

  /// No description provided for @vehicleTypeBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get vehicleTypeBicycle;

  /// No description provided for @vehicleTypeKickScooter.
  ///
  /// In en, this message translates to:
  /// **'Kick scooter'**
  String get vehicleTypeKickScooter;

  /// No description provided for @vehicleTypeBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get vehicleTypeBoat;

  /// No description provided for @vehicleTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehicleTypeOther;

  /// No description provided for @vehicleTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get vehicleTabDetails;

  /// No description provided for @vehicleTabDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get vehicleTabDocuments;

  /// No description provided for @documentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents yet.\nTap + to add the first one, for example the insurance.'**
  String get documentsEmpty;

  /// No description provided for @documentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the documents.'**
  String get documentsLoadError;

  /// No description provided for @documentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get documentAdd;

  /// No description provided for @documentNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Document'**
  String get documentNewTitle;

  /// No description provided for @documentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Document'**
  String get documentEditTitle;

  /// No description provided for @documentLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the document.'**
  String get documentLoadError;

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get documentType;

  /// No description provided for @documentName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get documentName;

  /// No description provided for @documentDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get documentDueDate;

  /// No description provided for @documentIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get documentIssueDate;

  /// No description provided for @documentNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get documentNumber;

  /// No description provided for @documentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get documentAmount;

  /// No description provided for @documentNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get documentNotes;

  /// No description provided for @documentSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the document.'**
  String get documentSaveError;

  /// No description provided for @documentDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get documentDeleteMessage;

  /// No description provided for @documentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Document deleted'**
  String get documentDeleted;

  /// No description provided for @documentDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the document.'**
  String get documentDeleteError;

  /// No description provided for @documentRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get documentRenew;

  /// No description provided for @documentRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew Document'**
  String get documentRenewTitle;

  /// No description provided for @documentRenewed.
  ///
  /// In en, this message translates to:
  /// **'Document renewed. The old one is in the history.'**
  String get documentRenewed;

  /// No description provided for @documentArchivedAt.
  ///
  /// In en, this message translates to:
  /// **'Archived on'**
  String get documentArchivedAt;

  /// No description provided for @documentHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get documentHistory;

  /// No description provided for @documentHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived documents.'**
  String get documentHistoryEmpty;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount. Example: 450.50'**
  String get amountInvalid;

  /// No description provided for @dueNone.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get dueNone;

  /// No description provided for @dueValid.
  ///
  /// In en, this message translates to:
  /// **'Expires on {date}'**
  String dueValid(String date);

  /// No description provided for @dueExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired on {date}'**
  String dueExpired(String date);

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expires today} =1{Expires tomorrow} other{Expires in {days} days}} · {date}'**
  String dueSoon(int days, String date);

  /// No description provided for @documentTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get documentTypeInsurance;

  /// No description provided for @documentTypeRoadTax.
  ///
  /// In en, this message translates to:
  /// **'Road tax'**
  String get documentTypeRoadTax;

  /// No description provided for @documentTypeInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get documentTypeInspection;

  /// No description provided for @documentTypeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration certificate'**
  String get documentTypeRegistration;

  /// No description provided for @documentTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get documentTypeOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
