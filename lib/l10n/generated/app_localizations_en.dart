// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get signOut => 'Sign out';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navWaiter => 'Waiter';

  @override
  String get navKitchen => 'Kitchen';

  @override
  String get navCashier => 'Cashier';

  @override
  String get navSupplies => 'Supplies';

  @override
  String get navPurchasing => 'Purchasing';

  @override
  String get navUtensils => 'Utensils';

  @override
  String get navUsers => 'Users';

  @override
  String get navRoles => 'Roles & permissions';

  @override
  String get navTables => 'Tables';

  @override
  String get navMenuAdmin => 'Menu';

  @override
  String get navOrders => 'Orders';

  @override
  String get navReservations => 'Reservations';

  @override
  String get navReports => 'Reports';

  @override
  String get navAttendanceAdmin => 'Attendance';

  @override
  String get navAttendanceMap => 'Attendance map';

  @override
  String get navMyAttendance => 'My attendance';

  @override
  String get navGenerateQr => 'Generate QR';

  @override
  String get navScanQr => 'Scan attendance';

  @override
  String get navRestrictions => 'Restrictions';

  @override
  String get navAudit => 'Audit';

  @override
  String get navSettings => 'Settings';

  @override
  String get navSectionHome => 'HOME';

  @override
  String get navSectionOperations => 'OPERATIONS';

  @override
  String get navSectionAdministration => 'ADMINISTRATION';

  @override
  String get navSectionInformation => 'INFORMATION';

  @override
  String get navSectionSystem => 'SYSTEM';

  @override
  String get navSectionMyWork => 'MY WORK';

  @override
  String get navSectionMyAccount => 'MY ACCOUNT';

  @override
  String get navGroupService => 'Service and kitchen';

  @override
  String get navGroupInventory => 'Inventory and supply';

  @override
  String get navGroupPeople => 'Staff and permissions';

  @override
  String get navGroupAttendance => 'Attendance and terminals';

  @override
  String get navGroupSecurity => 'Security and audit';

  @override
  String get roleSuperadmin => 'Super administrator';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleMesero => 'Waiter';

  @override
  String get roleCocina => 'Kitchen';

  @override
  String get roleCajero => 'Cashier';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in with your staff account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'email@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get forgotPasswordLink => 'Forgot your password?';

  @override
  String get forgotSentTitle => 'Check your email';

  @override
  String get forgotSentSubtitle => 'Request sent.';

  @override
  String get forgotSentBody =>
      'Firebase accepted the request. If the email is registered, you will receive the link to set your password within a few minutes (check spam too).';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotSubtitle => 'We will send you a link to set a new one.';

  @override
  String get sendLink => 'Send link';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyBody(String email) {
    return 'To sign in you need to verify $email. Open the link we sent you (check spam too) and then tap “I verified”.';
  }

  @override
  String get verifyDone => 'I verified';

  @override
  String get verifyNotYet =>
      'It does not appear as verified yet. Open the link in the email.';

  @override
  String get verifyResend => 'Resend verification email';

  @override
  String get verifyResendPassword => 'Resend password link';

  @override
  String get accessNoProfile =>
      'Your account has no assigned profile. Contact the administrator.';

  @override
  String get accessInactive =>
      'Your account is deactivated. Contact the administrator.';

  @override
  String get accessNoSection => 'You do not have access to this section.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Personal preferences for your account. They do not affect other users or the restaurant data.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceHint =>
      'Choose how the app looks on this device and in your next sign-ins.';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeSystemHint => 'Follows the device mode';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint =>
      'Interface language. Names and recorded data are not translated.';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsCountryCurrency => 'Country and currency';

  @override
  String get settingsCountryCurrencyHint =>
      'Currency only changes how amounts are presented: stored prices remain in soles (S/).';

  @override
  String get settingsCountry => 'Country';

  @override
  String get settingsCurrency => 'Display currency';

  @override
  String get countryPe => 'Peru';

  @override
  String get countryUs => 'United States';

  @override
  String get countryEu => 'Eurozone';

  @override
  String get currencyPen => 'Peruvian sol (S/)';

  @override
  String get currencyUsd => 'US dollar (\$)';

  @override
  String get currencyEur => 'Euro (€)';

  @override
  String settingsSuggestion(String language, String country, String currency) {
    return 'Suggested by your device: $language, $country, $currency.';
  }

  @override
  String get settingsUseSuggestion => 'Use suggestion';

  @override
  String get settingsApproxNote =>
      'With a currency other than the sol, amounts show the original value in S/ and, in parentheses, an approximate, informational equivalent.';

  @override
  String get settingsSave => 'Save changes';

  @override
  String get settingsSaved => 'Preferences saved.';

  @override
  String settingsSavedLocalOnly(String error) {
    return 'Applied on this device, but they could not be synced: $error';
  }

  @override
  String get settingsUnsaved => 'You have unsaved changes.';

  @override
  String get settingsDiscard => 'Discard';

  @override
  String get ratesTitle => 'Exchange rates';

  @override
  String get ratesHint =>
      'Reference values from Frankfurter (frankfurter.dev), free to use and keyless. They are informational only: they do not change prices or records.';

  @override
  String get ratesRefresh => 'Refresh';

  @override
  String get ratesLoading => 'Fetching exchange rates…';

  @override
  String ratesOneUnit(String from) {
    return '1 $from equals';
  }

  @override
  String ratesAsOf(String date) {
    return 'Rate of $date';
  }

  @override
  String ratesCheckedAt(String date) {
    return 'Checked on $date';
  }

  @override
  String get ratesStale =>
      'Could not refresh. Showing the last available data.';

  @override
  String get ratesUnavailable =>
      'Exchange rates are not available right now and there is no saved data. The app keeps working normally.';

  @override
  String get ratesUnavailableOffline =>
      'Offline or the service is not responding.';

  @override
  String get adminPedidosHoy => 'Orders today';

  @override
  String get adminPedidosAbiertos => 'Open orders';

  @override
  String get adminMesasOcupadas => 'Occupied tables';

  @override
  String get adminLugar => 'Place';

  @override
  String get adminResponsable => 'Responsible';

  @override
  String get adminProductos => 'Items';

  @override
  String get adminEstado => 'Status';

  @override
  String get adminPermisosDelRol => 'Role permissions';

  @override
  String get attendanceHoy => 'Today';

  @override
  String get attendanceHistorial => 'History';

  @override
  String get attendanceHorarios => 'Schedules';

  @override
  String get attendanceCorrecciones => 'Corrections';

  @override
  String get attendanceTrabajador => 'Employee';

  @override
  String get attendanceTodos => 'All';

  @override
  String get attendanceTodas => 'All';

  @override
  String get attendanceTardanzas => 'Late arrivals';

  @override
  String get attendanceRegularizadas => 'Regularized';

  @override
  String get attendanceJornadasAbiertas => 'Open shifts';

  @override
  String get attendanceSinRegistros => 'No records.';

  @override
  String get attendanceRegularizar => 'Regularize';

  @override
  String get attendanceNuevoHorario => 'New schedule';

  @override
  String get attendanceNoHayHorariosConfigurados => 'No schedules configured.';

  @override
  String get attendanceRespuestaAlTrabajador => 'Reply to the employee';

  @override
  String get attendanceEnviar => 'Send';

  @override
  String get attendanceSinSolicitudes => 'No requests.';

  @override
  String get attendanceAprobar => 'Approve';

  @override
  String get attendanceRechazar => 'Reject';

  @override
  String get attendanceRestaurante => 'Restaurant';

  @override
  String get attendanceCerrar => 'Close';

  @override
  String get attendanceEntrada => 'Clock-in';

  @override
  String get attendanceSalida => 'Clock-out';

  @override
  String get attendanceTodasLasFechas => 'All dates';

  @override
  String get attendanceDepurarUbicaciones => 'Purge locations';

  @override
  String get attendanceDepurar => 'Purge';

  @override
  String get attendanceLatitud => 'Latitude';

  @override
  String get attendanceLongitud => 'Longitude';

  @override
  String get attendanceRadioMetros => 'Radius (meters)';

  @override
  String get attendancePrivacidad => 'Privacy';

  @override
  String get attendanceDepurarUbicacionesAntiguas => 'Purge old locations';

  @override
  String get attendanceEscanearQrDeAsistencia => 'Scan attendance QR';

  @override
  String get attendanceMostrarQrDeAsistencia => 'Show attendance QR';

  @override
  String get attendanceTuRolNoPuedeGenerar =>
      'Your role cannot generate the attendance QR.';

  @override
  String get attendanceRenovarAhora => 'Renew now';

  @override
  String get attendanceTuRolNoRegistraAsistencia =>
      'Your role does not clock in with a QR.';

  @override
  String get attendanceAbrirAjustes => 'Open settings';

  @override
  String get attendanceFecha => 'Date';

  @override
  String get attendanceEntradaYSalida => 'Clock-in and clock-out';

  @override
  String get attendanceMotivo => 'Reason';

  @override
  String get attendanceEntradaHoraDeLima => 'Clock-in (Lima time)';

  @override
  String get attendanceSalidaOpcional => 'Clock-out (optional)';

  @override
  String get attendanceMotivoObligatorio => 'Reason (required)';

  @override
  String get attendanceNombreDelTurno => 'Shift name';

  @override
  String get attendanceInicio => 'Start';

  @override
  String get attendanceFin => 'End';

  @override
  String get attendanceToleranciaMinutos => 'Grace period (minutes)';

  @override
  String get attendanceActivo => 'Active';

  @override
  String get attendanceHorarioAsignado => 'Assigned schedule';

  @override
  String get attendanceSinHorario => 'No schedule';

  @override
  String get auditSinActividadRegistrada => 'No activity recorded.';

  @override
  String get cashierAbrirCaja => 'Open cash register';

  @override
  String get cashierFondoInicialEnEfectivoS => 'Opening cash float (S/)';

  @override
  String get cashierCajaAbierta => 'Cash register open';

  @override
  String get cashierRegistrarIngreso => 'Record income';

  @override
  String get cashierRegistrarEgreso => 'Record expense';

  @override
  String get cashierCerrarCaja => 'Close cash register';

  @override
  String get cashierMovimientosDeLaCaja => 'Cash register movements';

  @override
  String get cashierSinIngresosNiEgresosRegistrados =>
      'No income or expenses recorded.';

  @override
  String get cashierCobrar => 'Charge';

  @override
  String get cashierPedidosEntregadosEnMesaAl =>
      'Orders delivered to the table. Once paid, the table is freed.';

  @override
  String get cashierIrACaja => 'Go to Cashier';

  @override
  String get cashierNoHayPedidosEntregadosPor =>
      'There are no delivered orders waiting to be paid.';

  @override
  String get cashierVentas => 'Sales';

  @override
  String get cashierPedidosCobradosHorasDeLima => 'Paid orders. Lima time.';

  @override
  String get cashierTotalVendido => 'Total sold';

  @override
  String get cashierNoHayVentasEnEste => 'No sales in this period.';

  @override
  String get cashierHistorialDeCajas => 'Cash register history';

  @override
  String get cashierMontoS => 'Amount (S/)';

  @override
  String get cashierConcepto => 'Description';

  @override
  String get cashierEfectivoContadoS => 'Cash counted (S/)';

  @override
  String get cashierEfectivoRecibidoS => 'Cash received (S/)';

  @override
  String get inventoryProveedores => 'Suppliers';

  @override
  String get inventoryNoSeBorranSeDesactivan =>
      'They are not deleted: they are deactivated to keep the purchase history.';

  @override
  String get inventoryNuevoProveedor => 'New supplier';

  @override
  String get inventoryEditar => 'Edit';

  @override
  String get inventoryAlRecibirUnaCompraEl =>
      'Receiving a purchase raises the stock and updates each supply\'s cost.';

  @override
  String get inventoryNuevaCompra => 'New purchase';

  @override
  String get inventoryRecibirCompra => 'Receive purchase';

  @override
  String get inventoryStockActualElStockSolo =>
      'Current stock. Stock only changes with a movement.';

  @override
  String get inventoryNuevoInsumo => 'New supply';

  @override
  String get inventoryNoHayInsumosParaMostrar => 'No supplies to show.';

  @override
  String get inventoryCosto => 'Cost';

  @override
  String get inventoryMovimientos => 'Movements';

  @override
  String get inventoryRecetas => 'Recipes';

  @override
  String get inventoryNoHayPlatosEnLa => 'There are no dishes on the menu.';

  @override
  String get inventoryT0CostoNoRegistrado => '0 = cost not recorded.';

  @override
  String get inventorySumar => 'Add';

  @override
  String get inventoryRestar => 'Subtract';

  @override
  String get inventoryRucOpcional => 'Tax ID (RUC, optional)';

  @override
  String get inventoryContacto => 'Contact';

  @override
  String get inventoryEligeElProveedorYLos =>
      'Choose the supplier and the supplies you buy from them.';

  @override
  String get inventoryProveedor => 'Supplier';

  @override
  String get inventoryCantidadYCostoPorUnidad =>
      'Quantity and cost per unit of each supply.';

  @override
  String get inventoryQuitar => 'Remove';

  @override
  String get inventoryAgregarInsumo => 'Add supply';

  @override
  String get inventoryCancelarCompra => 'Cancel purchase';

  @override
  String get inventoryInsumo => 'Supply';

  @override
  String get inventoryAbrir => 'Open';

  @override
  String get inventoryFotoOpcional => 'Photo (optional)';

  @override
  String get inventoryNombre => 'Name';

  @override
  String get inventoryUnidad => 'Unit';

  @override
  String get inventoryAgregarInsumos => 'Add supplies';

  @override
  String get inventoryBuscarPorNombre => 'Search by name';

  @override
  String get inventoryDisponibilidad => 'Availability';

  @override
  String get inventoryAnterior => 'Previous';

  @override
  String get inventorySiguiente => 'Next';

  @override
  String get kitchenNoSePudoCargarEl => 'The details could not be loaded.';

  @override
  String get kitchenFaltaStock => 'Insufficient stock';

  @override
  String get menuNoTienesPermisosParaAdministrar =>
      'You don\'t have permission to manage the menu.';

  @override
  String get menuNuevoPlato => 'New dish';

  @override
  String get menuPlatos => 'Dishes';

  @override
  String get menuEditarPlato => 'Edit dish';

  @override
  String get menuImagenNoDisponible => 'Image not available';

  @override
  String get menuPrecioS => 'Price (S/)';

  @override
  String get menuQuitarFoto => 'Remove photo';

  @override
  String get menuUrlHttpsDeLaImagen => 'Image HTTPS URL (optional)';

  @override
  String get orderTocaUnPedidoParaVer => 'Tap an order to see its details.';

  @override
  String get orderPlato => 'Dish';

  @override
  String get orderCantidad => 'Quantity';

  @override
  String get orderObservacionesOpcional => 'Remarks (optional)';

  @override
  String get orderConfirmar => 'Confirm';

  @override
  String get orderCancelarUnPedidoYaEntregado =>
      'Cancel an order that was already delivered';

  @override
  String get orderEntiendoContinuar => 'I understand, continue';

  @override
  String get orderDetalleDelPedido => 'Order details';

  @override
  String get orderElPedidoNoExiste => 'The order does not exist.';

  @override
  String get orderEstePedidoYaNoAdmite =>
      'This order can no longer be changed.';

  @override
  String get orderRetirar => 'Withdraw';

  @override
  String get orderMarcarEntregado => 'Mark as delivered';

  @override
  String get orderCancelarPedido => 'Cancel order';

  @override
  String get orderRegistrarPedido => 'Place order';

  @override
  String get reportPedidosCobradosEnCajaHoras =>
      'Orders paid at the cash register. Lima time.';

  @override
  String get reportPorCajero => 'By cashier';

  @override
  String get reportAnalizarPlatosVendidos => 'Analyze dishes sold';

  @override
  String get reportCostoYMargenEstimadosCon =>
      'Cost and margin estimated from the current cost of the supplies.';

  @override
  String get reportNoHayPlatosVendidosEn => 'No dishes sold in this period.';

  @override
  String get reportJornadasYHorasPorPersona =>
      'Shifts and hours per person. For information only; it does not calculate pay or penalties.';

  @override
  String get reportNoHayAsistenciasEnEste =>
      'There is no attendance in this period.';

  @override
  String get reportValorDelStockActualCompras =>
      'Value of current stock, purchases received and waste in the period.';

  @override
  String get reportMovimientosDelPeriodo => 'Movements in the period';

  @override
  String get reportInsumosConStockBajo => 'Supplies with low stock';

  @override
  String get reportNinguno => 'None.';

  @override
  String get reservationNoHayReservacionesEnEsta =>
      'There are no reservations in this view.';

  @override
  String get reservationVerPedido => 'View order';

  @override
  String get reservationSentarYAbrirPedido => 'Seat and open order';

  @override
  String get reservationMesa => 'Table';

  @override
  String get reservationNombreDelCliente => 'Customer name';

  @override
  String get reservationNotasOpcional => 'Notes (optional)';

  @override
  String get roleAccesoPorAsistencia => 'Access by attendance';

  @override
  String get staffNoHayRestriccionesRegistradas => 'No restrictions recorded.';

  @override
  String get staffLevantar => 'Lift';

  @override
  String get staffTrabajadorRegistrado => 'Employee registered';

  @override
  String get staffEnviarBienvenidaPorWhatsapp => 'Send welcome via WhatsApp';

  @override
  String get staffFinalizar => 'Finish';

  @override
  String get staffPuedeRegularizarMarcaciones => 'Can regularize clock-ins';

  @override
  String get staffSuspender => 'Suspend';

  @override
  String get staffDarDeBaja => 'Deactivate';

  @override
  String get staffReactivar => 'Reactivate';

  @override
  String get staffNoTienesPermisosParaModificar =>
      'You don\'t have permission to modify this profile.';

  @override
  String get staffDatosPersonales => 'Personal details';

  @override
  String get staffNombres => 'First names';

  @override
  String get staffApellidos => 'Last names';

  @override
  String get staffTipoDeDocumento => 'Document type';

  @override
  String get staffCorreo => 'Email';

  @override
  String get staffCelular => 'Mobile phone';

  @override
  String get staffCelularAlternativoOpcional =>
      'Alternate mobile phone (optional)';

  @override
  String get staffPuesto => 'Position';

  @override
  String get staffRol => 'Role';

  @override
  String get staffFechaDeIngreso => 'Hire date';

  @override
  String get staffTipoDeMotivo => 'Reason type';

  @override
  String get staffMotivoConfidencial => 'Reason (confidential)';

  @override
  String get tableUnirMesas => 'Join tables';

  @override
  String get tableNuevaMesa => 'New table';

  @override
  String get tableColaborar => 'Collaborate';

  @override
  String get tableEditarMesa => 'Edit table';

  @override
  String get tableSepararMesas => 'Separate tables';

  @override
  String get tableNoHayMesasLibresPara => 'There are no free tables to join.';

  @override
  String get tableCapacidad => 'Capacity';

  @override
  String get tableMesaActiva => 'Table active';

  @override
  String get userNuevoTrabajador => 'New employee';

  @override
  String get userSinResultados => 'No results.';

  @override
  String get userBuscarPorNombreDocumentoO =>
      'Search by name, ID number or email';

  @override
  String get userTodosLosRoles => 'All roles';

  @override
  String get userTodosLosEstados => 'All statuses';

  @override
  String get utensilDisponiblesYEnUsoLas =>
      'Available and in use. Stock only changes with a movement.';

  @override
  String get utensilNuevoUtensilio => 'New utensil';

  @override
  String get utensilNoHayUtensiliosParaMostrar => 'No utensils to show.';

  @override
  String get utensilPorMesero => 'By waiter';

  @override
  String get utensilLoQueCadaMeseroTiene =>
      'What each waiter is using right now.';

  @override
  String get utensilNadieTieneUtensiliosEnUso => 'Nobody has utensils in use.';

  @override
  String get utensilCostoPorUnidadS => 'Cost per unit (S/)';

  @override
  String get waiterMisPedidos => 'My orders';

  @override
  String adminBienvenido(Object p1) {
    return 'Welcome, $p1';
  }

  @override
  String adminResumenGeneralDelRestaurante(Object p1) {
    return '$p1 · restaurant overview';
  }

  @override
  String get adminUltimosPedidos => 'Latest orders';

  @override
  String get attendancePresentes => 'Present';

  @override
  String get attendancePuntuales => 'On time';

  @override
  String get attendanceAusencias => 'Absences';

  @override
  String get attendancePresentesAhora => 'Present now';

  @override
  String get attendanceMarcacionRegistradaYAuditada =>
      'Clock-in recorded and audited.';

  @override
  String get attendanceRegistrarMarcacion => 'Record clock-in';

  @override
  String get attendanceOpenstreetmap => '© OpenStreetMap';

  @override
  String attendanceDistanciaAlRestauranteM(Object p1) {
    return 'Distance to the restaurant: $p1 m';
  }

  @override
  String attendancePrecisionDelGpsM(Object p1) {
    return 'GPS accuracy: ±$p1 m';
  }

  @override
  String attendanceActivos(Object p1) {
    return 'Active ($p1)';
  }

  @override
  String get attendanceUbicacion => 'Location';

  @override
  String get attendanceMarcacion => 'Clock-in record';

  @override
  String get attendanceUbicacionGuardada => 'Location saved.';

  @override
  String attendanceSeDepuraronRegistros(int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 records were purged.',
      one: '1 record was purged.',
    );
    return '$_temp0';
  }

  @override
  String get attendanceGuardarUbicacion => 'Save location';

  @override
  String get attendanceSolicitarCorreccion => 'Request correction';

  @override
  String get attendanceAunNoTienesMarcaciones => 'You have no clock-ins yet.';

  @override
  String attendanceNoSePudoUsar(Object p1) {
    return 'The camera could not be used: $p1';
  }

  @override
  String get attendanceRegistrarPendienteDeRevision =>
      'Record as pending review';

  @override
  String get attendanceQueCorregir => 'What to correct';

  @override
  String get attendanceMarcacionSupervisada => 'Supervised clock-in';

  @override
  String get attendanceTurnoNocturnoTerminaAl =>
      'Night shift: ends the next day.';

  @override
  String get attendanceDiasEnQueInicia => 'Days the shift starts';

  @override
  String cashierAbiertaPorHoraDe(Object p1, Object p2) {
    return 'Opened by $p1$p2 (Lima time).';
  }

  @override
  String cashierVuelto(Object p1) {
    return 'Change $p1';
  }

  @override
  String get cashierAunNoHayCajas => 'No cash registers recorded yet.';

  @override
  String get cashierAbierta => 'Open';

  @override
  String cashierNota(Object p1) {
    return 'Note: $p1';
  }

  @override
  String cashierRegistrar(Object p1) {
    return 'Record $p1';
  }

  @override
  String cashierCobrar2(Object p1) {
    return 'Charge · $p1';
  }

  @override
  String cashierAtendio(Object p1) {
    return 'Served by: $p1';
  }

  @override
  String get inventoryAunNoHayProveedores => 'No suppliers yet.';

  @override
  String get inventoryInactivo => 'Inactive';

  @override
  String get inventoryAunNoHayCompras => 'No purchases yet.';

  @override
  String inventoryMotivo(Object p1) {
    return 'Reason: $p1';
  }

  @override
  String inventoryTodos(Object p1) {
    return 'All ($p1)';
  }

  @override
  String inventoryStockBajo(Object p1) {
    return 'Low stock ($p1)';
  }

  @override
  String get inventoryAgotado => 'Out of stock';

  @override
  String get inventoryStockBajo2 => 'Low stock';

  @override
  String get inventoryLosUltimos100Son =>
      'The latest 100. Read-only: they cannot be edited or deleted.';

  @override
  String get inventoryAunNoHayMovimientos => 'No movements yet.';

  @override
  String get inventoryInsumosPorPorcionDe =>
      'Supplies per serving of each dish. Cost and margin are visible to administration only.';

  @override
  String inventoryCosto2(Object p1) {
    return 'Cost · $p1';
  }

  @override
  String inventoryCostoPorS(Object p1) {
    return 'Cost per $p1 (S/)';
  }

  @override
  String inventoryStockActual(Object p1) {
    return 'Current stock: $p1';
  }

  @override
  String inventoryCantidad(Object p1) {
    return 'Quantity ($p1)';
  }

  @override
  String get inventoryNombreORazonSocial => 'Name or business name';

  @override
  String get inventoryTelefono => 'Phone';

  @override
  String inventoryInsumo2(Object p1) {
    return 'Supply $p1';
  }

  @override
  String inventoryReceta(Object p1) {
    return 'Recipe · $p1';
  }

  @override
  String get inventoryCantidadDeCadaInsumo =>
      'Amount of each supply per serving.';

  @override
  String inventoryCant(Object p1) {
    return 'Qty. ($p1)';
  }

  @override
  String inventoryCostoPorPorcionS(Object p1) {
    return 'Cost per serving: S/ $p1';
  }

  @override
  String get inventoryEscanearCodigoDeBarras => 'Scan barcode';

  @override
  String get inventoryBuscandoProducto => 'Looking up product…';

  @override
  String get inventoryCamara => 'Camera';

  @override
  String get inventoryGaleria => 'Gallery';

  @override
  String inventoryStockMinimo(Object p1) {
    return 'Minimum stock ($p1)';
  }

  @override
  String get kitchenIniciaSesionParaVer => 'Sign in to view the kitchen.';

  @override
  String get kitchenPedidosRegistradosDelMas =>
      'Orders placed, oldest to newest. Lima time.';

  @override
  String get kitchenSinPedidosAqui => 'No orders here.';

  @override
  String get kitchenForzarListo => 'Force “Ready”';

  @override
  String get menuAdministracionDeLaCarta => 'Menu management';

  @override
  String get menuNuevaCategoria => 'New category';

  @override
  String get menuCategorias => 'Categories';

  @override
  String get menuCreaUnaCategoriaAntes =>
      'Create a category before adding dishes.';

  @override
  String get menuEditarCategoria => 'Edit category';

  @override
  String get menuAunNoHayPlatos => 'No dishes registered yet.';

  @override
  String get menuAunNoHayCategorias =>
      'There are no categories on the menu yet.';

  @override
  String get menuDescripcion => 'Description';

  @override
  String get menuCategoria => 'Category';

  @override
  String get orderAunNoHayPedidos => 'No orders to show yet.';

  @override
  String orderResponsable(Object p1) {
    return 'Responsible: $p1';
  }

  @override
  String get orderAunNoHayProductos => 'There are no items in this order yet.';

  @override
  String get orderAnadirPlato => 'Add dish';

  @override
  String get orderCancelarElPedidoY => 'Cancel the order and free the table?';

  @override
  String get orderMotivoDeLaCancelacion => 'Reason for cancellation';

  @override
  String reportVentas(Object p1) {
    return 'Sales · $p1';
  }

  @override
  String get reportPorMetodoDePago => 'By payment method';

  @override
  String get reportPorDia => 'By day';

  @override
  String reportPlatos(Object p1) {
    return 'Dishes · $p1';
  }

  @override
  String reportAsistencia(Object p1) {
    return 'Attendance · $p1';
  }

  @override
  String reportInventarioYCostos(Object p1) {
    return 'Inventory and costs · $p1';
  }

  @override
  String get reservationIniciaSesionParaVer => 'Sign in to view reservations.';

  @override
  String get reservationHorasEnLimaCada =>
      'Times in Lima. Each reservation holds the table for 2 hours.';

  @override
  String get reservationNuevaReservacion => 'New reservation';

  @override
  String reservationNotas(Object p1) {
    return 'Notes: $p1';
  }

  @override
  String reservationMotivoDeCancelacion(Object p1) {
    return 'Cancellation reason: $p1';
  }

  @override
  String get reservationNoAsistio => 'No-show';

  @override
  String get reservationCancelarLaReservacion => 'Cancel the reservation?';

  @override
  String reservationMesaPersonas(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 guests',
      one: '1 guest',
    );
    return 'Table $p1 · $_temp0';
  }

  @override
  String get reservationNumeroDePersonas => 'Number of guests';

  @override
  String rolePermisosDe(Object p1) {
    return 'Permissions of $p1';
  }

  @override
  String get roleModulo => 'Module';

  @override
  String rolePermitido(Object p1) {
    return 'Allowed: $p1';
  }

  @override
  String roleSinPermiso(Object p1) {
    return 'No permission: $p1';
  }

  @override
  String get staffNuevaRestriccion => 'New restriction';

  @override
  String staffRestriccion(Object p1) {
    return 'Restriction · $p1';
  }

  @override
  String get staffJustificacionParaLevantarla => 'Reason for lifting it';

  @override
  String get staffRestriccionDeRecontratacion => 'Rehire restriction';

  @override
  String get staffDniOCarneDe => 'National ID or foreigner ID card';

  @override
  String get staffJustificacionConfidencial => 'Justification (confidential)';

  @override
  String get staffFechaDeRevision => 'Review date';

  @override
  String get staffReintentarEnvio => 'Retry sending';

  @override
  String get staffSolicitandoElEnlaceA => 'Requesting the link from Firebase…';

  @override
  String get staffElCorreoEsEl => 'The email is the login for the app.';

  @override
  String get staffSoloLoVeraEl => 'Only the Superadmin will see this.';

  @override
  String get staffConfirmoQueDeseoRealizar =>
      'I confirm that I want to perform this action.';

  @override
  String get tableIniciaSesionParaConsultar => 'Sign in to view tables.';

  @override
  String get tableAunNoHayMesas => 'No tables registered yet.';

  @override
  String get tableNumeroUnicoDeMesa => 'Unique table number';

  @override
  String get userRegistrandoTrabajadorYSolicitando =>
      'Registering the employee and requesting the emails from Firebase…';

  @override
  String userPaginaDeTrabajadores(Object p1, Object p2, int p3) {
    String _temp0 = intl.Intl.pluralLogic(
      p3,
      locale: localeName,
      other: '$p3 employees',
      one: '1 employee',
    );
    return 'Page $p1 of $p2 · $_temp0';
  }

  @override
  String get utensilSinDisponibles => 'None available';

  @override
  String get utensilStockMinimo => 'Minimum stock';

  @override
  String get msgUtensilSoloLaAdministracionGestiona =>
      'Only the administration manages the catalog.';

  @override
  String get msgUtensilSoloLaAdministracionRegistra =>
      'Only the administration records additions and adjustments.';

  @override
  String get msgUtensilEligeAlMesero => 'Choose the waiter.';

  @override
  String get msgUtensilEsteMovimientoNoSe =>
      'This movement is not assigned to a waiter.';

  @override
  String get msgUtensilMotivoDe120Caracteres =>
      'Reason of 120 characters at most.';

  @override
  String msgUtensilSoloHayDisponibles(Object p1) {
    return 'Only $p1 available.';
  }

  @override
  String get msgUtensilElUtensilioYaNo => 'The utensil no longer exists.';

  @override
  String get msgUtensilElUtensilioEstaDesactivado =>
      'The utensil is deactivated.';

  @override
  String msgUtensilNoHaySuficientesDisponibles(Object p1) {
    return 'Not enough available ($p1).';
  }

  @override
  String msgUtensilEsaPersonaSoloTiene(Object p1) {
    return 'That person only has $p1 of this utensil in use.';
  }

  @override
  String get msgTableEligeAlMenosDos => 'Choose at least two tables to join.';

  @override
  String get msgTableSePuedenUnirHasta =>
      'Up to 4 tables can be joined in a group.';

  @override
  String get msgTableLaMesaPrincipalNo =>
      'The main table cannot be joined to itself.';

  @override
  String get msgTableYaExisteUnaMesa =>
      'A table with that number already exists.';

  @override
  String get msgTableLaMesaYaNo => 'The table no longer exists.';

  @override
  String get msgTableNoPuedesDesactivarUna2 =>
      'You cannot deactivate a table with an active order.';

  @override
  String get msgTableNoPuedesDesactivarUna =>
      'You cannot deactivate a joined table: separate it first.';

  @override
  String get msgTableEstaMesaNoTiene => 'This table is not in a group.';

  @override
  String get msgTableElGrupoTieneUn =>
      'The group has an active order: charge or cancel it before separating the tables.';

  @override
  String get msgStaffNoSePudoAbrir =>
      'WhatsApp could not be opened. Check that it is installed.';

  @override
  String get msgStaffLosNombres => 'The first names';

  @override
  String get msgStaffLosApellidos => 'The last names';

  @override
  String get msgStaffYaExisteUnTrabajador2 =>
      'An employee (active or deactivated) with that document already exists.';

  @override
  String get msgStaffYaExisteUnTrabajador =>
      'An employee (active or deactivated) with that email already exists.';

  @override
  String get msgStaffNoPuedesAsignarEse => 'You cannot assign that role.';

  @override
  String get msgStaffEseDocumentoYaEsta =>
      'That document is already assigned to another employee (active or deactivated).';

  @override
  String get msgStaffElTrabajadorYaEsta =>
      'The employee is already in that status.';

  @override
  String get msgStaffSeleccionaElMotivoDe =>
      'Select the reason for the deactivation or suspension.';

  @override
  String get msgStaffUnaRenunciaEsUna =>
      'A resignation is a deactivation, not a suspension.';

  @override
  String get msgStaffSoloElSuperadminPuede =>
      'Only the Superadmin can authorize.';

  @override
  String get msgStaffSoloSeAutorizaA =>
      'Only administrators can be authorized.';

  @override
  String get msgStaffElDocumentoActualTiene =>
      'The current document has a rehire restriction. Only the Superadmin can correct it so the restriction moves without losing its history.';

  @override
  String get msgStaffElDocumentoNuevoYa =>
      'The new document already has its own rehire restriction; another one cannot be moved onto it.';

  @override
  String get msgStaffLaFechaDeRevision =>
      'The review date must be in the future.';

  @override
  String get msgStaffSoloElSuperadminGestiona =>
      'Only the Superadmin manages rehire restrictions.';

  @override
  String get msgReservationEligeUnaMesaActiva => 'Choose an active table.';

  @override
  String msgReservationLaMesaEsPara(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 guests',
      one: '1 guest',
    );
    return 'Table $p1 seats $_temp0 at most.';
  }

  @override
  String get msgReservationLaReservacionDebeSer =>
      'The reservation must be for a future date and time.';

  @override
  String msgReservationLaMesaYaEsta(Object p1, Object p2, Object p3) {
    return 'Table $p1 is already reserved at $p2 (each reservation holds the table for $p3 hours).';
  }

  @override
  String get msgReservationSoloSeConfirmanReservaciones =>
      'Only pending reservations can be confirmed.';

  @override
  String get msgReservationEstaReservacionYaNo =>
      'This reservation can no longer be changed.';

  @override
  String get msgReservationSoloSeMarcaNo =>
      '“No-show” can only be marked after the time has passed.';

  @override
  String get msgReservationConfirmaLaReservacionAntes =>
      'Confirm the reservation before seating the guests.';

  @override
  String get msgReservationLaReservacionYaNo =>
      'The reservation is no longer confirmed; no order was opened.';

  @override
  String msgReservationLaMesaEstaOcupada(Object p1) {
    return 'Table $p1 is occupied. The reservation remains confirmed.';
  }

  @override
  String get msgOrderEseCambioDeEstado =>
      'That kitchen status change is not valid.';

  @override
  String get msgOrderSoloSeFuerzaEl =>
      'Only the move to “Ready” can be forced.';

  @override
  String get msgOrderElMotivoDebeTener =>
      'The reason must be 10 to 200 characters long.';

  @override
  String get msgOrderNoSeEncontroEl => 'The responsible profile was not found.';

  @override
  String get msgOrderUnPedidoDeMesa =>
      'A table order is opened from the table.';

  @override
  String get msgOrderNoPuedesColaborarEn =>
      'You cannot collaborate on this order: it was already placed, is no longer active, or you already collaborate on it.';

  @override
  String get msgOrderElPedidoYaNo => 'The order can no longer be edited.';

  @override
  String get msgOrderMaximo50PlatosDiferentes =>
      'At most 50 different dishes per order.';

  @override
  String get msgOrderElPlatoYaEsta =>
      'The dish is already added. Edit its quantity.';

  @override
  String get msgOrderElPlatoYaNo => 'The dish is no longer available.';

  @override
  String get msgOrderLaCategoriaYaNo => 'The category is no longer active.';

  @override
  String get msgOrderElProductoYaFue => 'The item was already withdrawn.';

  @override
  String get msgOrderLaMesaNoEsta => 'The table is not active.';

  @override
  String get msgOrderOtroPedidoYaOcupa =>
      'Another order already occupies this table.';

  @override
  String get msgOrderTransicionDeEstadoNo => 'Invalid status transition.';

  @override
  String get msgOrderElPedidoNoEsta => 'The order is not in the kitchen.';

  @override
  String msgOrderOtroUsuarioYaLo(Object p1) {
    return 'Another user already moved it: it is now “$p1”. It will be refreshed.';
  }

  @override
  String get msgOrderEstePedidoYaDesconto =>
      'This order has already deducted its inventory.';

  @override
  String get msgOrderAgregaAlMenosUn =>
      'Add at least one dish before placing the order.';

  @override
  String get msgMenuNoSePudoReducir =>
      'The photo could not be reduced enough. Choose a simpler one.';

  @override
  String get msgMenuNoSePudoLeer =>
      'The image could not be read. Use a JPG, PNG or WebP photo.';

  @override
  String msgMenuNoSePudoCargar(Object p1) {
    return 'The menu could not be loaded: Firestore denied reading “$p1”. Contact the administrator to review the published rules.';
  }

  @override
  String msgMenuFirestoreDenegoGuardarEn(Object p1) {
    return 'Firestore denied saving to “$p1”. An active admin or superadmin profile, valid data and the published menu rules are required.';
  }

  @override
  String msgMenuFirestoreDenegoSeRequiere(Object p1) {
    return 'Firestore denied $p1. An active admin or superadmin profile, a photo of up to 100 KB and the published rules are required.';
  }

  @override
  String get msgInventoryElCodigoDeBarras => 'The barcode is not valid.';

  @override
  String msgInventoryNombre(Object p1) {
    return 'Name: $p1';
  }

  @override
  String get msgInventoryElStockMinimoNo => 'The minimum stock is not valid.';

  @override
  String get msgInventoryElCostoNoEs => 'The cost is not valid.';

  @override
  String get msgInventoryLasComprasSeRegistran =>
      'Purchases are recorded by receiving a purchase.';

  @override
  String get msgInventoryLaCantidadNoEs => 'The quantity is not valid.';

  @override
  String get msgInventoryElInsumoEstaDesactivado =>
      'The supply is deactivated.';

  @override
  String msgInventoryNoHayStockSuficiente2(Object p1) {
    return 'Not enough stock ($p1).';
  }

  @override
  String get msgInventoryElStockResultanteEs =>
      'The resulting stock is too high.';

  @override
  String get msgInventoryTelefono20OContacto =>
      'Phone (20) or contact (80) is too long.';

  @override
  String get msgInventoryEligeUnProveedorActivo => 'Choose an active supplier.';

  @override
  String get msgInventoryAgregaAlMenosUn => 'Add at least one supply.';

  @override
  String msgInventoryUnaCompraAdmiteHasta(Object p1) {
    return 'A purchase supports up to $p1 supplies.';
  }

  @override
  String get msgInventoryUnInsumoSoloPuede2 =>
      'A supply can only appear once in the purchase.';

  @override
  String msgInventoryCantidadNoValidaEn(Object p1) {
    return 'Invalid quantity for “$p1”.';
  }

  @override
  String msgInventoryCostoNoValidoEn(Object p1) {
    return 'Invalid cost for “$p1”.';
  }

  @override
  String get msgInventoryLaCompraDebeRecibirla =>
      'The purchase must be received by another member of the administration.';

  @override
  String msgInventoryUnaRecetaAdmiteHasta(Object p1) {
    return 'A recipe supports up to $p1 supplies.';
  }

  @override
  String get msgInventoryUnInsumoSoloPuede =>
      'A supply can only appear once in the recipe.';

  @override
  String get msgInventoryTodasLasCantidadesDeben =>
      'All quantities must be greater than zero.';

  @override
  String msgInventoryLaCantidadDeEs(Object p1) {
    return 'The quantity of “$p1” is too high.';
  }

  @override
  String msgInventoryElPedidoUsaMas(Object p1) {
    return 'The order uses more than $p1 different supplies and cannot be deducted at once. Notify the administration.';
  }

  @override
  String get msgInventoryEseCodigoDeBarras =>
      'That barcode is already registered to another supply.';

  @override
  String get msgInventoryElInsumoYaNo2 => 'The supply no longer exists.';

  @override
  String get msgInventoryNoHayStockSuficiente =>
      'Not enough stock for that withdrawal.';

  @override
  String get msgInventoryElProveedorYaNo => 'The supplier no longer exists.';

  @override
  String get msgInventoryLaCompraTieneLineas =>
      'The purchase has unreadable lines and cannot be received.';

  @override
  String msgInventoryElInsumoYaNo(Object p1) {
    return 'The supply “$p1” no longer exists.';
  }

  @override
  String get msgInventoryEstaCompraYaNo =>
      'This purchase is no longer pending.';

  @override
  String get msgInventoryTuSesionYaNo => 'Your session is no longer active.';

  @override
  String get msgCashierElFondoInicialNo => 'The opening float is not valid.';

  @override
  String get msgCashierElMontoNoEs => 'The amount is not valid.';

  @override
  String get msgCashierSoloSeCobranPedidos =>
      'Only placed orders already delivered to the table can be charged.';

  @override
  String get msgCashierElPedidoNoTiene => 'The order has no total.';

  @override
  String get msgCashierElEfectivoRecibidoNo =>
      'The cash received does not cover the total.';

  @override
  String get msgCashierElEfectivoContadoNo => 'The cash counted is not valid.';

  @override
  String get msgCashierHayDiferenciaEntreLo =>
      'There is a difference between what was counted and what was expected: explain the reason.';

  @override
  String get msgCashierNoSeEncontroTu => 'Your profile was not found.';

  @override
  String get msgCashierYaHayUnaCaja => 'A cash register is already open.';

  @override
  String get msgCashierLaCajaYaNo => 'The cash register is no longer open.';

  @override
  String get msgCashierAbreLaCajaAntes =>
      'Open the cash register before charging.';

  @override
  String get msgCashierEstePedidoYaFue => 'This order has already been paid.';

  @override
  String get msgCashierElPedidoYaNo =>
      'The order is no longer pending payment.';

  @override
  String get msgCashierElPedidoAunNo =>
      'The order has not been delivered to the table yet.';

  @override
  String get msgCashierLaMesaNoEsta => 'The table is not linked to this order.';

  @override
  String get msgCashierEstaCajaYaFue =>
      'This cash register was already closed.';

  @override
  String get msgAttendanceNoEstasAutorizadoA2 =>
      'You are not authorized to regularize clock-ins.';

  @override
  String get msgAttendanceNoPuedesRegularizarTu =>
      'You cannot regularize your own attendance.';

  @override
  String get msgAttendanceNoTienesPermisoSobre =>
      'You don\'t have permission over this employee.';

  @override
  String get msgAttendanceDescribeElMotivoMinimo =>
      'Describe the reason (at least 10 characters).';

  @override
  String get msgAttendanceLaEntradaNoPuede =>
      'The clock-in cannot be in the future.';

  @override
  String get msgAttendanceLaSalidaDebeSer =>
      'The clock-out must be after the clock-in.';

  @override
  String get msgAttendanceLaSalidaNoPuede =>
      'The clock-out cannot be in the future.';

  @override
  String get msgAttendanceTuCuentaNoEsta => 'Your account is not active.';

  @override
  String get msgAttendanceFechaInvalida => 'Invalid date.';

  @override
  String get msgAttendanceNoTienesPermisoPara =>
      'You don\'t have permission to configure schedules.';

  @override
  String get msgAttendanceNoEstasAutorizadoA =>
      'You are not authorized to resolve corrections.';

  @override
  String get msgAttendanceEscribeUnaRespuestaPara =>
      'Write a reply for the employee.';

  @override
  String msgCommonEsObligatorio(Object p1) {
    return '$p1 is required.';
  }

  @override
  String get msgCommonElCorreo => 'The email';

  @override
  String get msgCommonIngresaUnCorreoValido => 'Enter a valid email.';

  @override
  String get msgCommonLaContrasena => 'The password';

  @override
  String get msgCommonMinimo6Caracteres => 'At least 6 characters.';

  @override
  String get msgCommonElDni => 'The national ID';

  @override
  String get msgCommonElDniDebeTener => 'The national ID must have 8 digits.';

  @override
  String get msgCommonElCarneDeExtranjeria => 'The foreigner ID card';

  @override
  String get msgCommonElCarneDebeTener =>
      'The ID card must have 9 to 12 letters or numbers.';

  @override
  String get msgCommonElCelular => 'The mobile phone';

  @override
  String get msgCommonElCelularDebeTener =>
      'The mobile phone must have 9 digits and start with 9.';

  @override
  String msgCommonNoEsValido(Object p1) {
    return '$p1 is not valid.';
  }

  @override
  String get msgCommonElMotivo => 'The reason';

  @override
  String msgCommonDescribeElMotivoMinimo(Object p1) {
    return 'Describe the reason (at least $p1 characters).';
  }

  @override
  String get msgCommonNoSeRecibioRespuesta2 =>
      'No response was received in time. Check your connection and try again.';

  @override
  String msgCommonNoSeRecibioRespuesta(Object p1) {
    return 'No response was received in time ($p1 s). The operation could not be confirmed: check your connection and try again.';
  }

  @override
  String get errUnexpected => 'An unexpected error occurred. Please try again.';

  @override
  String get errInvalidEmail => 'The email address is not valid.';

  @override
  String get errUserDisabled => 'This account has been disabled.';

  @override
  String get errWrongCredentials => 'Incorrect email or password.';

  @override
  String get errTooManyRequests => 'Too many attempts. Wait a few minutes.';

  @override
  String get errNetwork => 'No connection. Check your network and try again.';

  @override
  String get errEmailInUse =>
      'An account with that email already exists. If it has no profile, ask the Superadmin to delete it in Authentication.';

  @override
  String get errPermissionDenied =>
      'You don\'t have permission to perform this action.';

  @override
  String get errUnavailable => 'Service unavailable. Try again later.';

  @override
  String get errQuotaExceeded =>
      'Firebase reached its daily email limit. Try again later.';

  @override
  String get errInternal =>
      'Firebase could not process the request. Try again.';

  @override
  String get errUnauthorizedDomain =>
      'The link\'s domain is not authorized in Firebase Authentication.';

  @override
  String get errTimeout =>
      'No response was received in time. Check your connection and try again.';

  @override
  String get fieldThisField => 'This field';

  @override
  String get fieldName => 'The name';

  @override
  String get utensilT0CostoNoRegistrado =>
      '0 = cost not recorded. Only the administration can see it.';

  @override
  String utensilDisponiblesEnUso(Object p1, Object p2) {
    return 'Available: $p1 · In use: $p2';
  }

  @override
  String utensilDisponiblesEnUsoTotal(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
  ) {
    return 'Available $p1 · In use $p2 · Total $p3 · minimum $p4';
  }

  @override
  String get tableNoSePuedeDesactivar =>
      'It cannot be deactivated while it has an active order.';

  @override
  String tableEligeDe2A(Object p1) {
    return 'Choose 2 to $p1 free tables. They will share a single order and a single bill.';
  }

  @override
  String get tableVerdeLibreRojoOcupada =>
      'Green: free · red: occupied · gray: inactive · blue: joined as a group';

  @override
  String tableMesa(Object p1) {
    return 'Table $p1';
  }

  @override
  String get tableEsePedidoYaFue =>
      'That order was already placed: it accepts no more items.';

  @override
  String tableReservada(Object p1, Object p2) {
    return 'Reserved $p1 · $p2';
  }

  @override
  String get staffCorrigeElDocumentoSolo =>
      'Correct the document only if it was registered wrongly. The employee keeps their history.';

  @override
  String get staffLaConsultaAutomaticaNo =>
      'Automatic lookup is not available. Fill in the details manually.';

  @override
  String get staffEstadoPendienteDeActivacion =>
      'Status: Pending activation. It will be activated once they set their password and verify their email.';

  @override
  String get staffAvisoEsteDocumentoTiene =>
      'Notice: this document has an active rehire restriction. Check with the Superadmin.';

  @override
  String get roleConsultaDeLaMatriz =>
      'View of the current matrix. Read-only: it is defined in the code and in the Firestore rules.';

  @override
  String get reservationFechaDeLaReservacion => 'Reservation date (Lima)';

  @override
  String get reservationHoraDeLaReservacion => 'Reservation time (Lima)';

  @override
  String get reservationHoraDeLimaCada =>
      'Lima time. Each reservation holds the table for 2 hours.';

  @override
  String reservationMesa2(Object p1, Object p2) {
    return 'Table $p1 · $p2';
  }

  @override
  String reservationRegistradaPor(Object p1) {
    return 'Recorded by $p1';
  }

  @override
  String reportLoMasVendidoCon(Object p1) {
    return 'Best sellers, with cost and margin estimated from the recipes. Reads the details of each order (up to $p1).';
  }

  @override
  String reportSoloSeAnalizaronLos(Object p1) {
    return 'Only the $p1 most recent orders of the period were analyzed.';
  }

  @override
  String reportMinimo(Object p1, Object p2) {
    return 'Minimum $p1 $p2';
  }

  @override
  String reportGeneradoHoraDeLima(Object p1) {
    return 'Generated $p1 (Lima time). The value and the cost of waste use the current cost of each supply.';
  }

  @override
  String get orderEstePedidoYaFue =>
      'This order was already delivered to the customer and not charged. If you cancel it, the sale record will be lost and the stock the Kitchen already deducted will NOT be restored automatically (adjust it with a waste entry). Who canceled it and why will be saved.';

  @override
  String orderSubtotal(Object p1) {
    return 'Subtotal: $p1';
  }

  @override
  String orderTotal(Object p1) {
    return 'Total: $p1';
  }

  @override
  String get orderNoHayPlatosDisponibles =>
      'There are no dishes available in active categories.';

  @override
  String get menuLaFotoSeReduce =>
      'The photo is reduced automatically (max. 100 KB). If there is no photo, the URL is used, if any.';

  @override
  String get menuAlDesactivarLaCategoria =>
      'Deactivating the category hides all of its dishes from the public menu. The dishes keep their category and reappear when it is reactivated.';

  @override
  String get menuProximamenteEncontrarasPlatosEn =>
      'You will find dishes in this category soon.';

  @override
  String get menuNuestraCarta => 'Our menu';

  @override
  String get menuDisfrutaElMejorSabor =>
      'Enjoy the best flavor at La Granja Azul';

  @override
  String get kitchenSiFuerzasElListo =>
      'If you force “Ready”, only what is available is deducted (stock never goes negative) and the exception is recorded with your name, the reason and the shortfalls.';

  @override
  String kitchenNecesitaHayFaltan(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
    Object p5,
  ) {
    return '• $p1: needs $p2 $p3, has $p4 ($p5 short)';
  }

  @override
  String get kitchenListoEsperaAlMesero => 'Ready: waiting for the waiter.';

  @override
  String inventoryMarcaLosInsumosY(Object p1) {
    return 'Select the supplies and confirm; they are not added to $p1 yet.';
  }

  @override
  String get inventoryNoHayInsumosQue => 'No supplies match.';

  @override
  String inventoryPaginaDeInsumos(Object p1, Object p2, int p3) {
    String _temp0 = intl.Intl.pluralLogic(
      p3,
      locale: localeName,
      other: '$p3 supplies',
      one: '1 supply',
    );
    return 'Page $p1 of $p2 · $_temp0';
  }

  @override
  String inventoryLaRecetaAdmiteComo(Object p1) {
    return 'The recipe accepts at most $p1 more supplies.';
  }

  @override
  String get inventoryORegistraElInsumo =>
      'Or register the supply manually with the form below.';

  @override
  String inventoryEsteCodigoYaEsta(Object p1, Object p2) {
    return 'This code is already registered: $p1 ($p2).';
  }

  @override
  String get inventoryNoSePudieronCargar =>
      'The suppliers or supplies could not be loaded. Close the window and try again.';

  @override
  String get inventoryNoHayProveedoresActivos =>
      'There are no active suppliers. Register them first in the Suppliers tab.';

  @override
  String get inventoryTotalDeLaCompra => 'Purchase total';

  @override
  String inventoryMinimo(Object p1, Object p2, Object p3) {
    return '$p1 · minimum $p2 $p3';
  }

  @override
  String inventoryNoSePudoUsar(Object p1) {
    return 'The camera could not be used ($p1). Type the code below.';
  }

  @override
  String get inventoryOEscribeElCodigo => 'Or type the code';

  @override
  String get inventoryEan13Ean8OUpc => 'EAN-13, EAN-8 or UPC';

  @override
  String cashierOtrasVentasTarjetaYape(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 sales',
      one: '1 sale',
    );
    return 'Other sales (card, Yape, Plin): $p1 · $_temp0';
  }

  @override
  String get cashierLasUltimas60Cajas =>
      'The latest 60 cash registers. Closed registers are not modified.';

  @override
  String cashierAbiertaPor(Object p1, Object p2) {
    return 'Opened $p1 by $p2';
  }

  @override
  String cashierFondoEfectivoOtrosIngresos(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
    Object p5,
    int p6,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      p6,
      locale: localeName,
      other: '$p6 sales',
      one: '1 sale',
    );
    return 'Float $p1 · Cash $p2 · Other $p3 · Income $p4 · Expenses $p5 · $_temp0';
  }

  @override
  String cashierEsperadoContado(Object p1, Object p2) {
    return 'Expected $p1 · Counted $p2';
  }

  @override
  String get cashierLaCajaEstaCerrada2 =>
      'The cash register is closed: open it to charge.';

  @override
  String get cashierAunNoEntregados => 'Not delivered yet';

  @override
  String cashierPlatosAtendio(int p1, Object p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 dishes',
      one: '1 dish',
    );
    return '$_temp0 · Served by $p2';
  }

  @override
  String get cashierLaCajaEstaCerrada =>
      'The cash register is closed. Open it with the opening cash float.';

  @override
  String get attendanceParaQuienNoTiene =>
      'For someone without a mobile phone: a responsible person on site does it.';

  @override
  String get attendanceQrDeAsistencia => 'Attendance QR';

  @override
  String get attendanceElPersonalLoEscanea =>
      'Staff scan it with their camera. The app records clock-in or clock-out according to their shift. It renews itself.';

  @override
  String attendanceVenceEnS(Object p1) {
    return 'Expires in $p1 s';
  }

  @override
  String get attendanceEscaneaElQrDe =>
      'Scan the attendance QR: the app records your clock-in or clock-out automatically according to your shift.';

  @override
  String get attendanceRegistraTuEntradaPara =>
      'Clock in to access your work modules.';

  @override
  String get attendanceMiHistorial => 'My history';

  @override
  String get attendanceMisSolicitudes => 'My requests';

  @override
  String get attendanceUltimaUbicacionRegistradaNo =>
      'Last recorded location, not real time';

  @override
  String get attendanceConfiguraLaUbicacionDel =>
      'Set the restaurant location (“Location” tab) to validate attendance.';

  @override
  String attendanceM(Object p1, Object p2, Object p3) {
    return '$p1 · $p2 · $p3 m';
  }

  @override
  String attendanceSeBorraranLasCoordenadas(Object p1) {
    return 'The coordinates of clock-ins older than $p1 days will be deleted. Attendance records are kept. This cannot be undone.';
  }

  @override
  String get attendanceUbicacionOficialDelRestaurante =>
      'Official restaurant location';

  @override
  String get attendanceCopiaLasCoordenadasDesde =>
      'Copy the coordinates from a map (right-click on openstreetmap.org). Clock-ins are compared against this point.';

  @override
  String attendanceLaUbicacionSeToma(Object p1) {
    return 'Location is captured only when clocking in or out, never in the background. It is kept for $p1 days.';
  }

  @override
  String attendanceEntrada2(Object p1) {
    return 'Clock-in $p1';
  }

  @override
  String attendanceMinTardeTurno(Object p1, Object p2) {
    return '$p1 min late · shift $p2';
  }

  @override
  String attendanceTurno(Object p1, Object p2, Object p3) {
    return 'Shift $p1 $p2–$p3';
  }

  @override
  String get attendanceInformativoNoSeAplican =>
      'For information only: no penalties or automatic deductions are applied.';

  @override
  String get commonMesasPedidosCocinaCaja =>
      'Tables, orders, kitchen, cashier and inventory with the La Granja Azul team.';

  @override
  String get enumDayStatusPuntual => 'On time';

  @override
  String get enumDayStatusTardanza => 'Late';

  @override
  String get enumDayStatusAusente => 'Absent';

  @override
  String get enumDayStatusPendiente => 'Not started yet';

  @override
  String get enumPaymentMethodEfectivo => 'Cash';

  @override
  String get enumPaymentMethodTarjeta => 'Card';

  @override
  String get enumPaymentMethodYape => 'Yape';

  @override
  String get enumPaymentMethodPlin => 'Plin';

  @override
  String get enumMovementTypeIngreso => 'Income';

  @override
  String get enumMovementTypeEgreso => 'Expense';

  @override
  String get enumRangeToday => 'Today';

  @override
  String get enumRangeCurrent => 'Current register';

  @override
  String get enumRangeAll => 'All';

  @override
  String get enumSupplyUnitKg => 'kg';

  @override
  String get enumSupplyUnitG => 'g';

  @override
  String get enumSupplyUnitL => 'l';

  @override
  String get enumSupplyUnitMl => 'ml';

  @override
  String get enumSupplyUnitUnd => 'unit';

  @override
  String get enumPurchaseStatusPendiente => 'Pending';

  @override
  String get enumPurchaseStatusRecibida => 'Received';

  @override
  String get enumPurchaseStatusCancelada => 'Canceled';

  @override
  String get enumSupplyStockFilterAll => 'All';

  @override
  String get enumSupplyStockFilterInStock => 'In stock';

  @override
  String get enumSupplyStockFilterLow => 'Low stock';

  @override
  String get enumSupplyStockFilterOut => 'Out of stock';

  @override
  String get enumOrderStatusAbierto => 'Open';

  @override
  String get enumOrderStatusRegistrado => 'Placed';

  @override
  String get enumOrderStatusPagado => 'Paid';

  @override
  String get enumOrderStatusCancelado => 'Canceled';

  @override
  String get enumKitchenStatusPendiente => 'Pending';

  @override
  String get enumKitchenStatusPreparando => 'Preparing';

  @override
  String get enumKitchenStatusListo => 'Ready';

  @override
  String get enumKitchenStatusEntregado => 'Delivered';

  @override
  String get enumOrderKindMesa => 'Table';

  @override
  String get enumOrderKindSinMesa => 'Order without table';

  @override
  String get enumOrderKindParaLlevar => 'Takeaway';

  @override
  String get enumReportPeriodToday => 'Today';

  @override
  String get enumReportPeriodWeek => 'Last 7 days';

  @override
  String get enumReportPeriodMonth30 => 'Last 30 days';

  @override
  String get enumReportPeriodThisMonth => 'This month';

  @override
  String get enumReservationStatusPendiente => 'Pending';

  @override
  String get enumReservationStatusConfirmada => 'Confirmed';

  @override
  String get enumReservationStatusCumplida => 'Fulfilled';

  @override
  String get enumReservationStatusCancelada => 'Canceled';

  @override
  String get enumReservationStatusNoAsistio => 'No-show';

  @override
  String get enumViewToday => 'Today';

  @override
  String get enumViewUpcoming => 'Upcoming';

  @override
  String get enumViewHistory => 'History';

  @override
  String get enumPermissionActionRead => 'View';

  @override
  String get enumPermissionActionCreate => 'Create';

  @override
  String get enumPermissionActionUpdate => 'Edit';

  @override
  String get enumPermissionActionDelete => 'Delete';

  @override
  String get enumPermissionActionSpecial => 'Special';

  @override
  String get enumAppModuleDashboard => 'Dashboard';

  @override
  String get enumAppModuleStaff => 'Staff';

  @override
  String get enumAppModuleRoles => 'Roles & permissions';

  @override
  String get enumAppModuleMenu => 'Menu';

  @override
  String get enumAppModuleTables => 'Tables';

  @override
  String get enumAppModuleOrders => 'Orders';

  @override
  String get enumAppModuleReservations => 'Reservations';

  @override
  String get enumAppModuleKitchen => 'Kitchen';

  @override
  String get enumAppModuleCashier => 'Cashier';

  @override
  String get enumAppModuleSupplies => 'Supplies';

  @override
  String get enumAppModulePurchasing => 'Purchasing';

  @override
  String get enumAppModuleUtensils => 'Utensils';

  @override
  String get enumAppModuleReports => 'Reports';

  @override
  String get enumAppModuleAttendance => 'Attendance (administration)';

  @override
  String get enumAppModuleSelfAttendance => 'My attendance';

  @override
  String get enumAppModuleQrGenerate => 'Generate attendance QR';

  @override
  String get enumAppModuleQrScan => 'Scan attendance QR';

  @override
  String get enumAppModuleRestrictions => 'Restrictions';

  @override
  String get enumAppModuleAudit => 'Audit';

  @override
  String menuCacheStaleAt(String date) {
    return 'Saved menu from $date: it may be out of date. It will refresh when the connection returns.';
  }

  @override
  String get menuCacheStale =>
      'Saved menu: it may be out of date. It will refresh when the connection returns.';

  @override
  String menuCacheShowingAt(String date) {
    return 'Showing the menu saved on $date. It will refresh when the connection returns.';
  }

  @override
  String get menuCacheShowing =>
      'Showing the saved menu. It will refresh when the connection returns.';

  @override
  String get msgAttendanceEsteDispositivoNoPuede =>
      'This device cannot get its location.';

  @override
  String get msgAttendanceLaSesionSeCerro =>
      'The session was closed. Nothing was recorded.';

  @override
  String get msgAttendanceLaUbicacionPareceSimulada =>
      'The location looks simulated; it is not reliable.';

  @override
  String get msgAttendanceSoloSeConcedioUbicacion =>
      'Only approximate location was granted. Turn on precise location and try again.';

  @override
  String msgAttendanceLaPrecisionDelGps(Object p1) {
    return 'The GPS accuracy is insufficient (±$p1 m). Move to an open area and try again.';
  }

  @override
  String get msgAttendanceQrNoValido => 'Invalid QR.';

  @override
  String get msgAttendanceElServidorRechazoEl =>
      'The server rejected the QR: it expired (45 s), does not match your role, or your account is not active.';

  @override
  String get utensilEditarUtensilio => 'Edit utensil';

  @override
  String get utensilNoHayMeserosCon => 'No waiters have units in use.';

  @override
  String get utensilMotivoOpcional => 'Reason (optional)';

  @override
  String tableEnCocina(Object p1) {
    return 'In kitchen: $p1';
  }

  @override
  String get tableOcupada => 'Occupied';

  @override
  String get tableLibre => 'Free';

  @override
  String tableUnidaALaMesa(Object p1) {
    return 'Joined to table $p1';
  }

  @override
  String get tableAbrirPedidoDelGrupo => 'Open group order';

  @override
  String get tableAbrirPedido => 'Open order';

  @override
  String get staffRecuperaElAccesoA => 'Restores access to the app.';

  @override
  String get staffBloqueaElAccesoA =>
      'Blocks access to the app. The account and history are kept.';

  @override
  String get staffSeleccionaUnMotivo => 'Select a reason.';

  @override
  String get staffEditarTrabajador => 'Edit employee';

  @override
  String get staffActualizaLosDatosDel => 'Update the employee\'s details.';

  @override
  String get staffRegistraAUnaPersona =>
      'Register a team member and assign them a role.';

  @override
  String get staffConsultarYCompletarNombres => 'Look up and fill in names';

  @override
  String get staffSeleccionaUnRol => 'Select a role.';

  @override
  String get staffPendienteDeActivacion => 'Pending activation';

  @override
  String get staffLevantada2 => 'Lifted';

  @override
  String staffActivaRevisarEl(Object p1) {
    return 'Active. Review on $p1.';
  }

  @override
  String get staffLevantada => 'Lifted.';

  @override
  String get roleExento => 'Exempt';

  @override
  String get roleRequiereEntrada => 'Requires clock-in';

  @override
  String get reservationEditarReservacion => 'Edit reservation';

  @override
  String get reservationEligeUnaMesa => 'Choose a table.';

  @override
  String get reservationElegirHora => 'Choose time';

  @override
  String reportIngresoSinReceta(Object p1) {
    return 'Revenue $p1 · no recipe';
  }

  @override
  String reportIngresoCostoMargen(Object p1, Object p2, Object p3) {
    return 'Revenue $p1 · cost $p2 · margin $p3';
  }

  @override
  String get orderPendienteDeConfirmar => 'Pending confirmation';

  @override
  String get orderSeleccionaUnPlatoDisponible => 'Select an available dish.';

  @override
  String get menuSeleccionaUnaCategoria => 'Select a category.';

  @override
  String get menuProcesando => 'Processing...';

  @override
  String get menuCambiarFoto => 'Change photo';

  @override
  String get menuElegirFoto => 'Choose photo';

  @override
  String get menuCategoriaActiva => 'Category active';

  @override
  String get menuGuardando => 'Saving...';

  @override
  String get menuActiva => 'Active';

  @override
  String get menuInactiva => 'Inactive';

  @override
  String get menuDisponible => 'Available';

  @override
  String get menuNoDisponible => 'Not available';

  @override
  String get inventoryAgregarSeleccionados2 => 'Add selected';

  @override
  String inventoryAgregarSeleccionados(Object p1) {
    return 'Add selected ($p1)';
  }

  @override
  String get inventoryEditarInsumo => 'Edit supply';

  @override
  String get inventoryEditarProveedor => 'Edit supplier';

  @override
  String get inventoryEligeUnProveedor => 'Choose a supplier.';

  @override
  String get inventoryCostoNoRegistrado => 'Cost not recorded';

  @override
  String get inventorySinReceta => 'No recipe';

  @override
  String inventorySinRecetaPrecio(Object p1) {
    return 'No recipe · price $p1';
  }

  @override
  String get cashierTotal => 'Total';

  @override
  String cashierVuelto2(Object p1) {
    return 'Change: $p1';
  }

  @override
  String cashierFalta(Object p1) {
    return '$p1 short';
  }

  @override
  String get cashierConfirmarCobro => 'Confirm payment';

  @override
  String get cashierCuadraExactamente => 'Balances exactly.';

  @override
  String get cashierMotivoDeLaDiferencia =>
      'Reason for the difference (required)';

  @override
  String get cashierCuadra => 'Balanced';

  @override
  String cashierSobran(Object p1) {
    return '$p1 over';
  }

  @override
  String cashierFaltan(Object p1) {
    return '$p1 short';
  }

  @override
  String get cashierCajaCerrada => 'Cash register closed';

  @override
  String get attendanceLaToleranciaDebeSer =>
      'The grace period must be a number.';

  @override
  String get attendanceEditarHorario => 'Edit schedule';

  @override
  String get attendanceRegularizarMarcacion => 'Regularize clock-in';

  @override
  String get attendanceSinDefinir => 'Not set';

  @override
  String get attendanceSinSalidaJornadaAbierta => 'No clock-out (open shift)';

  @override
  String get attendanceNoSePudoRegistrar => 'Could not be recorded';

  @override
  String get attendanceJornadaEnCurso => 'Shift in progress';

  @override
  String get attendanceSinJornadaAbierta => 'No open shift';

  @override
  String get attendanceAprobarSolicitud => 'Approve request';

  @override
  String get attendanceRechazarSolicitud => 'Reject request';

  @override
  String get tableOrderOtherWaiter => 'Order from another waiter';

  @override
  String tableOrderSummary(String waiter, String state) {
    return 'Waiter: $waiter\nOrder: $state';
  }

  @override
  String get reportTotalSold => 'Total sold';

  @override
  String get reportAverageTicket => 'Average ticket';

  @override
  String get reportPeakHour => 'Peak hour';

  @override
  String get reportDishesSold => 'Dishes sold';

  @override
  String get reportRevenue => 'Revenue';

  @override
  String get reportOrders => 'Orders';

  @override
  String get reportEstimatedMargin => 'Estimated margin';

  @override
  String reportDishesWithoutRecipe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dishes without a recipe: they are not included in the margin.',
      one: '1 dish without a recipe: it is not included in the margin.',
    );
    return '$_temp0';
  }

  @override
  String get reportPeople => 'People';

  @override
  String get reportShifts => 'Shifts';

  @override
  String get reportHours => 'Hours';

  @override
  String reportHoursValue(String p1) {
    return '$p1 h';
  }

  @override
  String get reportStockValue => 'Stock value';

  @override
  String get reportPurchasesReceived => 'Purchases received';

  @override
  String get reportPurchaseCount => 'No. of purchases';

  @override
  String get reportWasteCost => 'Waste (cost)';

  @override
  String get reportLowStock => 'Low stock';

  @override
  String get reportOutOfStock => 'Out of stock';

  @override
  String get reportTabDishes => 'Dishes';

  @override
  String get reportTabAttendance => 'Attendance';

  @override
  String get reportTabInventory => 'Inventory';

  @override
  String reportWorkerSummary(int shifts, int open, int regularized) {
    String _temp0 = intl.Intl.pluralLogic(
      shifts,
      locale: localeName,
      other: '$shifts shifts',
      one: '1 shift',
    );
    String _temp1 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: ' · $open open',
      one: ' · 1 open',
      zero: '',
    );
    String _temp2 = intl.Intl.pluralLogic(
      regularized,
      locale: localeName,
      other: ' · $regularized regularized',
      one: ' · 1 regularized',
      zero: '',
    );
    return '$_temp0$_temp1$_temp2';
  }

  @override
  String get reportTabSales => 'Sales';

  @override
  String inventoryPrecioDeVenta(Object p1) {
    return 'Selling price: $p1';
  }

  @override
  String inventoryMargen(Object p1) {
    return 'Margin: $p1';
  }

  @override
  String get msgInventoryCantidadValidaPEj =>
      'Enter a valid quantity, e.g. 1.5.';

  @override
  String get msgCashierMontoValidoPEj => 'Enter a valid amount, e.g. 12.50.';

  @override
  String get msgCashierDebeSerMayorQue => 'Must be greater than zero.';

  @override
  String get msgAuthFirebaseAceptoLaSolicitud =>
      'Firebase accepted the request. If the email is registered, the link will arrive in a few minutes (check spam too).';

  @override
  String get msgAuthFirebaseAceptoElEnvio =>
      'Firebase accepted the verification request. Check your email (and spam) in a few minutes.';

  @override
  String get msgAttendanceElNombreDebeTener =>
      'The name must be 2 to 40 characters long.';

  @override
  String get msgAttendanceLasHorasDebenTener =>
      'Times must use the HH:mm format.';

  @override
  String get msgAttendanceLaHoraDeInicio =>
      'The start and end times cannot be the same.';

  @override
  String get msgAttendanceLaToleranciaDebeEstar =>
      'The grace period must be between 0 and 120 minutes.';

  @override
  String get msgAttendanceSeleccionaAlMenosUn => 'Select at least one day.';

  @override
  String get msgAttendanceLaLatitudDebeEstar =>
      'Latitude must be between -80 and 80.';

  @override
  String get msgAttendanceLaLongitudDebeEstar =>
      'Longitude must be between -180 and 180.';

  @override
  String msgAttendanceElRadioDebeEstar(Object p1, Object p2) {
    return 'The radius must be between $p1 and $p2 meters.';
  }

  @override
  String get enumPunchTypeEntrada => 'Clock-in';

  @override
  String get enumPunchTypeSalida => 'Clock-out';

  @override
  String get enumAttendanceOriginQr => 'QR';

  @override
  String get enumAttendanceOriginRegularizada => 'Regularized';

  @override
  String get enumAttendanceOriginSupervisada => 'Supervised';

  @override
  String get enumCorrectionStatusPendiente => 'Pending';

  @override
  String get enumCorrectionStatusAprobada => 'Approved';

  @override
  String get enumCorrectionStatusRechazada => 'Rejected';

  @override
  String get enumLocationStatusDentro => 'Within radius';

  @override
  String get enumLocationStatusFuera => 'Outside radius';

  @override
  String get enumLocationStatusPrecision => 'Insufficient accuracy';

  @override
  String get enumCashSectionCharge => 'Charge';

  @override
  String get enumCashSectionBox => 'Cash register';

  @override
  String get enumCashSectionSales => 'Sales';

  @override
  String get enumCashSectionHistory => 'History';

  @override
  String get enumProductSourceOpenFoodFacts => 'Open Food Facts';

  @override
  String get enumProductSourceUpcItemDb => 'UPCitemdb';

  @override
  String get enumMovementKindEntrada => 'In';

  @override
  String get enumMovementKindSalida => 'Out';

  @override
  String get enumMovementKindMerma => 'Waste';

  @override
  String get enumMovementKindAjuste => 'Adjustment';

  @override
  String get enumMovementKindCompra => 'Purchase';

  @override
  String get enumMovementKindConsumo => 'Consumption';

  @override
  String get enumDocumentTypeDni => 'DNI';

  @override
  String get enumDocumentTypeCe => 'Foreigner ID card';

  @override
  String get enumStaffStatusActivo => 'Active';

  @override
  String get enumStaffStatusSuspendido => 'Suspended';

  @override
  String get enumStaffStatusBaja => 'Deactivated';

  @override
  String get enumLeaveReasonRenuncia => 'Resignation';

  @override
  String get enumLeaveReasonDespido => 'Dismissal';

  @override
  String get enumLeaveReasonSuspension => 'Suspension';

  @override
  String get enumLeaveReasonOtro => 'Other';

  @override
  String get msgUtensilEntre2Y60 => 'Between 2 and 60 characters.';

  @override
  String msgUtensilNumeroEnteroEntre1(Object p1) {
    return 'Whole number between 1 and $p1.';
  }

  @override
  String get msgTableNumeroEntre1Y =>
      'Number between 1 and 9999, without leading zeros.';

  @override
  String get msgTableCapacidadEntre1Y => 'Capacity between 1 and 50.';

  @override
  String get msgStaffIngresaUnDni8 =>
      'Enter a DNI (8 digits) or a valid foreigner ID card.';

  @override
  String get msgReservationNombreDe2A => 'Name of 2 to 80 characters.';

  @override
  String get msgReservationTelefonoDe7A =>
      'Phone of 7 to 20 digits (may include + and spaces).';

  @override
  String get msgReservationEntre1Y50 => 'Between 1 and 50 guests.';

  @override
  String get msgReservationMaximo300Caracteres => 'At most 300 characters.';

  @override
  String get msgOrderCantidadEntre1Y => 'Quantity between 1 and 99.';

  @override
  String get msgOrderMaximo500Caracteres => 'At most 500 characters.';

  @override
  String get msgOrderIndicaElMotivo3 =>
      'Enter the reason (3 to 200 characters).';

  @override
  String get msgMenuEsteCampoEsObligatorio => 'This field is required.';

  @override
  String msgMenuMaximoCaracteres(Object p1) {
    return 'At most $p1 characters.';
  }

  @override
  String get msgMenuIngresaUnPrecioMayor =>
      'Enter a price greater than zero and up to S/ 1000000.';

  @override
  String get msgMenuIngresaUnaUrlHttps =>
      'Enter an HTTPS image URL (up to 2048 characters).';

  @override
  String msgInventoryEntreYCaracteres(Object p1, Object p2) {
    return 'Between $p1 and $p2 characters.';
  }

  @override
  String get msgInventoryElRucTiene11 =>
      'The RUC has 11 digits (or leave it empty).';

  @override
  String get msgInventoryMotivoDe3A => 'Reason of 3 to 120 characters.';

  @override
  String get msgInventoryIngresaElCodigoDe => 'Enter the barcode.';

  @override
  String get msgInventoryCodigoNoValidoUsa =>
      'Invalid code: use a valid EAN-13, EAN-8 or UPC.';

  @override
  String get msgIdentityElServicioDeConsulta2 =>
      'The lookup service took too long.';

  @override
  String get msgIdentityNoSePudoConectar =>
      'Could not connect to the lookup service.';

  @override
  String get msgIdentityElServicioDeConsulta =>
      'The lookup service is not available.';

  @override
  String get msgCashierConceptoDe3A => 'Description of 3 to 120 characters.';

  @override
  String get msgCashierMaximo200Caracteres => 'At most 200 characters.';

  @override
  String get msgAttendanceElQrVencioPide =>
      'The QR expired. Ask for a new one to be shown.';

  @override
  String get msgAttendanceNoPuedesEscanearTu => 'You cannot scan your own QR.';

  @override
  String get msgAttendanceConTuRolSolo =>
      'With your role you can only clock in with an Administration QR.';

  @override
  String get msgAttendanceYaUsasteEsteQr =>
      'You already used this QR. Wait for a new one to be shown.';

  @override
  String get msgAttendanceLaJornadaAbiertaNo => 'The open shift has no record.';

  @override
  String get msgAttendanceElGpsEstaDesactivado =>
      'GPS is turned off. Turn it on and try again.';

  @override
  String get msgAttendanceNecesitamosElPermisoDe =>
      'We need location permission to record your attendance.';

  @override
  String get msgAttendanceElPermisoDeUbicacion =>
      'Location permission is blocked. Enable it in the device settings.';

  @override
  String get msgAttendanceNoSePudoObtener =>
      'Your location could not be obtained in time. Try again.';

  @override
  String get msgAttendanceUbicacionNoDisponibleEn =>
      'Location is not available on this device right now.';

  @override
  String get msgAuthTuCuentaNoTiene =>
      'Your account has no assigned profile. Contact the administrator.';

  @override
  String get msgAuthTuCuentaEstaDesactivada =>
      'Your account is deactivated. Contact the administrator.';

  @override
  String get orderConfirmPlaceOrder =>
      'Place the order? You will no longer be able to edit it.';

  @override
  String orderRemoveItemQ(String name) {
    return 'Remove $name?';
  }

  @override
  String orderAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String orderCancelReasonLine(String reason) {
    return 'Cancellation reason: $reason';
  }

  @override
  String orderKitchenLine(String status) {
    return 'Kitchen: $status';
  }

  @override
  String orderSinceTime(String time) {
    return '(since $time)';
  }

  @override
  String orderCollaborators(String names) {
    return 'Collaborating: $names';
  }

  @override
  String orderCreatedLima(String date) {
    return 'Created (Lima): $date';
  }

  @override
  String orderUpdatedLima(String date) {
    return 'Updated (Lima): $date';
  }

  @override
  String orderJoinedTables(String tables) {
    return 'Joined tables: $tables (single bill)';
  }

  @override
  String scanRecorded(String type) {
    return '$type recorded';
  }

  @override
  String scanHint(String next) {
    return 'Scan the attendance QR. Your $next will be recorded automatically. Your location is captured only at this moment, to check that you are at the restaurant.';
  }

  @override
  String get scanNextOut => 'clock-out';

  @override
  String get scanNextIn => 'clock-in';

  @override
  String get attendanceInProgress => 'in progress';

  @override
  String attendanceWithReply(String reason, String reply) {
    return '$reason\nReply: $reply';
  }

  @override
  String attendanceShiftLine(String shift, String night) {
    return 'Shift: $shift$night';
  }

  @override
  String get attendanceNightSuffix => ' (night)';

  @override
  String roleExemptInfo(String role) {
    return '$role does not need to clock in: they can access their modules at any time.';
  }

  @override
  String roleRequiresInfo(String role) {
    return '$role can access operational modules (tables, orders, kitchen, cashier, inventory) only while clocked in; after clocking out that access is lost. “My attendance” is always available.';
  }

  @override
  String userIncompleteRecord(String role) {
    return '$role · Incomplete record';
  }

  @override
  String get kitchenStartPreparing => 'Start preparing';

  @override
  String get kitchenMarkReady => 'Mark ready';

  @override
  String get kitchenMarkDelivered => 'Mark delivered';

  @override
  String kitchenRegisteredAt(String waiter, String time) {
    return '$waiter · placed $time';
  }

  @override
  String inventoryRecipeSummary(
    int count,
    String cost,
    String price,
    String margin,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count supplies',
      one: '1 supply',
    );
    return '$_temp0 · cost $cost · price $price · margin $margin';
  }

  @override
  String get inventoryMissingSupply => 'a supply is missing';

  @override
  String inventoryOrderRef(String id) {
    return 'Order $id';
  }

  @override
  String inventoryCostPerUnit(String cost, String unit) {
    return '$cost per $unit';
  }

  @override
  String get inventoryTabSupplies => 'Supplies';

  @override
  String get inventoryTabMovements => 'Movements';

  @override
  String get inventoryTabRecipes => 'Recipes';

  @override
  String get purchasingTabPurchases => 'Purchases';

  @override
  String get purchasingTabSuppliers => 'Suppliers';

  @override
  String get cashierExpectedCash => 'Expected cash';

  @override
  String get cashierOpeningFloat => 'Opening float';

  @override
  String get cashierCashSales => 'Cash sales';

  @override
  String get cashierOtherSalesLabel => 'Card / Yape / Plin';

  @override
  String get cashierIncome => 'Income';

  @override
  String get cashierExpenses => 'Expenses';

  @override
  String cashierSince(String date) {
    return 'since $date';
  }

  @override
  String get cashierEnterOpeningFloat =>
      'Enter the opening float, e.g. 100.00.';

  @override
  String get msgIdentitySessionNotAllowed =>
      'Your session does not allow lookups. Sign in again.';

  @override
  String get msgIdentitySessionInvalid =>
      'Your session is not valid. Sign in again.';

  @override
  String get msgIdentityNoPermission =>
      'You don\'t have permission to look up documents (Admin and Superadmin only).';

  @override
  String get msgIdentityQuota => 'The service\'s lookup limit was reached.';

  @override
  String msgIdentityNotFound(String kind) {
    return 'No $kind was found with that number.';
  }

  @override
  String get msgIdentityNotConfigured => 'Automatic lookup is not configured.';

  @override
  String get cashierDifferenceNone => 'Difference: —';

  @override
  String get cashierEnterCountedCash => 'Enter the cash counted, e.g. 350.00.';

  @override
  String get cashierChangeNone => 'Change: —';

  @override
  String get cashierEnterReceivedCash => 'Enter the cash received, e.g. 50.00.';

  @override
  String get barcodeInvalidRetry => 'Invalid code, try again.';

  @override
  String get barcodeUse => 'Use';

  @override
  String get staffEsteDocumentoYaSe =>
      'This document was already looked up. The details are still in the form.';

  @override
  String get staffDatosCompletadosRevisalosY =>
      'Details filled in. Review them and correct them if needed.';

  @override
  String get staffNoSePudoConsultar =>
      'The lookup failed. You can fill in the details manually.';

  @override
  String get staffEstadoActualizado => 'Status updated.';

  @override
  String get staffDatosGuardados => 'Details saved.';

  @override
  String get staffPermisoActualizado => 'Permission updated.';

  @override
  String get staffSeAbrioWhatsappEnvia =>
      'WhatsApp was opened: send the message manually.';

  @override
  String get staffCorreoParaCrearContrasena =>
      'Password-creation email: Firebase accepted the request.';

  @override
  String get staffNoSeConfirmoEl =>
      'Sending of the password-creation email was not confirmed.';

  @override
  String get staffCorreoDeVerificacionFirebase =>
      'Verification email: Firebase accepted the request.';

  @override
  String get staffNoSeConfirmoLa =>
      'Verification was not confirmed: the employee can resend it after signing in.';

  @override
  String get reservationEligeLaMesaY => 'Choose the table and the time.';

  @override
  String get inventoryElProductoNoTiene =>
      'The product has no image. You can take a photo or save it without one.';

  @override
  String get inventoryLaImagenEncontradaNo =>
      'The image found is not available. You can take a photo or save it without one.';

  @override
  String get inventoryNoSePudoObtener =>
      'The photo could not be obtained. Try again.';

  @override
  String get inventoryAunNoHayInsumos =>
      'There are no active supplies yet. Create them first in Supplies.';

  @override
  String get inventoryAgregaAlMenosUn =>
      'Add at least one supply to the purchase.';

  @override
  String get attendanceSeleccionaElTrabajadorY =>
      'Select the employee and the clock-in time.';

  @override
  String get commonModuloEnPreparacion => 'Module under construction.';

  @override
  String get commonTodosLosCamposSon =>
      'All fields are required, except those marked as optional.';

  @override
  String get msgReportPersonalRetirado => 'Former staff';

  @override
  String get msgInventorySinConexionNoSe =>
      'Offline: the product could not be looked up. You can continue manually.';

  @override
  String get msgCashierSinMesa => 'No table';

  @override
  String get lookupIssueNotFound => 'doesn\'t have this product';

  @override
  String get lookupIssueOffline => 'has no connection';

  @override
  String get lookupIssueRateLimited => 'lookup limit reached';

  @override
  String get lookupIssueUnavailable => 'is not available right now';

  @override
  String get lookupNoProduct =>
      'The product was not found. Continue with the manual form.';

  @override
  String lookupNoProductDetail(String detail) {
    return 'The product was not found ($detail). Continue with the manual form.';
  }

  @override
  String stockInsufficient(String detail) {
    return 'Not enough stock: $detail.';
  }

  @override
  String stockShortageLine(
    String name,
    String needed,
    String unit,
    String stock,
  ) {
    return '\"$name\" needs $needed $unit and there is $stock';
  }

  @override
  String get emailRequestBusy =>
      'A request is already in progress. Wait for its result.';

  @override
  String emailRequestCooldown(int seconds) {
    return 'It was requested recently. You can try again in $seconds s.';
  }

  @override
  String whatsappWelcome(String name) {
    return 'Hi $name, welcome to La Granja Azul. We sent two emails to your registered address: one to create your password and one to verify your email. Complete them (check spam too) and then sign in to the app with your email and your new password.';
  }

  @override
  String get staffAltPhoneDifferent =>
      'The alternate phone must be different from the main one.';

  @override
  String ratesOffline(String error) {
    return 'No connection to the service ($error)';
  }

  @override
  String ratesHttpStatus(int code) {
    return 'The service responded $code';
  }

  @override
  String get ratesInvalidResponse => 'Invalid response from the service';

  @override
  String get ratesNoPenRates => 'The service returned no rates for PEN';

  @override
  String get a11yLoading => 'Loading';

  @override
  String get cashierMixto => 'Mixed';

  @override
  String cashierMixtoDetalle(Object p1) {
    return 'Mixed ($p1)';
  }

  @override
  String get cashierMetodoDePago => 'Payment method';

  @override
  String get cashierEligeUnMetodo => 'Choose at least one payment method.';

  @override
  String get cashierImporteCero =>
      'Each method needs an amount greater than zero.';

  @override
  String cashierPagoIncompleto(Object p1) {
    return 'Incomplete payment: $p1 missing.';
  }

  @override
  String cashierPagoExcede(Object p1) {
    return 'Payment exceeds the total by $p1.';
  }

  @override
  String get cashierCobroEnCurso =>
      'This order is already being charged. Please wait.';

  @override
  String get cashierElTotalCambio =>
      'The order total changed. Reopen the charge.';

  @override
  String get cashierMixtoMinimoDos =>
      'A mixed payment needs at least two methods.';

  @override
  String get cashierImporteInvalido =>
      'Enter a valid amount (no negatives or blanks) for each method.';

  @override
  String get cashierPagoCompleto => 'Payment complete';

  @override
  String cashierExcede(Object p1) {
    return 'Exceeds by $p1';
  }

  @override
  String get cashierImporteS => 'Amount (S/)';

  @override
  String get cashierCompletarImporte => 'Fill in the remainder';

  @override
  String get cashierQuitarMetodo => 'Remove method';

  @override
  String get cashierAgregarMetodo => 'Add method';

  @override
  String cashierAsignado(Object p1) {
    return 'Assigned: $p1';
  }

  @override
  String get cashierEfectivoRecibidoOpcional => 'Cash received (S/, optional)';

  @override
  String get cashierEfectivoRecibidoAyuda =>
      'If the customer hands over more cash, change is computed. Blank = exact.';

  @override
  String cashierOperaciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count operations',
      one: '1 operation',
    );
    return '$_temp0';
  }

  @override
  String get cashierOperacionesMixtas => 'mixed operations';

  @override
  String get receiptBoleta => 'Receipt (boleta)';

  @override
  String get receiptFactura => 'Invoice (factura)';

  @override
  String get receiptPendienteEmision => 'Pending issuance';

  @override
  String get receiptSinNombre => 'No name';

  @override
  String get receiptComprobante => 'Document';

  @override
  String get receiptSinComprobante => 'No document';

  @override
  String get receiptDniOpcional => 'Customer ID (DNI, optional)';

  @override
  String get receiptNombreOpcional => 'Customer name (optional)';

  @override
  String get receiptRuc => 'RUC';

  @override
  String get receiptRazonSocial => 'Business name';

  @override
  String get receiptDireccionFiscal => 'Tax address';

  @override
  String get receiptDniInvalido => 'The DNI must have 8 digits.';

  @override
  String get receiptRucObligatorio => 'Enter the RUC.';

  @override
  String get receiptRucInvalido =>
      'Invalid RUC: 11 digits, prefix 10, 15, 16, 17 or 20 and a valid check digit.';

  @override
  String get receiptRazonObligatoria =>
      'Enter the business name (at least 3 characters).';

  @override
  String get receiptDireccionObligatoria =>
      'Enter the tax address (at least 5 characters).';

  @override
  String receiptTextoLargo(int max) {
    return 'At most $max characters.';
  }

  @override
  String get receiptAvisoPendiente =>
      'Only the request is recorded. This system does not issue electronic documents yet: it stays pending issuance.';

  @override
  String receiptSolicitudRegistrada(Object p1) {
    return '$p1 requested (pending issuance).';
  }

  @override
  String get receiptPendientesDeEmision => 'Pending documents';

  @override
  String get receiptNoEmitidosAun => 'Not yet issued electronically';

  @override
  String reportOperacionesMixtas(int count, Object total) {
    return 'Mixed operations: $count · $total (already split by method)';
  }

  @override
  String get reportMixtasYaRepartidas =>
      'Mixed payments are not extra income: each amount is counted under its method.';

  @override
  String get reportDesglosePagosMixtos => 'Mixed payment breakdown';

  @override
  String get reportComprobantesSolicitados => 'Requested documents';

  @override
  String get reportSinComprobantes =>
      'No customer requested a document in this period.';

  @override
  String reportComprobantesResumen(int boletas, int facturas) {
    return 'Boletas: $boletas · Invoices: $facturas (all pending issuance)';
  }

  @override
  String get utensilCodigoDuplicado =>
      'That barcode already belongs to another utensil.';

  @override
  String get utensilCodigoBarras => 'Barcode (optional)';

  @override
  String get utensilEscanearCodigo => 'Scan barcode';

  @override
  String get utensilBuscarHint => 'Search by name or barcode';

  @override
  String utensilCodigoNoEncontrado(Object p1) {
    return 'No utensil has the code $p1.';
  }

  @override
  String utensilCodigoEtiqueta(Object p1) {
    return 'Code: $p1';
  }

  @override
  String get utensilCodigoAyuda =>
      'GTIN-13, EAN-8 or UPC. Scan it with the camera or type it.';

  @override
  String get businessTitulo => 'La Granja Azul business information';

  @override
  String get businessSubtitulo =>
      'Shown automatically on the public website (footer and “About us”). Empty fields are hidden. The name and visual identity are fixed.';

  @override
  String get businessSoloDueno =>
      'Only the Superadmin can edit the business information.';

  @override
  String get businessTelefonoInvalido =>
      'Invalid phone: use 6 to 15 digits (may include +, spaces, hyphens or parentheses).';

  @override
  String get businessWhatsappInvalido =>
      'Invalid WhatsApp: a 9-digit Peruvian mobile (9xx xxx xxx) or an international number with +.';

  @override
  String businessEnlaceInvalido(Object p1) {
    return 'The $p1 link is not valid: it must be https:// and on that network’s site.';
  }

  @override
  String get businessLogo => 'Logo';

  @override
  String get businessLogoAyuda =>
      'PNG or JPG. It is reduced to a JPEG of up to 100 KB and stored in Firestore (no Firebase Storage).';

  @override
  String get businessCambiarLogo => 'Choose logo';

  @override
  String get businessQuitarLogo => 'Remove logo';

  @override
  String get businessDatosLegales => 'Legal details and description';

  @override
  String get businessDescripcion => 'Restaurant description';

  @override
  String get businessContacto => 'Contact and hours';

  @override
  String get businessDireccion => 'Establishment address';

  @override
  String get businessTelefono => 'Contact phone';

  @override
  String get businessWhatsapp => 'WhatsApp';

  @override
  String get businessWhatsappAyuda => 'E.g. 987 654 321 or +51 987 654 321';

  @override
  String get businessCorreo => 'Email';

  @override
  String get businessHorarios => 'Opening hours';

  @override
  String get businessHorariosAyuda =>
      'Free text, e.g. one line per day or range.';

  @override
  String get businessRedes => 'Social networks';

  @override
  String get businessRedesAyuda =>
      'Full links (https://…). Leave them empty if they do not exist.';

  @override
  String get businessQuienesSomos => '“About us” page';

  @override
  String get businessQuienesSomosAyuda =>
      'Optional. If left empty, the page only shows the available information: nothing is made up.';

  @override
  String get businessGuardar => 'Save business information';

  @override
  String get businessGuardando => 'Saving…';

  @override
  String get businessGuardado =>
      'Business information saved. The public website updates by itself.';

  @override
  String get publicHistoria => 'Our story';

  @override
  String get publicMision => 'Mission';

  @override
  String get publicVision => 'Vision';

  @override
  String get publicQuienesSomos => 'About us';

  @override
  String get publicCartaDigital => 'Digital menu';

  @override
  String get publicContacto => 'Contact';

  @override
  String get publicHorarios => 'Opening hours';

  @override
  String get publicSiguenos => 'Follow us';

  @override
  String get publicExplora => 'Explore';

  @override
  String get publicSobreNosotros => 'About';

  @override
  String get publicEscribenosWhatsapp => 'Message us on WhatsApp';

  @override
  String publicRucLinea(Object p1) {
    return 'RUC $p1';
  }

  @override
  String get publicSinInformacion =>
      'La Granja Azul’s information is not available yet.';

  @override
  String get dashRefrescar => 'Refresh data';

  @override
  String get dashVentasHoy => 'Sales today';

  @override
  String dashVsAyer(Object p1) {
    return '$p1 vs yesterday';
  }

  @override
  String get dashVentas7Dias => 'Sales in the last 7 days';

  @override
  String get dashPedidosPorHora => 'Orders per hour (today)';

  @override
  String get dashPedidosPorEstado => 'Orders by status (7 days)';

  @override
  String get dashTopProductos => 'Best-selling products this week';

  @override
  String get dashSinVentasSemana => 'No sales recorded this week yet';

  @override
  String get dashSinPedidosHoy => 'No orders yet today';

  @override
  String get dashSinPedidosSemana => 'No orders in the last 7 days yet';

  @override
  String get dashSinProductos => 'No products sold this week yet';

  @override
  String dashUnidades(Object p1) {
    return '$p1 units';
  }

  @override
  String dashPedidosN(Object p1) {
    return '$p1 orders';
  }

  @override
  String get dashErrorCarga =>
      'The data could not be loaded. Press “Refresh data” to retry.';

  @override
  String dashTruncado(Object p1) {
    return 'Based on the $p1 most recent paid orders.';
  }

  @override
  String dashTotalSemana(Object p1) {
    return 'Week total: $p1';
  }

  @override
  String get dashTotalPedidos => 'orders';

  @override
  String pagingMostrando(Object p1, Object p2, Object p3) {
    return 'Showing $p1-$p2 of $p3';
  }

  @override
  String get pagingAnterior => 'Previous page';

  @override
  String get pagingSiguiente => 'Next page';

  @override
  String pagingPagina(Object p1) {
    return 'Page $p1';
  }

  @override
  String get pagingLimpiarBusqueda => 'Clear search';

  @override
  String get dishSearchHint => 'Search dishes by name';

  @override
  String dishSearchNoResults(Object p1) {
    return 'No dishes found for \'$p1\'';
  }

  @override
  String get menuFiltroCategoria => 'Category';

  @override
  String get menuTodasLasCategorias => 'All categories';

  @override
  String get menuSinPlatosEnCategoria => 'This category has no dishes yet.';

  @override
  String get recipesFilterAll => 'All';

  @override
  String get recipesFilterWith => 'With recipe';

  @override
  String get recipesFilterWithout => 'Without recipe';

  @override
  String get recipesNingunPlato => 'No dish matches the filter.';

  @override
  String get removalEliminar => 'Delete';

  @override
  String get removalSoloAdmin =>
      'Only the Administrator or Superadmin can delete records.';

  @override
  String removalConfirmTitulo(Object p1) {
    return 'Delete “$p1”?';
  }

  @override
  String get removalConfirmMensaje =>
      'If the record has no history it is deleted for good. If it does (orders, movements or purchases), it is hidden from lists but its history is kept. It will be recorded in the audit log.';

  @override
  String removalEliminado(Object p1) {
    return '“$p1” deleted.';
  }

  @override
  String removalEliminadoConHistorial(Object p1) {
    return '“$p1” deleted. Its history is kept.';
  }

  @override
  String removalCategoriaConPlatos(Object p1, Object p2) {
    return 'The category “$p1” cannot be deleted: it has $p2 dishes. Delete or move those dishes first.';
  }

  @override
  String removalMesaOcupada(Object p1) {
    return 'Table $p1 has an active order: it cannot be deleted.';
  }

  @override
  String removalMesaUnida(Object p1) {
    return 'Table $p1 is joined to others: separate it before deleting.';
  }

  @override
  String get cashierAgregarPropina => 'Add tip';

  @override
  String get cashierMontoPropinaS => 'Tip amount (S/)';

  @override
  String get cashierMetodoPropina => 'Tip method';

  @override
  String get cashierTotalConsumo => 'Order total';

  @override
  String get cashierPropina => 'Tip';

  @override
  String get cashierTotalARecibir => 'Total to receive';

  @override
  String get cashierPropinaInvalida =>
      'The tip must be greater than 0, with at most 2 decimals and up to S/ 100,000.00.';

  @override
  String get cashierPropinaMetodo => 'A tip can only be cash, Yape or Plin.';

  @override
  String get cashierPropinaNoEsVenta =>
      'A tip is not a sale: it is not on the receipt or in the order total.';

  @override
  String cashierPropinasEn(Object p1) {
    return 'Tips in $p1';
  }

  @override
  String get cashierPropinasCierreNota =>
      'Tips are not sales. Cash tips add to the expected drawer cash; Yape and Plin do not go through the drawer.';

  @override
  String cashierPropinasCaja(Object p1) {
    return 'Tips · $p1';
  }

  @override
  String get reportPropinas => 'Tips';

  @override
  String reportPropinasTotal(Object total, Object ops) {
    return 'Total tips: $total · $ops';
  }

  @override
  String get reportPropinasPorMetodo => 'By method';

  @override
  String get reportPropinasPorMesero => 'By waiter';

  @override
  String get reportSinPropinas => 'No tips were recorded in this period.';

  @override
  String get reportPropinasNota =>
      'Tips are not included in total sold, average ticket or the payment method breakdown.';
}
