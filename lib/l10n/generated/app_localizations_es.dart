// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonBack => 'Volver';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navWaiter => 'Mesero';

  @override
  String get navKitchen => 'Cocina';

  @override
  String get navCashier => 'Caja';

  @override
  String get navSupplies => 'Insumos';

  @override
  String get navPurchasing => 'Compras';

  @override
  String get navUtensils => 'Utensilios';

  @override
  String get navUsers => 'Usuarios';

  @override
  String get navRoles => 'Roles y permisos';

  @override
  String get navTables => 'Mesas';

  @override
  String get navMenuAdmin => 'Carta';

  @override
  String get navOrders => 'Pedidos';

  @override
  String get navReservations => 'Reservaciones';

  @override
  String get navReports => 'Reportes';

  @override
  String get navAttendanceAdmin => 'Asistencia';

  @override
  String get navAttendanceMap => 'Mapa de asistencia';

  @override
  String get navMyAttendance => 'Mi asistencia';

  @override
  String get navGenerateQr => 'Generar QR';

  @override
  String get navScanQr => 'Escanear asistencia';

  @override
  String get navRestrictions => 'Restricciones';

  @override
  String get navAudit => 'Auditoría';

  @override
  String get navSettings => 'Configuración';

  @override
  String get navSectionHome => 'INICIO';

  @override
  String get navSectionOperations => 'OPERACIONES';

  @override
  String get navSectionAdministration => 'ADMINISTRACIÓN';

  @override
  String get navSectionInformation => 'INFORMACIÓN';

  @override
  String get navSectionSystem => 'SISTEMA';

  @override
  String get navSectionMyWork => 'MI TRABAJO';

  @override
  String get navSectionMyAccount => 'MI CUENTA';

  @override
  String get navGroupService => 'Servicio y cocina';

  @override
  String get navGroupInventory => 'Inventario y abastecimiento';

  @override
  String get navGroupPeople => 'Personal y permisos';

  @override
  String get navGroupAttendance => 'Asistencia y terminales';

  @override
  String get navGroupSecurity => 'Seguridad y auditoría';

  @override
  String get roleSuperadmin => 'Superadministrador';

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get roleMesero => 'Mesero';

  @override
  String get roleCocina => 'Cocina';

  @override
  String get roleCajero => 'Cajero';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginSubtitle => 'Ingresa con tu cuenta del personal.';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'correo@ejemplo.com';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => 'Ingrese su contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loginButton => 'Ingresar';

  @override
  String get forgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get forgotSentTitle => 'Revisa tu correo';

  @override
  String get forgotSentSubtitle => 'Solicitud enviada.';

  @override
  String get forgotSentBody =>
      'Firebase aceptó la solicitud. Si el correo está registrado, recibirás el enlace para definir tu contraseña en unos minutos (revisa también spam).';

  @override
  String get backToLogin => 'Volver al inicio de sesión';

  @override
  String get forgotTitle => 'Recuperar contraseña';

  @override
  String get forgotSubtitle =>
      'Te enviaremos un enlace para definir una nueva.';

  @override
  String get sendLink => 'Enviar enlace';

  @override
  String get verifyTitle => 'Verifica tu correo';

  @override
  String verifyBody(String email) {
    return 'Para entrar necesitas verificar $email. Abre el enlace que te enviamos (revisa también spam) y luego pulsa «Ya verifiqué».';
  }

  @override
  String get verifyDone => 'Ya verifiqué';

  @override
  String get verifyNotYet =>
      'Aún no aparece verificado. Abre el enlace del correo.';

  @override
  String get verifyResend => 'Reenviar correo de verificación';

  @override
  String get verifyResendPassword => 'Reenviar enlace de contraseña';

  @override
  String get accessNoProfile =>
      'Tu cuenta no tiene un perfil asignado. Contacta al administrador.';

  @override
  String get accessInactive =>
      'Tu cuenta está desactivada. Contacta al administrador.';

  @override
  String get accessNoSection => 'No tienes acceso a esta sección.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsSubtitle =>
      'Preferencias personales de tu cuenta. No afectan a otros usuarios ni a los datos del restaurante.';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAppearanceHint =>
      'Elige cómo se ve la aplicación en este dispositivo y en tus próximos inicios de sesión.';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeSystemHint => 'Sigue el modo del dispositivo';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint =>
      'Idioma de la interfaz. Los nombres y datos registrados no se traducen.';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsCountryCurrency => 'País y moneda';

  @override
  String get settingsCountryCurrencyHint =>
      'La moneda cambia solo la presentación de los importes: los precios guardados siguen en soles (S/).';

  @override
  String get settingsCountry => 'País';

  @override
  String get settingsCurrency => 'Moneda de visualización';

  @override
  String get countryPe => 'Perú';

  @override
  String get countryUs => 'Estados Unidos';

  @override
  String get countryEu => 'Zona euro';

  @override
  String get currencyPen => 'Sol peruano (S/)';

  @override
  String get currencyUsd => 'Dólar estadounidense (\$)';

  @override
  String get currencyEur => 'Euro (€)';

  @override
  String settingsSuggestion(String language, String country, String currency) {
    return 'Sugerido por tu dispositivo: $language, $country, $currency.';
  }

  @override
  String get settingsUseSuggestion => 'Usar sugerencia';

  @override
  String get settingsApproxNote =>
      'Con una moneda distinta al sol, los importes muestran el valor original en S/ y, entre paréntesis, un equivalente aproximado e informativo.';

  @override
  String get settingsSave => 'Guardar cambios';

  @override
  String get settingsSaved => 'Preferencias guardadas.';

  @override
  String settingsSavedLocalOnly(String error) {
    return 'Se aplicaron en este dispositivo, pero no se pudieron sincronizar: $error';
  }

  @override
  String get settingsUnsaved => 'Tienes cambios sin guardar.';

  @override
  String get settingsDiscard => 'Descartar';

  @override
  String get ratesTitle => 'Tipos de cambio';

  @override
  String get ratesHint =>
      'Valores de referencia de Frankfurter (frankfurter.dev), de uso gratuito y sin clave. Son solo informativos: no modifican precios ni registros.';

  @override
  String get ratesRefresh => 'Actualizar';

  @override
  String get ratesLoading => 'Consultando tipos de cambio…';

  @override
  String ratesOneUnit(String from) {
    return '1 $from equivale a';
  }

  @override
  String ratesAsOf(String date) {
    return 'Tasa del $date';
  }

  @override
  String ratesCheckedAt(String date) {
    return 'Consultado el $date';
  }

  @override
  String get ratesStale =>
      'No se pudo actualizar. Se muestra el último dato disponible.';

  @override
  String get ratesUnavailable =>
      'Los tipos de cambio no están disponibles por ahora y no hay un dato guardado. La aplicación sigue funcionando con normalidad.';

  @override
  String get ratesUnavailableOffline =>
      'Sin conexión o el servicio no responde.';

  @override
  String get adminPedidosHoy => 'Pedidos hoy';

  @override
  String get adminPedidosAbiertos => 'Pedidos abiertos';

  @override
  String get adminMesasOcupadas => 'Mesas ocupadas';

  @override
  String get adminLugar => 'Lugar';

  @override
  String get adminResponsable => 'Responsable';

  @override
  String get adminProductos => 'Productos';

  @override
  String get adminEstado => 'Estado';

  @override
  String get adminPermisosDelRol => 'Permisos del rol';

  @override
  String get attendanceHoy => 'Hoy';

  @override
  String get attendanceHistorial => 'Historial';

  @override
  String get attendanceHorarios => 'Horarios';

  @override
  String get attendanceCorrecciones => 'Correcciones';

  @override
  String get attendanceTrabajador => 'Trabajador';

  @override
  String get attendanceTodos => 'Todos';

  @override
  String get attendanceTodas => 'Todas';

  @override
  String get attendanceTardanzas => 'Tardanzas';

  @override
  String get attendanceRegularizadas => 'Regularizadas';

  @override
  String get attendanceJornadasAbiertas => 'Jornadas abiertas';

  @override
  String get attendanceSinRegistros => 'Sin registros.';

  @override
  String get attendanceRegularizar => 'Regularizar';

  @override
  String get attendanceNuevoHorario => 'Nuevo horario';

  @override
  String get attendanceNoHayHorariosConfigurados =>
      'No hay horarios configurados.';

  @override
  String get attendanceRespuestaAlTrabajador => 'Respuesta al trabajador';

  @override
  String get attendanceEnviar => 'Enviar';

  @override
  String get attendanceSinSolicitudes => 'Sin solicitudes.';

  @override
  String get attendanceAprobar => 'Aprobar';

  @override
  String get attendanceRechazar => 'Rechazar';

  @override
  String get attendanceRestaurante => 'Restaurante';

  @override
  String get attendanceCerrar => 'Cerrar';

  @override
  String get attendanceEntrada => 'Entrada';

  @override
  String get attendanceSalida => 'Salida';

  @override
  String get attendanceTodasLasFechas => 'Todas las fechas';

  @override
  String get attendanceDepurarUbicaciones => 'Depurar ubicaciones';

  @override
  String get attendanceDepurar => 'Depurar';

  @override
  String get attendanceLatitud => 'Latitud';

  @override
  String get attendanceLongitud => 'Longitud';

  @override
  String get attendanceRadioMetros => 'Radio (metros)';

  @override
  String get attendancePrivacidad => 'Privacidad';

  @override
  String get attendanceDepurarUbicacionesAntiguas =>
      'Depurar ubicaciones antiguas';

  @override
  String get attendanceEscanearQrDeAsistencia => 'Escanear QR de asistencia';

  @override
  String get attendanceMostrarQrDeAsistencia => 'Mostrar QR de asistencia';

  @override
  String get attendanceTuRolNoPuedeGenerar =>
      'Tu rol no puede generar el QR de asistencia.';

  @override
  String get attendanceRenovarAhora => 'Renovar ahora';

  @override
  String get attendanceTuRolNoRegistraAsistencia =>
      'Tu rol no registra asistencia con QR.';

  @override
  String get attendanceAbrirAjustes => 'Abrir ajustes';

  @override
  String get attendanceFecha => 'Fecha';

  @override
  String get attendanceEntradaYSalida => 'Entrada y salida';

  @override
  String get attendanceMotivo => 'Motivo';

  @override
  String get attendanceEntradaHoraDeLima => 'Entrada (hora de Lima)';

  @override
  String get attendanceSalidaOpcional => 'Salida (opcional)';

  @override
  String get attendanceMotivoObligatorio => 'Motivo (obligatorio)';

  @override
  String get attendanceNombreDelTurno => 'Nombre del turno';

  @override
  String get attendanceInicio => 'Inicio';

  @override
  String get attendanceFin => 'Fin';

  @override
  String get attendanceToleranciaMinutos => 'Tolerancia (minutos)';

  @override
  String get attendanceActivo => 'Activo';

  @override
  String get attendanceHorarioAsignado => 'Horario asignado';

  @override
  String get attendanceSinHorario => 'Sin horario';

  @override
  String get auditSinActividadRegistrada => 'Sin actividad registrada.';

  @override
  String get cashierAbrirCaja => 'Abrir caja';

  @override
  String get cashierFondoInicialEnEfectivoS => 'Fondo inicial en efectivo (S/)';

  @override
  String get cashierCajaAbierta => 'Caja abierta';

  @override
  String get cashierRegistrarIngreso => 'Registrar ingreso';

  @override
  String get cashierRegistrarEgreso => 'Registrar egreso';

  @override
  String get cashierCerrarCaja => 'Cerrar caja';

  @override
  String get cashierMovimientosDeLaCaja => 'Movimientos de la caja';

  @override
  String get cashierSinIngresosNiEgresosRegistrados =>
      'Sin ingresos ni egresos registrados.';

  @override
  String get cashierCobrar => 'Cobrar';

  @override
  String get cashierPedidosEntregadosEnMesaAl =>
      'Pedidos entregados en mesa. Al cobrar, la mesa queda libre.';

  @override
  String get cashierIrACaja => 'Ir a Caja';

  @override
  String get cashierNoHayPedidosEntregadosPor =>
      'No hay pedidos entregados por cobrar.';

  @override
  String get cashierVentas => 'Ventas';

  @override
  String get cashierPedidosCobradosHorasDeLima =>
      'Pedidos cobrados. Horas de Lima.';

  @override
  String get cashierTotalVendido => 'Total vendido';

  @override
  String get cashierNoHayVentasEnEste => 'No hay ventas en este periodo.';

  @override
  String get cashierHistorialDeCajas => 'Historial de cajas';

  @override
  String get cashierMontoS => 'Monto (S/)';

  @override
  String get cashierConcepto => 'Concepto';

  @override
  String get cashierEfectivoContadoS => 'Efectivo contado (S/)';

  @override
  String get cashierEfectivoRecibidoS => 'Efectivo recibido (S/)';

  @override
  String get inventoryProveedores => 'Proveedores';

  @override
  String get inventoryNoSeBorranSeDesactivan =>
      'No se borran: se desactivan para conservar el historial de compras.';

  @override
  String get inventoryNuevoProveedor => 'Nuevo proveedor';

  @override
  String get inventoryEditar => 'Editar';

  @override
  String get inventoryAlRecibirUnaCompraEl =>
      'Al recibir una compra el stock sube y el costo de cada insumo se actualiza.';

  @override
  String get inventoryNuevaCompra => 'Nueva compra';

  @override
  String get inventoryRecibirCompra => 'Recibir compra';

  @override
  String get inventoryStockActualElStockSolo =>
      'Stock actual. El stock solo cambia con un movimiento.';

  @override
  String get inventoryNuevoInsumo => 'Nuevo insumo';

  @override
  String get inventoryNoHayInsumosParaMostrar => 'No hay insumos para mostrar.';

  @override
  String get inventoryCosto => 'Costo';

  @override
  String get inventoryMovimientos => 'Movimientos';

  @override
  String get inventoryRecetas => 'Recetas';

  @override
  String get inventoryNoHayPlatosEnLa => 'No hay platos en la carta.';

  @override
  String get inventoryT0CostoNoRegistrado => '0 = costo no registrado.';

  @override
  String get inventorySumar => 'Sumar';

  @override
  String get inventoryRestar => 'Restar';

  @override
  String get inventoryRucOpcional => 'RUC (opcional)';

  @override
  String get inventoryContacto => 'Contacto';

  @override
  String get inventoryEligeElProveedorYLos =>
      'Elige el proveedor y los insumos que le compras.';

  @override
  String get inventoryProveedor => 'Proveedor';

  @override
  String get inventoryCantidadYCostoPorUnidad =>
      'Cantidad y costo por unidad de cada insumo.';

  @override
  String get inventoryQuitar => 'Quitar';

  @override
  String get inventoryAgregarInsumo => 'Agregar insumo';

  @override
  String get inventoryCancelarCompra => 'Cancelar compra';

  @override
  String get inventoryInsumo => 'Insumo';

  @override
  String get inventoryAbrir => 'Abrir';

  @override
  String get inventoryFotoOpcional => 'Foto (opcional)';

  @override
  String get inventoryNombre => 'Nombre';

  @override
  String get inventoryUnidad => 'Unidad';

  @override
  String get inventoryAgregarInsumos => 'Agregar insumos';

  @override
  String get inventoryBuscarPorNombre => 'Buscar por nombre';

  @override
  String get inventoryDisponibilidad => 'Disponibilidad';

  @override
  String get inventoryAnterior => 'Anterior';

  @override
  String get inventorySiguiente => 'Siguiente';

  @override
  String get kitchenNoSePudoCargarEl => 'No se pudo cargar el detalle.';

  @override
  String get kitchenFaltaStock => 'Falta stock';

  @override
  String get menuNoTienesPermisosParaAdministrar =>
      'No tienes permisos para administrar la carta.';

  @override
  String get menuNuevoPlato => 'Nuevo plato';

  @override
  String get menuPlatos => 'Platos';

  @override
  String get menuEditarPlato => 'Editar plato';

  @override
  String get menuImagenNoDisponible => 'Imagen no disponible';

  @override
  String get menuPrecioS => 'Precio (S/)';

  @override
  String get menuQuitarFoto => 'Quitar foto';

  @override
  String get menuUrlHttpsDeLaImagen => 'URL HTTPS de la imagen (opcional)';

  @override
  String get orderTocaUnPedidoParaVer => 'Toca un pedido para ver su detalle.';

  @override
  String get orderPlato => 'Plato';

  @override
  String get orderCantidad => 'Cantidad';

  @override
  String get orderObservacionesOpcional => 'Observaciones (opcional)';

  @override
  String get orderConfirmar => 'Confirmar';

  @override
  String get orderCancelarUnPedidoYaEntregado =>
      'Cancelar un pedido ya entregado';

  @override
  String get orderEntiendoContinuar => 'Entiendo, continuar';

  @override
  String get orderDetalleDelPedido => 'Detalle del pedido';

  @override
  String get orderElPedidoNoExiste => 'El pedido no existe.';

  @override
  String get orderEstePedidoYaNoAdmite => 'Este pedido ya no admite cambios.';

  @override
  String get orderRetirar => 'Retirar';

  @override
  String get orderMarcarEntregado => 'Marcar entregado';

  @override
  String get orderCancelarPedido => 'Cancelar pedido';

  @override
  String get orderRegistrarPedido => 'Registrar pedido';

  @override
  String get reportPedidosCobradosEnCajaHoras =>
      'Pedidos cobrados en Caja. Horas de Lima.';

  @override
  String get reportPorCajero => 'Por cajero';

  @override
  String get reportAnalizarPlatosVendidos => 'Analizar platos vendidos';

  @override
  String get reportCostoYMargenEstimadosCon =>
      'Costo y margen estimados con el costo vigente de los insumos.';

  @override
  String get reportNoHayPlatosVendidosEn =>
      'No hay platos vendidos en este periodo.';

  @override
  String get reportJornadasYHorasPorPersona =>
      'Jornadas y horas por persona. Solo informa; no calcula pagos ni sanciones.';

  @override
  String get reportNoHayAsistenciasEnEste =>
      'No hay asistencias en este periodo.';

  @override
  String get reportValorDelStockActualCompras =>
      'Valor del stock actual, compras recibidas y mermas del periodo.';

  @override
  String get reportMovimientosDelPeriodo => 'Movimientos del periodo';

  @override
  String get reportInsumosConStockBajo => 'Insumos con stock bajo';

  @override
  String get reportNinguno => 'Ninguno.';

  @override
  String get reservationNoHayReservacionesEnEsta =>
      'No hay reservaciones en esta vista.';

  @override
  String get reservationVerPedido => 'Ver pedido';

  @override
  String get reservationSentarYAbrirPedido => 'Sentar y abrir pedido';

  @override
  String get reservationMesa => 'Mesa';

  @override
  String get reservationNombreDelCliente => 'Nombre del cliente';

  @override
  String get reservationNotasOpcional => 'Notas (opcional)';

  @override
  String get roleAccesoPorAsistencia => 'Acceso por asistencia';

  @override
  String get staffNoHayRestriccionesRegistradas =>
      'No hay restricciones registradas.';

  @override
  String get staffLevantar => 'Levantar';

  @override
  String get staffTrabajadorRegistrado => 'Trabajador registrado';

  @override
  String get staffEnviarBienvenidaPorWhatsapp =>
      'Enviar bienvenida por WhatsApp';

  @override
  String get staffFinalizar => 'Finalizar';

  @override
  String get staffPuedeRegularizarMarcaciones =>
      'Puede regularizar marcaciones';

  @override
  String get staffSuspender => 'Suspender';

  @override
  String get staffDarDeBaja => 'Dar de baja';

  @override
  String get staffReactivar => 'Reactivar';

  @override
  String get staffNoTienesPermisosParaModificar =>
      'No tienes permisos para modificar este perfil.';

  @override
  String get staffDatosPersonales => 'Datos personales';

  @override
  String get staffNombres => 'Nombres';

  @override
  String get staffApellidos => 'Apellidos';

  @override
  String get staffTipoDeDocumento => 'Tipo de documento';

  @override
  String get staffCorreo => 'Correo';

  @override
  String get staffCelular => 'Celular';

  @override
  String get staffCelularAlternativoOpcional =>
      'Celular alternativo (opcional)';

  @override
  String get staffPuesto => 'Puesto';

  @override
  String get staffRol => 'Rol';

  @override
  String get staffFechaDeIngreso => 'Fecha de ingreso';

  @override
  String get staffTipoDeMotivo => 'Tipo de motivo';

  @override
  String get staffMotivoConfidencial => 'Motivo (confidencial)';

  @override
  String get tableUnirMesas => 'Unir mesas';

  @override
  String get tableNuevaMesa => 'Nueva mesa';

  @override
  String get tableColaborar => 'Colaborar';

  @override
  String get tableEditarMesa => 'Editar mesa';

  @override
  String get tableSepararMesas => 'Separar mesas';

  @override
  String get tableNoHayMesasLibresPara => 'No hay mesas libres para unir.';

  @override
  String get tableCapacidad => 'Capacidad';

  @override
  String get tableMesaActiva => 'Mesa activa';

  @override
  String get userNuevoTrabajador => 'Nuevo trabajador';

  @override
  String get userSinResultados => 'Sin resultados.';

  @override
  String get userBuscarPorNombreDocumentoO =>
      'Buscar por nombre, documento o correo';

  @override
  String get userTodosLosRoles => 'Todos los roles';

  @override
  String get userTodosLosEstados => 'Todos los estados';

  @override
  String get utensilDisponiblesYEnUsoLas =>
      'Disponibles y en uso. Las existencias solo cambian con un movimiento.';

  @override
  String get utensilNuevoUtensilio => 'Nuevo utensilio';

  @override
  String get utensilNoHayUtensiliosParaMostrar =>
      'No hay utensilios para mostrar.';

  @override
  String get utensilPorMesero => 'Por mesero';

  @override
  String get utensilLoQueCadaMeseroTiene =>
      'Lo que cada mesero tiene en uso ahora.';

  @override
  String get utensilNadieTieneUtensiliosEnUso =>
      'Nadie tiene utensilios en uso.';

  @override
  String get utensilCostoPorUnidadS => 'Costo por unidad (S/)';

  @override
  String get waiterMisPedidos => 'Mis pedidos';

  @override
  String adminBienvenido(Object p1) {
    return 'Bienvenido, $p1';
  }

  @override
  String adminResumenGeneralDelRestaurante(Object p1) {
    return '$p1 · resumen general del restaurante';
  }

  @override
  String get adminUltimosPedidos => 'Últimos pedidos';

  @override
  String get attendancePresentes => 'Presentes';

  @override
  String get attendancePuntuales => 'Puntuales';

  @override
  String get attendanceAusencias => 'Ausencias';

  @override
  String get attendancePresentesAhora => 'Presentes ahora';

  @override
  String get attendanceMarcacionRegistradaYAuditada =>
      'Marcación registrada y auditada.';

  @override
  String get attendanceRegistrarMarcacion => 'Registrar marcación';

  @override
  String get attendanceOpenstreetmap => '© OpenStreetMap';

  @override
  String attendanceDistanciaAlRestauranteM(Object p1) {
    return 'Distancia al restaurante: $p1 m';
  }

  @override
  String attendancePrecisionDelGpsM(Object p1) {
    return 'Precisión del GPS: ±$p1 m';
  }

  @override
  String attendanceActivos(Object p1) {
    return 'Activos ($p1)';
  }

  @override
  String get attendanceUbicacion => 'Ubicación';

  @override
  String get attendanceMarcacion => 'Marcación';

  @override
  String get attendanceUbicacionGuardada => 'Ubicación guardada.';

  @override
  String attendanceSeDepuraronRegistros(int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: 'Se depuraron $p1 registros.',
      one: 'Se depuró 1 registro.',
    );
    return '$_temp0';
  }

  @override
  String get attendanceGuardarUbicacion => 'Guardar ubicación';

  @override
  String get attendanceSolicitarCorreccion => 'Solicitar corrección';

  @override
  String get attendanceAunNoTienesMarcaciones => 'Aún no tienes marcaciones.';

  @override
  String attendanceNoSePudoUsar(Object p1) {
    return 'No se pudo usar la cámara: $p1';
  }

  @override
  String get attendanceRegistrarPendienteDeRevision =>
      'Registrar pendiente de revisión';

  @override
  String get attendanceQueCorregir => 'Qué corregir';

  @override
  String get attendanceMarcacionSupervisada => 'Marcación supervisada';

  @override
  String get attendanceTurnoNocturnoTerminaAl =>
      'Turno nocturno: termina al día siguiente.';

  @override
  String get attendanceDiasEnQueInicia => 'Días en que inicia el turno';

  @override
  String cashierAbiertaPorHoraDe(Object p1, Object p2) {
    return 'Abierta por $p1$p2 (hora de Lima).';
  }

  @override
  String cashierVuelto(Object p1) {
    return 'Vuelto $p1';
  }

  @override
  String get cashierAunNoHayCajas => 'Aún no hay cajas registradas.';

  @override
  String get cashierAbierta => 'Abierta';

  @override
  String cashierNota(Object p1) {
    return 'Nota: $p1';
  }

  @override
  String cashierRegistrar(Object p1) {
    return 'Registrar $p1';
  }

  @override
  String cashierCobrar2(Object p1) {
    return 'Cobrar · $p1';
  }

  @override
  String cashierAtendio(Object p1) {
    return 'Atendió: $p1';
  }

  @override
  String get inventoryAunNoHayProveedores => 'Aún no hay proveedores.';

  @override
  String get inventoryInactivo => 'Inactivo';

  @override
  String get inventoryAunNoHayCompras => 'Aún no hay compras.';

  @override
  String inventoryMotivo(Object p1) {
    return 'Motivo: $p1';
  }

  @override
  String inventoryTodos(Object p1) {
    return 'Todos ($p1)';
  }

  @override
  String inventoryStockBajo(Object p1) {
    return 'Stock bajo ($p1)';
  }

  @override
  String get inventoryAgotado => 'Agotado';

  @override
  String get inventoryStockBajo2 => 'Stock bajo';

  @override
  String get inventoryLosUltimos100Son =>
      'Los últimos 100. Son de solo lectura: no se editan ni se borran.';

  @override
  String get inventoryAunNoHayMovimientos => 'Aún no hay movimientos.';

  @override
  String get inventoryInsumosPorPorcionDe =>
      'Insumos por porción de cada plato. El costo y el margen los ve la administración.';

  @override
  String inventoryCosto2(Object p1) {
    return 'Costo · $p1';
  }

  @override
  String inventoryCostoPorS(Object p1) {
    return 'Costo por $p1 (S/)';
  }

  @override
  String inventoryStockActual(Object p1) {
    return 'Stock actual: $p1';
  }

  @override
  String inventoryCantidad(Object p1) {
    return 'Cantidad ($p1)';
  }

  @override
  String get inventoryNombreORazonSocial => 'Nombre o razón social';

  @override
  String get inventoryTelefono => 'Teléfono';

  @override
  String inventoryInsumo2(Object p1) {
    return 'Insumo $p1';
  }

  @override
  String inventoryReceta(Object p1) {
    return 'Receta · $p1';
  }

  @override
  String get inventoryCantidadDeCadaInsumo =>
      'Cantidad de cada insumo por porción.';

  @override
  String inventoryCant(Object p1) {
    return 'Cant. ($p1)';
  }

  @override
  String inventoryCostoPorPorcionS(Object p1) {
    return 'Costo por porción: S/ $p1';
  }

  @override
  String get inventoryEscanearCodigoDeBarras => 'Escanear código de barras';

  @override
  String get inventoryBuscandoProducto => 'Buscando producto…';

  @override
  String get inventoryCamara => 'Cámara';

  @override
  String get inventoryGaleria => 'Galería';

  @override
  String inventoryStockMinimo(Object p1) {
    return 'Stock mínimo ($p1)';
  }

  @override
  String get kitchenIniciaSesionParaVer => 'Inicia sesión para ver la cocina.';

  @override
  String get kitchenPedidosRegistradosDelMas =>
      'Pedidos registrados, del más antiguo al más reciente. Hora de Lima.';

  @override
  String get kitchenSinPedidosAqui => 'Sin pedidos aquí.';

  @override
  String get kitchenForzarListo => 'Forzar «Listo»';

  @override
  String get menuAdministracionDeLaCarta => 'Administración de la carta';

  @override
  String get menuNuevaCategoria => 'Nueva categoría';

  @override
  String get menuCategorias => 'Categorías';

  @override
  String get menuCreaUnaCategoriaAntes =>
      'Crea una categoría antes de agregar platos.';

  @override
  String get menuEditarCategoria => 'Editar categoría';

  @override
  String get menuAunNoHayPlatos => 'Aún no hay platos registrados.';

  @override
  String get menuAunNoHayCategorias => 'Aún no hay categorías en la carta.';

  @override
  String get menuDescripcion => 'Descripción';

  @override
  String get menuCategoria => 'Categoría';

  @override
  String get orderAunNoHayPedidos => 'Aún no hay pedidos para mostrar.';

  @override
  String orderResponsable(Object p1) {
    return 'Responsable: $p1';
  }

  @override
  String get orderAunNoHayProductos => 'Aún no hay productos en este pedido.';

  @override
  String get orderAnadirPlato => 'Añadir plato';

  @override
  String get orderCancelarElPedidoY => '¿Cancelar el pedido y liberar la mesa?';

  @override
  String get orderMotivoDeLaCancelacion => 'Motivo de la cancelación';

  @override
  String reportVentas(Object p1) {
    return 'Ventas · $p1';
  }

  @override
  String get reportPorMetodoDePago => 'Por método de pago';

  @override
  String get reportPorDia => 'Por día';

  @override
  String reportPlatos(Object p1) {
    return 'Platos · $p1';
  }

  @override
  String reportAsistencia(Object p1) {
    return 'Asistencia · $p1';
  }

  @override
  String reportInventarioYCostos(Object p1) {
    return 'Inventario y costos · $p1';
  }

  @override
  String get reservationIniciaSesionParaVer =>
      'Inicia sesión para ver reservaciones.';

  @override
  String get reservationHorasEnLimaCada =>
      'Horas en Lima. Cada reservación ocupa la mesa 2 horas.';

  @override
  String get reservationNuevaReservacion => 'Nueva reservación';

  @override
  String reservationNotas(Object p1) {
    return 'Notas: $p1';
  }

  @override
  String reservationMotivoDeCancelacion(Object p1) {
    return 'Motivo de cancelación: $p1';
  }

  @override
  String get reservationNoAsistio => 'No asistió';

  @override
  String get reservationCancelarLaReservacion => '¿Cancelar la reservación?';

  @override
  String reservationMesaPersonas(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 personas',
      one: '1 persona',
    );
    return 'Mesa $p1 · $_temp0';
  }

  @override
  String get reservationNumeroDePersonas => 'Número de personas';

  @override
  String rolePermisosDe(Object p1) {
    return 'Permisos de $p1';
  }

  @override
  String get roleModulo => 'Módulo';

  @override
  String rolePermitido(Object p1) {
    return 'Permitido: $p1';
  }

  @override
  String roleSinPermiso(Object p1) {
    return 'Sin permiso: $p1';
  }

  @override
  String get staffNuevaRestriccion => 'Nueva restricción';

  @override
  String staffRestriccion(Object p1) {
    return 'Restricción · $p1';
  }

  @override
  String get staffJustificacionParaLevantarla =>
      'Justificación para levantarla';

  @override
  String get staffRestriccionDeRecontratacion =>
      'Restricción de recontratación';

  @override
  String get staffDniOCarneDe => 'DNI o carné de extranjería';

  @override
  String get staffJustificacionConfidencial => 'Justificación (confidencial)';

  @override
  String get staffFechaDeRevision => 'Fecha de revisión';

  @override
  String get staffReintentarEnvio => 'Reintentar envío';

  @override
  String get staffSolicitandoElEnlaceA => 'Solicitando el enlace a Firebase…';

  @override
  String get staffElCorreoEsEl => 'El correo es el acceso a la aplicación.';

  @override
  String get staffSoloLoVeraEl => 'Solo lo verá el Superadmin.';

  @override
  String get staffConfirmoQueDeseoRealizar =>
      'Confirmo que deseo realizar esta acción.';

  @override
  String get tableIniciaSesionParaConsultar =>
      'Inicia sesión para consultar mesas.';

  @override
  String get tableAunNoHayMesas => 'Aún no hay mesas registradas.';

  @override
  String get tableNumeroUnicoDeMesa => 'Número único de mesa';

  @override
  String get userRegistrandoTrabajadorYSolicitando =>
      'Registrando trabajador y solicitando los correos a Firebase…';

  @override
  String userPaginaDeTrabajadores(Object p1, Object p2, int p3) {
    String _temp0 = intl.Intl.pluralLogic(
      p3,
      locale: localeName,
      other: '$p3 trabajadores',
      one: '1 trabajador',
    );
    return 'Página $p1 de $p2 · $_temp0';
  }

  @override
  String get utensilSinDisponibles => 'Sin disponibles';

  @override
  String get utensilStockMinimo => 'Stock mínimo';

  @override
  String get msgUtensilSoloLaAdministracionGestiona =>
      'Solo la administración gestiona el catálogo.';

  @override
  String get msgUtensilSoloLaAdministracionRegistra =>
      'Solo la administración registra altas y ajustes.';

  @override
  String get msgUtensilEligeAlMesero => 'Elige al mesero.';

  @override
  String get msgUtensilEsteMovimientoNoSe =>
      'Este movimiento no se asigna a un mesero.';

  @override
  String get msgUtensilMotivoDe120Caracteres =>
      'Motivo de 120 caracteres como máximo.';

  @override
  String msgUtensilSoloHayDisponibles(Object p1) {
    return 'Solo hay $p1 disponibles.';
  }

  @override
  String get msgUtensilElUtensilioYaNo => 'El utensilio ya no existe.';

  @override
  String get msgUtensilElUtensilioEstaDesactivado =>
      'El utensilio está desactivado.';

  @override
  String msgUtensilNoHaySuficientesDisponibles(Object p1) {
    return 'No hay suficientes disponibles ($p1).';
  }

  @override
  String msgUtensilEsaPersonaSoloTiene(Object p1) {
    return 'Esa persona solo tiene $p1 en uso de este utensilio.';
  }

  @override
  String get msgTableEligeAlMenosDos => 'Elige al menos dos mesas para unir.';

  @override
  String get msgTableSePuedenUnirHasta =>
      'Se pueden unir hasta 4 mesas en un grupo.';

  @override
  String get msgTableLaMesaPrincipalNo =>
      'La mesa principal no puede unirse a sí misma.';

  @override
  String get msgTableYaExisteUnaMesa => 'Ya existe una mesa con ese número.';

  @override
  String get msgTableLaMesaYaNo => 'La mesa ya no existe.';

  @override
  String get msgTableNoPuedesDesactivarUna2 =>
      'No puedes desactivar una mesa con pedido activo.';

  @override
  String get msgTableNoPuedesDesactivarUna =>
      'No puedes desactivar una mesa unida: sepárala primero.';

  @override
  String get msgTableEstaMesaNoTiene => 'Esta mesa no tiene un grupo.';

  @override
  String get msgTableElGrupoTieneUn =>
      'El grupo tiene un pedido activo: cóbralo o cancélalo antes de separar las mesas.';

  @override
  String get msgStaffNoSePudoAbrir =>
      'No se pudo abrir WhatsApp. Verifica que esté instalado.';

  @override
  String get msgStaffLosNombres => 'Los nombres';

  @override
  String get msgStaffLosApellidos => 'Los apellidos';

  @override
  String get msgStaffYaExisteUnTrabajador2 =>
      'Ya existe un trabajador (activo o dado de baja) con ese documento.';

  @override
  String get msgStaffYaExisteUnTrabajador =>
      'Ya existe un trabajador (activo o dado de baja) con ese correo.';

  @override
  String get msgStaffNoPuedesAsignarEse => 'No puedes asignar ese rol.';

  @override
  String get msgStaffEseDocumentoYaEsta =>
      'Ese documento ya está asignado a otro trabajador (activo o dado de baja).';

  @override
  String get msgStaffElTrabajadorYaEsta =>
      'El trabajador ya está en ese estado.';

  @override
  String get msgStaffSeleccionaElMotivoDe =>
      'Selecciona el motivo de la baja o suspensión.';

  @override
  String get msgStaffUnaRenunciaEsUna =>
      'Una renuncia es una baja, no una suspensión.';

  @override
  String get msgStaffSoloElSuperadminPuede =>
      'Solo el Superadmin puede autorizar.';

  @override
  String get msgStaffSoloSeAutorizaA => 'Solo se autoriza a administradores.';

  @override
  String get msgStaffElDocumentoActualTiene =>
      'El documento actual tiene una restricción de recontratación. Solo el Superadmin puede corregirlo para trasladarla sin perder su historial.';

  @override
  String get msgStaffElDocumentoNuevoYa =>
      'El documento nuevo ya tiene su propia restricción de recontratación; no se puede trasladar otra encima.';

  @override
  String get msgStaffLaFechaDeRevision =>
      'La fecha de revisión debe ser futura.';

  @override
  String get msgStaffSoloElSuperadminGestiona =>
      'Solo el Superadmin gestiona restricciones de recontratación.';

  @override
  String get msgReservationEligeUnaMesaActiva => 'Elige una mesa activa.';

  @override
  String msgReservationLaMesaEsPara(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 personas',
      one: '1 persona',
    );
    return 'La mesa $p1 es para $_temp0 como máximo.';
  }

  @override
  String get msgReservationLaReservacionDebeSer =>
      'La reservación debe ser en una fecha y hora futuras.';

  @override
  String msgReservationLaMesaYaEsta(Object p1, Object p2, Object p3) {
    return 'La mesa $p1 ya está reservada a las $p2 (cada reserva ocupa $p3 horas).';
  }

  @override
  String get msgReservationSoloSeConfirmanReservaciones =>
      'Solo se confirman reservaciones pendientes.';

  @override
  String get msgReservationEstaReservacionYaNo =>
      'Esta reservación ya no admite cambios.';

  @override
  String get msgReservationSoloSeMarcaNo =>
      'Solo se marca «No asistió» pasada la hora.';

  @override
  String get msgReservationConfirmaLaReservacionAntes =>
      'Confirma la reservación antes de sentar a los clientes.';

  @override
  String get msgReservationLaReservacionYaNo =>
      'La reservación ya no está confirmada; no se abrió ningún pedido.';

  @override
  String msgReservationLaMesaEstaOcupada(Object p1) {
    return 'La mesa $p1 está ocupada. La reservación sigue confirmada.';
  }

  @override
  String get msgOrderEseCambioDeEstado =>
      'Ese cambio de estado de cocina no es válido.';

  @override
  String get msgOrderSoloSeFuerzaEl => 'Solo se fuerza el paso a «Listo».';

  @override
  String get msgOrderElMotivoDebeTener =>
      'El motivo debe tener de 10 a 200 caracteres.';

  @override
  String get msgOrderNoSeEncontroEl => 'No se encontró el perfil responsable.';

  @override
  String get msgOrderUnPedidoDeMesa =>
      'Un pedido de mesa se abre desde la mesa.';

  @override
  String get msgOrderNoPuedesColaborarEn =>
      'No puedes colaborar en este pedido: ya fue registrado, ya no está activo o ya colaboras en él.';

  @override
  String get msgOrderElPedidoYaNo => 'El pedido ya no es editable.';

  @override
  String get msgOrderMaximo50PlatosDiferentes =>
      'Máximo 50 platos diferentes por pedido.';

  @override
  String get msgOrderElPlatoYaEsta =>
      'El plato ya está agregado. Edita su cantidad.';

  @override
  String get msgOrderElPlatoYaNo => 'El plato ya no está disponible.';

  @override
  String get msgOrderLaCategoriaYaNo => 'La categoría ya no está activa.';

  @override
  String get msgOrderElProductoYaFue => 'El producto ya fue retirado.';

  @override
  String get msgOrderLaMesaNoEsta => 'La mesa no está activa.';

  @override
  String get msgOrderOtroPedidoYaOcupa => 'Otro pedido ya ocupa esta mesa.';

  @override
  String get msgOrderTransicionDeEstadoNo => 'Transición de estado no válida.';

  @override
  String get msgOrderElPedidoNoEsta => 'El pedido no está en la cocina.';

  @override
  String msgOrderOtroUsuarioYaLo(Object p1) {
    return 'Otro usuario ya lo movió: ahora está «$p1». Se actualizará.';
  }

  @override
  String get msgOrderEstePedidoYaDesconto =>
      'Este pedido ya descontó su inventario.';

  @override
  String get msgOrderAgregaAlMenosUn =>
      'Agrega al menos un plato antes de registrar.';

  @override
  String get msgMenuNoSePudoReducir =>
      'No se pudo reducir la foto lo suficiente. Elige otra más simple.';

  @override
  String get msgMenuNoSePudoLeer =>
      'No se pudo leer la imagen. Usa una foto JPG, PNG o WebP.';

  @override
  String msgMenuNoSePudoCargar(Object p1) {
    return 'No se pudo cargar la carta: Firestore denegó la lectura de “$p1”. Contacta al administrador para revisar las reglas publicadas.';
  }

  @override
  String msgMenuFirestoreDenegoGuardarEn(Object p1) {
    return 'Firestore denegó guardar en “$p1”. Se requiere un perfil admin o superadmin activo, datos válidos y las reglas de la carta publicadas.';
  }

  @override
  String msgMenuFirestoreDenegoSeRequiere(Object p1) {
    return 'Firestore denegó $p1. Se requiere un perfil admin o superadmin activo, una foto de hasta 100 KB y las reglas publicadas.';
  }

  @override
  String get msgInventoryElCodigoDeBarras =>
      'El código de barras no es válido.';

  @override
  String msgInventoryNombre(Object p1) {
    return 'Nombre: $p1';
  }

  @override
  String get msgInventoryElStockMinimoNo => 'El stock mínimo no es válido.';

  @override
  String get msgInventoryElCostoNoEs => 'El costo no es válido.';

  @override
  String get msgInventoryLasComprasSeRegistran =>
      'Las compras se registran recibiendo una compra.';

  @override
  String get msgInventoryLaCantidadNoEs => 'La cantidad no es válida.';

  @override
  String get msgInventoryElInsumoEstaDesactivado =>
      'El insumo está desactivado.';

  @override
  String msgInventoryNoHayStockSuficiente2(Object p1) {
    return 'No hay stock suficiente ($p1).';
  }

  @override
  String get msgInventoryElStockResultanteEs =>
      'El stock resultante es demasiado alto.';

  @override
  String get msgInventoryTelefono20OContacto =>
      'Teléfono (20) o contacto (80) demasiado largo.';

  @override
  String get msgInventoryEligeUnProveedorActivo => 'Elige un proveedor activo.';

  @override
  String get msgInventoryAgregaAlMenosUn => 'Agrega al menos un insumo.';

  @override
  String msgInventoryUnaCompraAdmiteHasta(Object p1) {
    return 'Una compra admite hasta $p1 insumos.';
  }

  @override
  String get msgInventoryUnInsumoSoloPuede2 =>
      'Un insumo solo puede aparecer una vez en la compra.';

  @override
  String msgInventoryCantidadNoValidaEn(Object p1) {
    return 'Cantidad no válida en «$p1».';
  }

  @override
  String msgInventoryCostoNoValidoEn(Object p1) {
    return 'Costo no válido en «$p1».';
  }

  @override
  String get msgInventoryLaCompraDebeRecibirla =>
      'La compra debe recibirla otra persona de la administración.';

  @override
  String msgInventoryUnaRecetaAdmiteHasta(Object p1) {
    return 'Una receta admite hasta $p1 insumos.';
  }

  @override
  String get msgInventoryUnInsumoSoloPuede =>
      'Un insumo solo puede aparecer una vez en la receta.';

  @override
  String get msgInventoryTodasLasCantidadesDeben =>
      'Todas las cantidades deben ser mayores que cero.';

  @override
  String msgInventoryLaCantidadDeEs(Object p1) {
    return 'La cantidad de «$p1» es demasiado alta.';
  }

  @override
  String msgInventoryElPedidoUsaMas(Object p1) {
    return 'El pedido usa más de $p1 insumos distintos y no se puede descontar de una vez. Avisa a la administración.';
  }

  @override
  String get msgInventoryEseCodigoDeBarras =>
      'Ese código de barras ya está registrado en otro insumo.';

  @override
  String get msgInventoryElInsumoYaNo2 => 'El insumo ya no existe.';

  @override
  String get msgInventoryNoHayStockSuficiente =>
      'No hay stock suficiente para esa salida.';

  @override
  String get msgInventoryElProveedorYaNo => 'El proveedor ya no existe.';

  @override
  String get msgInventoryLaCompraTieneLineas =>
      'La compra tiene líneas ilegibles y no se puede recibir.';

  @override
  String msgInventoryElInsumoYaNo(Object p1) {
    return 'El insumo «$p1» ya no existe.';
  }

  @override
  String get msgInventoryEstaCompraYaNo => 'Esta compra ya no está pendiente.';

  @override
  String get msgInventoryTuSesionYaNo => 'Tu sesión ya no está activa.';

  @override
  String get msgCashierElFondoInicialNo => 'El fondo inicial no es válido.';

  @override
  String get msgCashierElMontoNoEs => 'El monto no es válido.';

  @override
  String get msgCashierSoloSeCobranPedidos =>
      'Solo se cobran pedidos registrados y ya entregados en la mesa.';

  @override
  String get msgCashierElPedidoNoTiene => 'El pedido no tiene total.';

  @override
  String get msgCashierElEfectivoRecibidoNo =>
      'El efectivo recibido no alcanza para el total.';

  @override
  String get msgCashierElEfectivoContadoNo =>
      'El efectivo contado no es válido.';

  @override
  String get msgCashierHayDiferenciaEntreLo =>
      'Hay diferencia entre lo contado y lo esperado: explica el motivo.';

  @override
  String get msgCashierNoSeEncontroTu => 'No se encontró tu perfil.';

  @override
  String get msgCashierYaHayUnaCaja => 'Ya hay una caja abierta.';

  @override
  String get msgCashierLaCajaYaNo => 'La caja ya no está abierta.';

  @override
  String get msgCashierAbreLaCajaAntes => 'Abre la caja antes de cobrar.';

  @override
  String get msgCashierEstePedidoYaFue => 'Este pedido ya fue cobrado.';

  @override
  String get msgCashierElPedidoYaNo =>
      'El pedido ya no está pendiente de cobro.';

  @override
  String get msgCashierElPedidoAunNo =>
      'El pedido aún no fue entregado en la mesa.';

  @override
  String get msgCashierLaMesaNoEsta =>
      'La mesa no está vinculada a este pedido.';

  @override
  String get msgCashierEstaCajaYaFue => 'Esta caja ya fue cerrada.';

  @override
  String get msgAttendanceNoEstasAutorizadoA2 =>
      'No estás autorizado a regularizar marcaciones.';

  @override
  String get msgAttendanceNoPuedesRegularizarTu =>
      'No puedes regularizar tu propia asistencia.';

  @override
  String get msgAttendanceNoTienesPermisoSobre =>
      'No tienes permiso sobre este trabajador.';

  @override
  String get msgAttendanceDescribeElMotivoMinimo =>
      'Describe el motivo (mínimo 10 caracteres).';

  @override
  String get msgAttendanceLaEntradaNoPuede => 'La entrada no puede ser futura.';

  @override
  String get msgAttendanceLaSalidaDebeSer =>
      'La salida debe ser posterior a la entrada.';

  @override
  String get msgAttendanceLaSalidaNoPuede => 'La salida no puede ser futura.';

  @override
  String get msgAttendanceTuCuentaNoEsta => 'Tu cuenta no está activa.';

  @override
  String get msgAttendanceFechaInvalida => 'Fecha inválida.';

  @override
  String get msgAttendanceNoTienesPermisoPara =>
      'No tienes permiso para configurar horarios.';

  @override
  String get msgAttendanceNoEstasAutorizadoA =>
      'No estás autorizado a resolver correcciones.';

  @override
  String get msgAttendanceEscribeUnaRespuestaPara =>
      'Escribe una respuesta para el trabajador.';

  @override
  String msgCommonEsObligatorio(Object p1) {
    return '$p1 es obligatorio.';
  }

  @override
  String get msgCommonElCorreo => 'El correo';

  @override
  String get msgCommonIngresaUnCorreoValido => 'Ingresa un correo válido.';

  @override
  String get msgCommonLaContrasena => 'La contraseña';

  @override
  String get msgCommonMinimo6Caracteres => 'Mínimo 6 caracteres.';

  @override
  String get msgCommonElDni => 'El DNI';

  @override
  String get msgCommonElDniDebeTener => 'El DNI debe tener 8 dígitos.';

  @override
  String get msgCommonElCarneDeExtranjeria => 'El carné de extranjería';

  @override
  String get msgCommonElCarneDebeTener =>
      'El carné debe tener entre 9 y 12 letras o números.';

  @override
  String get msgCommonElCelular => 'El celular';

  @override
  String get msgCommonElCelularDebeTener =>
      'El celular debe tener 9 dígitos y empezar con 9.';

  @override
  String msgCommonNoEsValido(Object p1) {
    return '$p1 no es válido.';
  }

  @override
  String get msgCommonElMotivo => 'El motivo';

  @override
  String msgCommonDescribeElMotivoMinimo(Object p1) {
    return 'Describe el motivo (mínimo $p1 caracteres).';
  }

  @override
  String get msgCommonNoSeRecibioRespuesta2 =>
      'No se recibió respuesta a tiempo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String msgCommonNoSeRecibioRespuesta(Object p1) {
    return 'No se recibió respuesta a tiempo ($p1 s). No se pudo confirmar la operación: revisa tu conexión e inténtalo de nuevo.';
  }

  @override
  String get errUnexpected =>
      'Ocurrió un error inesperado. Intenta nuevamente.';

  @override
  String get errInvalidEmail => 'El correo electrónico no es válido.';

  @override
  String get errUserDisabled => 'Esta cuenta ha sido deshabilitada.';

  @override
  String get errWrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errTooManyRequests => 'Demasiados intentos. Espera unos minutos.';

  @override
  String get errNetwork => 'Sin conexión. Revisa tu red e intenta de nuevo.';

  @override
  String get errEmailInUse =>
      'Ya existe una cuenta de acceso con ese correo. Si no tiene ficha, pide al Superadmin eliminarla en Authentication.';

  @override
  String get errPermissionDenied =>
      'No tienes permisos para realizar esta acción.';

  @override
  String get errUnavailable => 'Servicio no disponible. Intenta más tarde.';

  @override
  String get errQuotaExceeded =>
      'Firebase alcanzó su límite de correos por hoy. Intenta más tarde.';

  @override
  String get errInternal =>
      'Firebase no pudo procesar la solicitud. Intenta de nuevo.';

  @override
  String get errUnauthorizedDomain =>
      'El dominio del enlace no está autorizado en Firebase Authentication.';

  @override
  String get errTimeout =>
      'No se recibió respuesta a tiempo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get fieldThisField => 'Este campo';

  @override
  String get fieldName => 'El nombre';

  @override
  String get utensilT0CostoNoRegistrado =>
      '0 = costo no registrado. Solo lo ve la administración.';

  @override
  String utensilDisponiblesEnUso(Object p1, Object p2) {
    return 'Disponibles: $p1 · En uso: $p2';
  }

  @override
  String utensilDisponiblesEnUsoTotal(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
  ) {
    return 'Disponibles $p1 · En uso $p2 · Total $p3 · mínimo $p4';
  }

  @override
  String get tableNoSePuedeDesactivar =>
      'No se puede desactivar mientras tenga un pedido activo.';

  @override
  String tableEligeDe2A(Object p1) {
    return 'Elige de 2 a $p1 mesas libres. Tendrán un solo pedido y una sola cuenta.';
  }

  @override
  String get tableVerdeLibreRojoOcupada =>
      'Verde: libre · rojo: ocupada · gris: inactiva · azul: unidas en grupo';

  @override
  String tableMesa(Object p1) {
    return 'Mesa $p1';
  }

  @override
  String get tableEsePedidoYaFue =>
      'Ese pedido ya fue registrado: no admite más productos.';

  @override
  String tableReservada(Object p1, Object p2) {
    return 'Reservada $p1 · $p2';
  }

  @override
  String get staffCorrigeElDocumentoSolo =>
      'Corrige el documento solo si estaba mal registrado. El trabajador conserva su historial.';

  @override
  String get staffLaConsultaAutomaticaNo =>
      'La consulta automática no está disponible. Completa los datos manualmente.';

  @override
  String get staffEstadoPendienteDeActivacion =>
      'Estado: Pendiente de activación. Se activará cuando defina su contraseña y verifique su correo.';

  @override
  String get staffAvisoEsteDocumentoTiene =>
      'Aviso: este documento tiene una restricción de recontratación vigente. Consulta al Superadmin.';

  @override
  String get roleConsultaDeLaMatriz =>
      'Consulta de la matriz vigente. Solo lectura: se define en el código y en las reglas de Firestore.';

  @override
  String get reservationFechaDeLaReservacion =>
      'Fecha de la reservación (Lima)';

  @override
  String get reservationHoraDeLaReservacion => 'Hora de la reservación (Lima)';

  @override
  String get reservationHoraDeLimaCada =>
      'Hora de Lima. Cada reservación ocupa la mesa 2 horas.';

  @override
  String reservationMesa2(Object p1, Object p2) {
    return 'Mesa $p1 · $p2';
  }

  @override
  String reservationRegistradaPor(Object p1) {
    return 'Registrada por $p1';
  }

  @override
  String reportLoMasVendidoCon(Object p1) {
    return 'Lo más vendido, con costo y margen estimados según las recetas. Lee los detalles de cada pedido (hasta $p1).';
  }

  @override
  String reportSoloSeAnalizaronLos(Object p1) {
    return 'Solo se analizaron los $p1 pedidos más recientes del periodo.';
  }

  @override
  String reportMinimo(Object p1, Object p2) {
    return 'Mínimo $p1 $p2';
  }

  @override
  String reportGeneradoHoraDeLima(Object p1) {
    return 'Generado $p1 (hora de Lima). El valor y el costo de mermas usan el costo vigente de cada insumo.';
  }

  @override
  String get orderEstePedidoYaFue =>
      'Este pedido ya fue entregado al cliente y no se cobró. Si lo cancelas, se perderá el registro de la venta y el stock que Cocina ya descontó NO se repondrá automáticamente (ajústalo con una merma). Quedará guardado quién lo canceló y el motivo.';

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
      'No hay platos disponibles en categorías activas.';

  @override
  String get menuLaFotoSeReduce =>
      'La foto se reduce automáticamente (máx. 100 KB). Si no hay foto se usa la URL, si la hay.';

  @override
  String get menuAlDesactivarLaCategoria =>
      'Al desactivar la categoría se ocultan todos sus platos de la carta pública. Los platos conservan su categoría y reaparecen al reactivarla.';

  @override
  String get menuProximamenteEncontrarasPlatosEn =>
      'Próximamente encontrarás platos en esta categoría.';

  @override
  String get menuNuestraCarta => 'Nuestra carta';

  @override
  String get menuDisfrutaElMejorSabor =>
      'Disfruta el mejor sabor en La Granja Azul';

  @override
  String get kitchenSiFuerzasElListo =>
      'Si fuerzas el «Listo» se descuenta solo lo disponible (el stock nunca queda negativo) y la excepción queda registrada con tu nombre, el motivo y los faltantes.';

  @override
  String kitchenNecesitaHayFaltan(
    Object p1,
    Object p2,
    Object p3,
    Object p4,
    Object p5,
  ) {
    return '• $p1: necesita $p2 $p3, hay $p4 (faltan $p5)';
  }

  @override
  String get kitchenListoEsperaAlMesero => 'Listo: espera al mesero.';

  @override
  String inventoryMarcaLosInsumosY(Object p1) {
    return 'Marca los insumos y confirma; aún no se agregan a $p1.';
  }

  @override
  String get inventoryNoHayInsumosQue => 'No hay insumos que coincidan.';

  @override
  String inventoryPaginaDeInsumos(Object p1, Object p2, int p3) {
    String _temp0 = intl.Intl.pluralLogic(
      p3,
      locale: localeName,
      other: '$p3 insumos',
      one: '1 insumo',
    );
    return 'Página $p1 de $p2 · $_temp0';
  }

  @override
  String inventoryLaRecetaAdmiteComo(Object p1) {
    return 'La receta admite como máximo $p1 insumos más.';
  }

  @override
  String get inventoryORegistraElInsumo =>
      'O registra el insumo manualmente con el formulario de abajo.';

  @override
  String inventoryEsteCodigoYaEsta(Object p1, Object p2) {
    return 'Este código ya está registrado: $p1 ($p2).';
  }

  @override
  String get inventoryNoSePudieronCargar =>
      'No se pudieron cargar los proveedores o los insumos. Cierra la ventana e inténtalo de nuevo.';

  @override
  String get inventoryNoHayProveedoresActivos =>
      'No hay proveedores activos. Regístralos primero en la pestaña Proveedores.';

  @override
  String get inventoryTotalDeLaCompra => 'Total de la compra';

  @override
  String inventoryMinimo(Object p1, Object p2, Object p3) {
    return '$p1 · mínimo $p2 $p3';
  }

  @override
  String inventoryNoSePudoUsar(Object p1) {
    return 'No se pudo usar la cámara ($p1). Escribe el código abajo.';
  }

  @override
  String get inventoryOEscribeElCodigo => 'O escribe el código';

  @override
  String get inventoryEan13Ean8OUpc => 'EAN-13, EAN-8 o UPC';

  @override
  String cashierOtrasVentasTarjetaYape(Object p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 ventas',
      one: '1 venta',
    );
    return 'Otras ventas (tarjeta, Yape, Plin): $p1 · $_temp0';
  }

  @override
  String get cashierLasUltimas60Cajas =>
      'Las últimas 60 cajas. Las cajas cerradas no se modifican.';

  @override
  String cashierAbiertaPor(Object p1, Object p2) {
    return 'Abierta $p1 por $p2';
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
      other: '$p6 ventas',
      one: '1 venta',
    );
    return 'Fondo $p1 · Efectivo $p2 · Otros $p3 · Ingresos $p4 · Egresos $p5 · $_temp0';
  }

  @override
  String cashierEsperadoContado(Object p1, Object p2) {
    return 'Esperado $p1 · Contado $p2';
  }

  @override
  String get cashierLaCajaEstaCerrada2 =>
      'La caja está cerrada: ábrela para cobrar.';

  @override
  String get cashierAunNoEntregados => 'Aún no entregados';

  @override
  String cashierPlatosAtendio(int p1, Object p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 platos',
      one: '1 plato',
    );
    return '$_temp0 · Atendió $p2';
  }

  @override
  String get cashierLaCajaEstaCerrada =>
      'La caja está cerrada. Ábrela con el efectivo del fondo inicial.';

  @override
  String get attendanceParaQuienNoTiene =>
      'Para quien no tiene celular: la realiza un responsable presente.';

  @override
  String get attendanceQrDeAsistencia => 'QR de asistencia';

  @override
  String get attendanceElPersonalLoEscanea =>
      'El personal lo escanea con su cámara. La app registra entrada o salida según su jornada. Se renueva solo.';

  @override
  String attendanceVenceEnS(Object p1) {
    return 'Vence en $p1 s';
  }

  @override
  String get attendanceEscaneaElQrDe =>
      'Escanea el QR de asistencia: la app registra tu entrada o tu salida automáticamente según tu jornada.';

  @override
  String get attendanceRegistraTuEntradaPara =>
      'Registra tu entrada para acceder a tus módulos de trabajo.';

  @override
  String get attendanceMiHistorial => 'Mi historial';

  @override
  String get attendanceMisSolicitudes => 'Mis solicitudes';

  @override
  String get attendanceUltimaUbicacionRegistradaNo =>
      'Última ubicación registrada, no es tiempo real';

  @override
  String get attendanceConfiguraLaUbicacionDel =>
      'Configura la ubicación del restaurante (pestaña «Ubicación») para validar la asistencia.';

  @override
  String attendanceM(Object p1, Object p2, Object p3) {
    return '$p1 · $p2 · $p3 m';
  }

  @override
  String attendanceSeBorraranLasCoordenadas(Object p1) {
    return 'Se borrarán las coordenadas de las marcaciones de hace más de $p1 días. Los registros de asistencia se conservan. No se puede deshacer.';
  }

  @override
  String get attendanceUbicacionOficialDelRestaurante =>
      'Ubicación oficial del restaurante';

  @override
  String get attendanceCopiaLasCoordenadasDesde =>
      'Copia las coordenadas desde un mapa (clic derecho en openstreetmap.org). Las marcaciones se comparan con este punto.';

  @override
  String attendanceLaUbicacionSeToma(Object p1) {
    return 'La ubicación se toma solo al registrar entrada o salida, nunca en segundo plano. Se conserva $p1 días.';
  }

  @override
  String attendanceEntrada2(Object p1) {
    return 'Entrada $p1';
  }

  @override
  String attendanceMinTardeTurno(Object p1, Object p2) {
    return '$p1 min tarde · turno $p2';
  }

  @override
  String attendanceTurno(Object p1, Object p2, Object p3) {
    return 'Turno $p1 $p2–$p3';
  }

  @override
  String get attendanceInformativoNoSeAplican =>
      'Informativo: no se aplican sanciones ni descuentos automáticos.';

  @override
  String get commonMesasPedidosCocinaCaja =>
      'Mesas, pedidos, cocina, caja e inventario con el equipo de La Granja Azul.';

  @override
  String get enumDayStatusPuntual => 'Puntual';

  @override
  String get enumDayStatusTardanza => 'Tardanza';

  @override
  String get enumDayStatusAusente => 'Ausente';

  @override
  String get enumDayStatusPendiente => 'Aún no inicia';

  @override
  String get enumPaymentMethodEfectivo => 'Efectivo';

  @override
  String get enumPaymentMethodTarjeta => 'Tarjeta';

  @override
  String get enumPaymentMethodYape => 'Yape';

  @override
  String get enumPaymentMethodPlin => 'Plin';

  @override
  String get enumMovementTypeIngreso => 'Ingreso';

  @override
  String get enumMovementTypeEgreso => 'Egreso';

  @override
  String get enumRangeToday => 'Hoy';

  @override
  String get enumRangeCurrent => 'Caja actual';

  @override
  String get enumRangeAll => 'Todas';

  @override
  String get enumSupplyUnitKg => 'kg';

  @override
  String get enumSupplyUnitG => 'g';

  @override
  String get enumSupplyUnitL => 'l';

  @override
  String get enumSupplyUnitMl => 'ml';

  @override
  String get enumSupplyUnitUnd => 'und';

  @override
  String get enumPurchaseStatusPendiente => 'Pendiente';

  @override
  String get enumPurchaseStatusRecibida => 'Recibida';

  @override
  String get enumPurchaseStatusCancelada => 'Cancelada';

  @override
  String get enumSupplyStockFilterAll => 'Todos';

  @override
  String get enumSupplyStockFilterInStock => 'Con stock';

  @override
  String get enumSupplyStockFilterLow => 'Stock bajo';

  @override
  String get enumSupplyStockFilterOut => 'Agotados';

  @override
  String get enumOrderStatusAbierto => 'Abierto';

  @override
  String get enumOrderStatusRegistrado => 'Registrado';

  @override
  String get enumOrderStatusPagado => 'Pagado';

  @override
  String get enumOrderStatusCancelado => 'Cancelado';

  @override
  String get enumKitchenStatusPendiente => 'Pendiente';

  @override
  String get enumKitchenStatusPreparando => 'En preparación';

  @override
  String get enumKitchenStatusListo => 'Listo';

  @override
  String get enumKitchenStatusEntregado => 'Entregado';

  @override
  String get enumOrderKindMesa => 'Mesa';

  @override
  String get enumOrderKindSinMesa => 'Pedido sin mesa';

  @override
  String get enumOrderKindParaLlevar => 'Para llevar';

  @override
  String get enumReportPeriodToday => 'Hoy';

  @override
  String get enumReportPeriodWeek => 'Últimos 7 días';

  @override
  String get enumReportPeriodMonth30 => 'Últimos 30 días';

  @override
  String get enumReportPeriodThisMonth => 'Este mes';

  @override
  String get enumReservationStatusPendiente => 'Pendiente';

  @override
  String get enumReservationStatusConfirmada => 'Confirmada';

  @override
  String get enumReservationStatusCumplida => 'Cumplida';

  @override
  String get enumReservationStatusCancelada => 'Cancelada';

  @override
  String get enumReservationStatusNoAsistio => 'No asistió';

  @override
  String get enumViewToday => 'Hoy';

  @override
  String get enumViewUpcoming => 'Próximas';

  @override
  String get enumViewHistory => 'Historial';

  @override
  String get enumPermissionActionRead => 'Ver';

  @override
  String get enumPermissionActionCreate => 'Crear';

  @override
  String get enumPermissionActionUpdate => 'Editar';

  @override
  String get enumPermissionActionDelete => 'Eliminar';

  @override
  String get enumPermissionActionSpecial => 'Especial';

  @override
  String get enumAppModuleDashboard => 'Dashboard';

  @override
  String get enumAppModuleStaff => 'Personal';

  @override
  String get enumAppModuleRoles => 'Roles y permisos';

  @override
  String get enumAppModuleMenu => 'Carta';

  @override
  String get enumAppModuleTables => 'Mesas';

  @override
  String get enumAppModuleOrders => 'Pedidos';

  @override
  String get enumAppModuleReservations => 'Reservaciones';

  @override
  String get enumAppModuleKitchen => 'Cocina';

  @override
  String get enumAppModuleCashier => 'Caja';

  @override
  String get enumAppModuleSupplies => 'Insumos';

  @override
  String get enumAppModulePurchasing => 'Compras';

  @override
  String get enumAppModuleUtensils => 'Utensilios';

  @override
  String get enumAppModuleReports => 'Reportes';

  @override
  String get enumAppModuleAttendance => 'Asistencia (administración)';

  @override
  String get enumAppModuleSelfAttendance => 'Mi asistencia';

  @override
  String get enumAppModuleQrGenerate => 'Generar QR de asistencia';

  @override
  String get enumAppModuleQrScan => 'Escanear QR de asistencia';

  @override
  String get enumAppModuleRestrictions => 'Restricciones';

  @override
  String get enumAppModuleAudit => 'Auditoría';

  @override
  String menuCacheStaleAt(String date) {
    return 'Carta guardada el $date: puede estar desactualizada. Se actualizará al recuperar la conexión.';
  }

  @override
  String get menuCacheStale =>
      'Carta guardada: puede estar desactualizada. Se actualizará al recuperar la conexión.';

  @override
  String menuCacheShowingAt(String date) {
    return 'Mostrando la carta guardada el $date. Se actualizará al recuperar la conexión.';
  }

  @override
  String get menuCacheShowing =>
      'Mostrando la carta guardada. Se actualizará al recuperar la conexión.';

  @override
  String get msgAttendanceEsteDispositivoNoPuede =>
      'Este dispositivo no puede obtener la ubicación.';

  @override
  String get msgAttendanceLaSesionSeCerro =>
      'La sesión se cerró. No se registró nada.';

  @override
  String get msgAttendanceLaUbicacionPareceSimulada =>
      'La ubicación parece simulada; no es confiable.';

  @override
  String get msgAttendanceSoloSeConcedioUbicacion =>
      'Solo se concedió ubicación aproximada. Activa la ubicación precisa e inténtalo de nuevo.';

  @override
  String msgAttendanceLaPrecisionDelGps(Object p1) {
    return 'La precisión del GPS es insuficiente (±$p1 m). Sal a un lugar abierto y reintenta.';
  }

  @override
  String get msgAttendanceQrNoValido => 'QR no válido.';

  @override
  String get msgAttendanceElServidorRechazoEl =>
      'El servidor rechazó el QR: venció (45 s), no corresponde a tu rol o tu cuenta no está activa.';

  @override
  String get utensilEditarUtensilio => 'Editar utensilio';

  @override
  String get utensilNoHayMeserosCon => 'No hay meseros con unidades en uso.';

  @override
  String get utensilMotivoOpcional => 'Motivo (opcional)';

  @override
  String tableEnCocina(Object p1) {
    return 'En cocina: $p1';
  }

  @override
  String get tableOcupada => 'Ocupada';

  @override
  String get tableLibre => 'Libre';

  @override
  String tableUnidaALaMesa(Object p1) {
    return 'Unida a la mesa $p1';
  }

  @override
  String get tableAbrirPedidoDelGrupo => 'Abrir pedido del grupo';

  @override
  String get tableAbrirPedido => 'Abrir pedido';

  @override
  String get staffRecuperaElAccesoA => 'Recupera el acceso a la aplicación.';

  @override
  String get staffBloqueaElAccesoA =>
      'Bloquea el acceso a la aplicación. La cuenta y el historial se conservan.';

  @override
  String get staffSeleccionaUnMotivo => 'Selecciona un motivo.';

  @override
  String get staffEditarTrabajador => 'Editar trabajador';

  @override
  String get staffActualizaLosDatosDel => 'Actualiza los datos del trabajador.';

  @override
  String get staffRegistraAUnaPersona =>
      'Registra a una persona del equipo y asígnale un rol.';

  @override
  String get staffConsultarYCompletarNombres => 'Consultar y completar nombres';

  @override
  String get staffSeleccionaUnRol => 'Selecciona un rol.';

  @override
  String get staffPendienteDeActivacion => 'Pendiente de activación';

  @override
  String get staffLevantada2 => 'Levantada';

  @override
  String staffActivaRevisarEl(Object p1) {
    return 'Activa. Revisar el $p1.';
  }

  @override
  String get staffLevantada => 'Levantada.';

  @override
  String get roleExento => 'Exento';

  @override
  String get roleRequiereEntrada => 'Requiere entrada';

  @override
  String get reservationEditarReservacion => 'Editar reservación';

  @override
  String get reservationEligeUnaMesa => 'Elige una mesa.';

  @override
  String get reservationElegirHora => 'Elegir hora';

  @override
  String reportIngresoSinReceta(Object p1) {
    return 'Ingreso $p1 · sin receta';
  }

  @override
  String reportIngresoCostoMargen(Object p1, Object p2, Object p3) {
    return 'Ingreso $p1 · costo $p2 · margen $p3';
  }

  @override
  String get orderPendienteDeConfirmar => 'Pendiente de confirmar';

  @override
  String get orderSeleccionaUnPlatoDisponible =>
      'Selecciona un plato disponible.';

  @override
  String get menuSeleccionaUnaCategoria => 'Selecciona una categoría.';

  @override
  String get menuProcesando => 'Procesando...';

  @override
  String get menuCambiarFoto => 'Cambiar foto';

  @override
  String get menuElegirFoto => 'Elegir foto';

  @override
  String get menuCategoriaActiva => 'Categoría activa';

  @override
  String get menuGuardando => 'Guardando...';

  @override
  String get menuActiva => 'Activa';

  @override
  String get menuInactiva => 'Inactiva';

  @override
  String get menuDisponible => 'Disponible';

  @override
  String get menuNoDisponible => 'No disponible';

  @override
  String get inventoryAgregarSeleccionados2 => 'Agregar seleccionados';

  @override
  String inventoryAgregarSeleccionados(Object p1) {
    return 'Agregar seleccionados ($p1)';
  }

  @override
  String get inventoryEditarInsumo => 'Editar insumo';

  @override
  String get inventoryEditarProveedor => 'Editar proveedor';

  @override
  String get inventoryEligeUnProveedor => 'Elige un proveedor.';

  @override
  String get inventoryCostoNoRegistrado => 'Costo no registrado';

  @override
  String get inventorySinReceta => 'Sin receta';

  @override
  String inventorySinRecetaPrecio(Object p1) {
    return 'Sin receta · precio $p1';
  }

  @override
  String get cashierTotal => 'Total';

  @override
  String cashierVuelto2(Object p1) {
    return 'Vuelto: $p1';
  }

  @override
  String cashierFalta(Object p1) {
    return 'Falta $p1';
  }

  @override
  String get cashierConfirmarCobro => 'Confirmar cobro';

  @override
  String get cashierCuadraExactamente => 'Cuadra exactamente.';

  @override
  String get cashierMotivoDeLaDiferencia =>
      'Motivo de la diferencia (obligatorio)';

  @override
  String get cashierCuadra => 'Cuadra';

  @override
  String cashierSobran(Object p1) {
    return 'Sobran $p1';
  }

  @override
  String cashierFaltan(Object p1) {
    return 'Faltan $p1';
  }

  @override
  String get cashierCajaCerrada => 'Caja cerrada';

  @override
  String get attendanceLaToleranciaDebeSer =>
      'La tolerancia debe ser un número.';

  @override
  String get attendanceEditarHorario => 'Editar horario';

  @override
  String get attendanceRegularizarMarcacion => 'Regularizar marcación';

  @override
  String get attendanceSinDefinir => 'Sin definir';

  @override
  String get attendanceSinSalidaJornadaAbierta =>
      'Sin salida (jornada abierta)';

  @override
  String get attendanceNoSePudoRegistrar => 'No se pudo registrar';

  @override
  String get attendanceJornadaEnCurso => 'Jornada en curso';

  @override
  String get attendanceSinJornadaAbierta => 'Sin jornada abierta';

  @override
  String get attendanceAprobarSolicitud => 'Aprobar solicitud';

  @override
  String get attendanceRechazarSolicitud => 'Rechazar solicitud';

  @override
  String get tableOrderOtherWaiter => 'Pedido de otro mesero';

  @override
  String tableOrderSummary(String waiter, String state) {
    return 'Mesero: $waiter\nPedido: $state';
  }

  @override
  String get reportTotalSold => 'Total vendido';

  @override
  String get reportAverageTicket => 'Ticket promedio';

  @override
  String get reportPeakHour => 'Hora pico';

  @override
  String get reportDishesSold => 'Platos vendidos';

  @override
  String get reportRevenue => 'Ingreso';

  @override
  String get reportOrders => 'Pedidos';

  @override
  String get reportEstimatedMargin => 'Margen estimado';

  @override
  String reportDishesWithoutRecipe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count platos sin receta: no entran al margen.',
      one: '1 plato sin receta: no entra al margen.',
    );
    return '$_temp0';
  }

  @override
  String get reportPeople => 'Personas';

  @override
  String get reportShifts => 'Jornadas';

  @override
  String get reportHours => 'Horas';

  @override
  String reportHoursValue(String p1) {
    return '$p1 h';
  }

  @override
  String get reportStockValue => 'Valor del stock';

  @override
  String get reportPurchasesReceived => 'Compras recibidas';

  @override
  String get reportPurchaseCount => 'N.º de compras';

  @override
  String get reportWasteCost => 'Mermas (costo)';

  @override
  String get reportLowStock => 'Stock bajo';

  @override
  String get reportOutOfStock => 'Agotados';

  @override
  String get reportTabDishes => 'Platos';

  @override
  String get reportTabAttendance => 'Asistencia';

  @override
  String get reportTabInventory => 'Inventario';

  @override
  String reportWorkerSummary(int shifts, int open, int regularized) {
    String _temp0 = intl.Intl.pluralLogic(
      shifts,
      locale: localeName,
      other: '$shifts jornadas',
      one: '1 jornada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: ' · $open abiertas',
      one: ' · 1 abierta',
      zero: '',
    );
    String _temp2 = intl.Intl.pluralLogic(
      regularized,
      locale: localeName,
      other: ' · $regularized regularizadas',
      one: ' · 1 regularizada',
      zero: '',
    );
    return '$_temp0$_temp1$_temp2';
  }

  @override
  String get reportTabSales => 'Ventas';

  @override
  String inventoryPrecioDeVenta(Object p1) {
    return 'Precio de venta: $p1';
  }

  @override
  String inventoryMargen(Object p1) {
    return 'Margen: $p1';
  }

  @override
  String get msgInventoryCantidadValidaPEj => 'Cantidad válida, p. ej. 1.5.';

  @override
  String get msgCashierMontoValidoPEj => 'Monto válido, p. ej. 12.50.';

  @override
  String get msgCashierDebeSerMayorQue => 'Debe ser mayor que cero.';

  @override
  String get msgAuthFirebaseAceptoLaSolicitud =>
      'Firebase aceptó la solicitud. Si el correo está registrado, el enlace llegará en unos minutos (revisa también spam).';

  @override
  String get msgAuthFirebaseAceptoElEnvio =>
      'Firebase aceptó el envío de la verificación. Revisa tu correo (y spam) en unos minutos.';

  @override
  String get msgAttendanceElNombreDebeTener =>
      'El nombre debe tener entre 2 y 40 caracteres.';

  @override
  String get msgAttendanceLasHorasDebenTener =>
      'Las horas deben tener formato HH:mm.';

  @override
  String get msgAttendanceLaHoraDeInicio =>
      'La hora de inicio y fin no pueden ser iguales.';

  @override
  String get msgAttendanceLaToleranciaDebeEstar =>
      'La tolerancia debe estar entre 0 y 120 minutos.';

  @override
  String get msgAttendanceSeleccionaAlMenosUn => 'Selecciona al menos un día.';

  @override
  String get msgAttendanceLaLatitudDebeEstar =>
      'La latitud debe estar entre -80 y 80.';

  @override
  String get msgAttendanceLaLongitudDebeEstar =>
      'La longitud debe estar entre -180 y 180.';

  @override
  String msgAttendanceElRadioDebeEstar(Object p1, Object p2) {
    return 'El radio debe estar entre $p1 y $p2 metros.';
  }

  @override
  String get enumPunchTypeEntrada => 'Entrada';

  @override
  String get enumPunchTypeSalida => 'Salida';

  @override
  String get enumAttendanceOriginQr => 'QR';

  @override
  String get enumAttendanceOriginRegularizada => 'Regularizada';

  @override
  String get enumAttendanceOriginSupervisada => 'Supervisada';

  @override
  String get enumCorrectionStatusPendiente => 'Pendiente';

  @override
  String get enumCorrectionStatusAprobada => 'Aprobada';

  @override
  String get enumCorrectionStatusRechazada => 'Rechazada';

  @override
  String get enumLocationStatusDentro => 'Dentro del radio';

  @override
  String get enumLocationStatusFuera => 'Fuera del radio';

  @override
  String get enumLocationStatusPrecision => 'Precisión insuficiente';

  @override
  String get enumCashSectionCharge => 'Cobrar';

  @override
  String get enumCashSectionBox => 'Caja';

  @override
  String get enumCashSectionSales => 'Ventas';

  @override
  String get enumCashSectionHistory => 'Historial';

  @override
  String get enumProductSourceOpenFoodFacts => 'Open Food Facts';

  @override
  String get enumProductSourceUpcItemDb => 'UPCitemdb';

  @override
  String get enumMovementKindEntrada => 'Entrada';

  @override
  String get enumMovementKindSalida => 'Salida';

  @override
  String get enumMovementKindMerma => 'Merma';

  @override
  String get enumMovementKindAjuste => 'Ajuste';

  @override
  String get enumMovementKindCompra => 'Compra';

  @override
  String get enumMovementKindConsumo => 'Consumo';

  @override
  String get enumDocumentTypeDni => 'DNI';

  @override
  String get enumDocumentTypeCe => 'Carné de extranjería';

  @override
  String get enumStaffStatusActivo => 'Activo';

  @override
  String get enumStaffStatusSuspendido => 'Suspendido';

  @override
  String get enumStaffStatusBaja => 'De baja';

  @override
  String get enumLeaveReasonRenuncia => 'Renuncia';

  @override
  String get enumLeaveReasonDespido => 'Despido';

  @override
  String get enumLeaveReasonSuspension => 'Suspensión';

  @override
  String get enumLeaveReasonOtro => 'Otro';

  @override
  String get msgUtensilEntre2Y60 => 'Entre 2 y 60 caracteres.';

  @override
  String msgUtensilNumeroEnteroEntre1(Object p1) {
    return 'Número entero entre 1 y $p1.';
  }

  @override
  String get msgTableNumeroEntre1Y =>
      'Número entre 1 y 9999, sin ceros iniciales.';

  @override
  String get msgTableCapacidadEntre1Y => 'Capacidad entre 1 y 50.';

  @override
  String get msgStaffIngresaUnDni8 =>
      'Ingresa un DNI (8 dígitos) o un carné de extranjería válido.';

  @override
  String get msgReservationNombreDe2A => 'Nombre de 2 a 80 caracteres.';

  @override
  String get msgReservationTelefonoDe7A =>
      'Teléfono de 7 a 20 dígitos (puede llevar + y espacios).';

  @override
  String get msgReservationEntre1Y50 => 'Entre 1 y 50 personas.';

  @override
  String get msgReservationMaximo300Caracteres => 'Máximo 300 caracteres.';

  @override
  String get msgOrderCantidadEntre1Y => 'Cantidad entre 1 y 99.';

  @override
  String get msgOrderMaximo500Caracteres => 'Máximo 500 caracteres.';

  @override
  String get msgOrderIndicaElMotivo3 =>
      'Indica el motivo (3 a 200 caracteres).';

  @override
  String get msgMenuEsteCampoEsObligatorio => 'Este campo es obligatorio.';

  @override
  String msgMenuMaximoCaracteres(Object p1) {
    return 'Máximo $p1 caracteres.';
  }

  @override
  String get msgMenuIngresaUnPrecioMayor =>
      'Ingresa un precio mayor que cero y hasta S/ 1000000.';

  @override
  String get msgMenuIngresaUnaUrlHttps =>
      'Ingresa una URL HTTPS de imagen (máximo 2048 caracteres).';

  @override
  String msgInventoryEntreYCaracteres(Object p1, Object p2) {
    return 'Entre $p1 y $p2 caracteres.';
  }

  @override
  String get msgInventoryElRucTiene11 =>
      'El RUC tiene 11 dígitos (o déjalo vacío).';

  @override
  String get msgInventoryMotivoDe3A => 'Motivo de 3 a 120 caracteres.';

  @override
  String get msgInventoryIngresaElCodigoDe => 'Ingresa el código de barras.';

  @override
  String get msgInventoryCodigoNoValidoUsa =>
      'Código no válido: usa un EAN-13, EAN-8 o UPC correcto.';

  @override
  String get msgIdentityElServicioDeConsulta2 =>
      'El servicio de consulta tardó demasiado.';

  @override
  String get msgIdentityNoSePudoConectar =>
      'No se pudo conectar con el servicio de consulta.';

  @override
  String get msgIdentityElServicioDeConsulta =>
      'El servicio de consulta no está disponible.';

  @override
  String get msgCashierConceptoDe3A => 'Concepto de 3 a 120 caracteres.';

  @override
  String get msgCashierMaximo200Caracteres => 'Máximo 200 caracteres.';

  @override
  String get msgAttendanceElQrVencioPide =>
      'El QR venció. Pide que se muestre uno nuevo.';

  @override
  String get msgAttendanceNoPuedesEscanearTu =>
      'No puedes escanear tu propio QR.';

  @override
  String get msgAttendanceConTuRolSolo =>
      'Con tu rol solo puedes registrarte con un QR de Administración.';

  @override
  String get msgAttendanceYaUsasteEsteQr =>
      'Ya usaste este QR. Espera a que se muestre uno nuevo.';

  @override
  String get msgAttendanceLaJornadaAbiertaNo =>
      'La jornada abierta no tiene registro.';

  @override
  String get msgAttendanceElGpsEstaDesactivado =>
      'El GPS está desactivado. Actívalo e inténtalo de nuevo.';

  @override
  String get msgAttendanceNecesitamosElPermisoDe =>
      'Necesitamos el permiso de ubicación para registrar tu asistencia.';

  @override
  String get msgAttendanceElPermisoDeUbicacion =>
      'El permiso de ubicación está bloqueado. Habilítalo en los ajustes del dispositivo.';

  @override
  String get msgAttendanceNoSePudoObtener =>
      'No se pudo obtener tu ubicación a tiempo. Inténtalo de nuevo.';

  @override
  String get msgAttendanceUbicacionNoDisponibleEn =>
      'Ubicación no disponible en este dispositivo ahora mismo.';

  @override
  String get msgAuthTuCuentaNoTiene =>
      'Tu cuenta no tiene un perfil asignado. Contacta al administrador.';

  @override
  String get msgAuthTuCuentaEstaDesactivada =>
      'Tu cuenta está desactivada. Contacta al administrador.';

  @override
  String get orderConfirmPlaceOrder =>
      '¿Registrar el pedido? Ya no podrás editarlo.';

  @override
  String orderRemoveItemQ(String name) {
    return '¿Retirar $name?';
  }

  @override
  String orderAddedBy(String name) {
    return 'Agregado por $name';
  }

  @override
  String orderCancelReasonLine(String reason) {
    return 'Motivo de cancelación: $reason';
  }

  @override
  String orderKitchenLine(String status) {
    return 'Cocina: $status';
  }

  @override
  String orderSinceTime(String time) {
    return '(desde las $time)';
  }

  @override
  String orderCollaborators(String names) {
    return 'Colaboran: $names';
  }

  @override
  String orderCreatedLima(String date) {
    return 'Creado (Lima): $date';
  }

  @override
  String orderUpdatedLima(String date) {
    return 'Actualizado (Lima): $date';
  }

  @override
  String orderJoinedTables(String tables) {
    return 'Mesas unidas: $tables (una sola cuenta)';
  }

  @override
  String scanRecorded(String type) {
    return '$type registrada';
  }

  @override
  String scanHint(String next) {
    return 'Escanea el QR de asistencia. Se registrará tu $next automáticamente. Tu ubicación se toma solo en este momento, para comprobar que estás en el restaurante.';
  }

  @override
  String get scanNextOut => 'salida';

  @override
  String get scanNextIn => 'entrada';

  @override
  String get attendanceInProgress => 'en curso';

  @override
  String attendanceWithReply(String reason, String reply) {
    return '$reason\nRespuesta: $reply';
  }

  @override
  String attendanceShiftLine(String shift, String night) {
    return 'Turno: $shift$night';
  }

  @override
  String get attendanceNightSuffix => ' (nocturno)';

  @override
  String roleExemptInfo(String role) {
    return '$role no necesita registrar entrada: accede a sus módulos en cualquier momento.';
  }

  @override
  String roleRequiresInfo(String role) {
    return '$role accede a sus módulos operativos (mesas, pedidos, cocina, caja, inventario) solo con la entrada registrada; al registrar la salida pierde ese acceso. «Mi asistencia» siempre está disponible.';
  }

  @override
  String userIncompleteRecord(String role) {
    return '$role · Ficha incompleta';
  }

  @override
  String get kitchenStartPreparing => 'Empezar a preparar';

  @override
  String get kitchenMarkReady => 'Marcar listo';

  @override
  String get kitchenMarkDelivered => 'Marcar entregado';

  @override
  String kitchenRegisteredAt(String waiter, String time) {
    return '$waiter · registrado $time';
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
      other: '$count insumos',
      one: '1 insumo',
    );
    return '$_temp0 · costo $cost · precio $price · margen $margin';
  }

  @override
  String get inventoryMissingSupply => 'falta un insumo';

  @override
  String inventoryOrderRef(String id) {
    return 'Pedido $id';
  }

  @override
  String inventoryCostPerUnit(String cost, String unit) {
    return '$cost por $unit';
  }

  @override
  String get inventoryTabSupplies => 'Insumos';

  @override
  String get inventoryTabMovements => 'Movimientos';

  @override
  String get inventoryTabRecipes => 'Recetas';

  @override
  String get purchasingTabPurchases => 'Compras';

  @override
  String get purchasingTabSuppliers => 'Proveedores';

  @override
  String get cashierExpectedCash => 'Efectivo esperado';

  @override
  String get cashierOpeningFloat => 'Fondo inicial';

  @override
  String get cashierCashSales => 'Ventas en efectivo';

  @override
  String get cashierOtherSalesLabel => 'Tarjeta / Yape / Plin';

  @override
  String get cashierIncome => 'Ingresos';

  @override
  String get cashierExpenses => 'Egresos';

  @override
  String cashierSince(String date) {
    return 'desde $date';
  }

  @override
  String get cashierEnterOpeningFloat =>
      'Indica el fondo inicial, p. ej. 100.00.';

  @override
  String get msgIdentitySessionNotAllowed =>
      'Tu sesión no permite consultar. Vuelve a iniciar sesión.';

  @override
  String get msgIdentitySessionInvalid =>
      'Tu sesión no es válida. Vuelve a iniciar sesión.';

  @override
  String get msgIdentityNoPermission =>
      'No tienes permiso para consultar documentos (solo Admin y Superadmin).';

  @override
  String get msgIdentityQuota =>
      'Se alcanzó el límite de consultas del servicio.';

  @override
  String msgIdentityNotFound(String kind) {
    return 'No se encontró un $kind con ese número.';
  }

  @override
  String get msgIdentityNotConfigured =>
      'La consulta automática no está configurada.';

  @override
  String get cashierDifferenceNone => 'Diferencia: —';

  @override
  String get cashierEnterCountedCash =>
      'Indica el efectivo contado, p. ej. 350.00.';

  @override
  String get cashierChangeNone => 'Vuelto: —';

  @override
  String get cashierEnterReceivedCash =>
      'Indica el efectivo recibido, p. ej. 50.00.';

  @override
  String get barcodeInvalidRetry => 'Código no válido, intenta de nuevo.';

  @override
  String get barcodeUse => 'Usar';

  @override
  String get staffEsteDocumentoYaSe =>
      'Este documento ya se consultó. Los datos siguen en el formulario.';

  @override
  String get staffDatosCompletadosRevisalosY =>
      'Datos completados. Revísalos y corrígelos si hace falta.';

  @override
  String get staffNoSePudoConsultar =>
      'No se pudo consultar. Puedes completar los datos manualmente.';

  @override
  String get staffEstadoActualizado => 'Estado actualizado.';

  @override
  String get staffDatosGuardados => 'Datos guardados.';

  @override
  String get staffPermisoActualizado => 'Permiso actualizado.';

  @override
  String get staffSeAbrioWhatsappEnvia =>
      'Se abrió WhatsApp: envía el mensaje manualmente.';

  @override
  String get staffCorreoParaCrearContrasena =>
      'Correo para crear contraseña: Firebase aceptó el envío.';

  @override
  String get staffNoSeConfirmoEl =>
      'No se confirmó el envío del correo para crear contraseña.';

  @override
  String get staffCorreoDeVerificacionFirebase =>
      'Correo de verificación: Firebase aceptó el envío.';

  @override
  String get staffNoSeConfirmoLa =>
      'No se confirmó la verificación: el trabajador podrá reenviarla al iniciar sesión.';

  @override
  String get reservationEligeLaMesaY => 'Elige la mesa y la hora.';

  @override
  String get inventoryElProductoNoTiene =>
      'El producto no tiene imagen. Puedes tomar una foto o guardarlo sin ella.';

  @override
  String get inventoryLaImagenEncontradaNo =>
      'La imagen encontrada no está disponible. Puedes tomar una foto o guardarlo sin ella.';

  @override
  String get inventoryNoSePudoObtener =>
      'No se pudo obtener la foto. Inténtalo de nuevo.';

  @override
  String get inventoryAunNoHayInsumos =>
      'Aún no hay insumos activos. Créalos primero en Insumos.';

  @override
  String get inventoryAgregaAlMenosUn =>
      'Agrega al menos un insumo a la compra.';

  @override
  String get attendanceSeleccionaElTrabajadorY =>
      'Selecciona el trabajador y la hora de entrada.';

  @override
  String get commonModuloEnPreparacion => 'Módulo en preparación.';

  @override
  String get commonTodosLosCamposSon =>
      'Todos los campos son obligatorios, salvo los marcados como opcionales.';

  @override
  String get msgReportPersonalRetirado => 'Personal retirado';

  @override
  String get msgInventorySinConexionNoSe =>
      'Sin conexión: no se pudo consultar el producto. Puedes continuar manualmente.';

  @override
  String get msgCashierSinMesa => 'Sin mesa';

  @override
  String get lookupIssueNotFound => 'no tiene este producto';

  @override
  String get lookupIssueOffline => 'sin conexión';

  @override
  String get lookupIssueRateLimited => 'límite de consultas alcanzado';

  @override
  String get lookupIssueUnavailable => 'no está disponible ahora';

  @override
  String get lookupNoProduct =>
      'No se encontró el producto. Continúa con el formulario manual.';

  @override
  String lookupNoProductDetail(String detail) {
    return 'No se encontró el producto ($detail). Continúa con el formulario manual.';
  }

  @override
  String stockInsufficient(String detail) {
    return 'No hay stock suficiente: $detail.';
  }

  @override
  String stockShortageLine(
    String name,
    String needed,
    String unit,
    String stock,
  ) {
    return '«$name» necesita $needed $unit y hay $stock';
  }

  @override
  String get emailRequestBusy =>
      'Ya hay una solicitud en curso. Espera su resultado.';

  @override
  String emailRequestCooldown(int seconds) {
    return 'Ya se solicitó hace poco. Podrás reintentar en $seconds s.';
  }

  @override
  String whatsappWelcome(String name) {
    return 'Hola $name, te damos la bienvenida a La Granja Azul. Te enviamos dos correos a tu dirección registrada: uno para crear tu contraseña y otro para verificar tu correo. Complétalos (revisa también spam) y luego inicia sesión en la app con tu correo y tu nueva contraseña.';
  }

  @override
  String get staffAltPhoneDifferent =>
      'El celular alternativo debe ser distinto al principal.';

  @override
  String ratesOffline(String error) {
    return 'Sin conexión con el servicio ($error)';
  }

  @override
  String ratesHttpStatus(int code) {
    return 'El servicio respondió $code';
  }

  @override
  String get ratesInvalidResponse => 'Respuesta no válida del servicio';

  @override
  String get ratesNoPenRates => 'El servicio no devolvió tasas para PEN';

  @override
  String get a11yLoading => 'Cargando';

  @override
  String get cashierMixto => 'Mixto';

  @override
  String cashierMixtoDetalle(Object p1) {
    return 'Mixto ($p1)';
  }

  @override
  String get cashierMetodoDePago => 'Método de pago';

  @override
  String get cashierEligeUnMetodo => 'Elige al menos un método de pago.';

  @override
  String get cashierImporteCero =>
      'Cada método debe tener un importe mayor que cero.';

  @override
  String cashierPagoIncompleto(Object p1) {
    return 'Pago incompleto: faltan $p1.';
  }

  @override
  String cashierPagoExcede(Object p1) {
    return 'El pago excede el total por $p1.';
  }

  @override
  String get cashierCobroEnCurso =>
      'Este pedido ya se está cobrando. Espera a que termine.';

  @override
  String get cashierElTotalCambio =>
      'El total del pedido cambió. Vuelve a abrir el cobro.';

  @override
  String get cashierMixtoMinimoDos =>
      'Un pago mixto necesita al menos dos métodos.';

  @override
  String get cashierImporteInvalido =>
      'Ingresa un importe válido (sin negativos ni vacíos) en cada método.';

  @override
  String get cashierPagoCompleto => 'Pago completo';

  @override
  String cashierExcede(Object p1) {
    return 'Excede $p1';
  }

  @override
  String get cashierImporteS => 'Importe (S/)';

  @override
  String get cashierCompletarImporte => 'Completar con lo que falta';

  @override
  String get cashierQuitarMetodo => 'Quitar método';

  @override
  String get cashierAgregarMetodo => 'Agregar método';

  @override
  String cashierAsignado(Object p1) {
    return 'Asignado: $p1';
  }

  @override
  String get cashierEfectivoRecibidoOpcional =>
      'Efectivo recibido (S/, opcional)';

  @override
  String get cashierEfectivoRecibidoAyuda =>
      'Si el cliente entrega más efectivo, se calcula el vuelto. Vacío = justo.';

  @override
  String cashierOperaciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count operaciones',
      one: '1 operación',
    );
    return '$_temp0';
  }

  @override
  String get cashierOperacionesMixtas => 'operaciones mixtas';

  @override
  String get receiptBoleta => 'Boleta';

  @override
  String get receiptFactura => 'Factura';

  @override
  String get receiptPendienteEmision => 'Pendiente de emisión';

  @override
  String get receiptSinNombre => 'Sin nombre';

  @override
  String get receiptComprobante => 'Comprobante';

  @override
  String get receiptSinComprobante => 'Sin comprobante';

  @override
  String get receiptDniOpcional => 'DNI del cliente (opcional)';

  @override
  String get receiptNombreOpcional => 'Nombre del cliente (opcional)';

  @override
  String get receiptRuc => 'RUC';

  @override
  String get receiptRazonSocial => 'Razón social';

  @override
  String get receiptDireccionFiscal => 'Dirección fiscal';

  @override
  String get receiptDniInvalido => 'El DNI debe tener 8 dígitos.';

  @override
  String get receiptRucObligatorio => 'Ingresa el RUC.';

  @override
  String get receiptRucInvalido =>
      'RUC no válido: 11 dígitos, prefijo 10, 15, 16, 17 o 20 y dígito verificador correcto.';

  @override
  String get receiptRazonObligatoria =>
      'Ingresa la razón social (mínimo 3 caracteres).';

  @override
  String get receiptDireccionObligatoria =>
      'Ingresa la dirección fiscal (mínimo 5 caracteres).';

  @override
  String receiptTextoLargo(int max) {
    return 'Máximo $max caracteres.';
  }

  @override
  String get receiptAvisoPendiente =>
      'Solo se registra la solicitud. Este sistema aún no emite comprobantes electrónicos: queda pendiente de emisión.';

  @override
  String receiptSolicitudRegistrada(Object p1) {
    return '$p1 solicitada (pendiente de emisión).';
  }

  @override
  String get receiptPendientesDeEmision => 'Comprobantes pendientes';

  @override
  String get receiptNoEmitidosAun => 'Aún no se emiten electrónicamente';

  @override
  String reportOperacionesMixtas(int count, Object total) {
    return 'Operaciones mixtas: $count · $total (ya repartidas por método)';
  }

  @override
  String get reportMixtasYaRepartidas =>
      'Los pagos mixtos no suman un ingreso adicional: cada importe está en su método.';

  @override
  String get reportDesglosePagosMixtos => 'Desglose de pagos mixtos';

  @override
  String get reportComprobantesSolicitados => 'Comprobantes solicitados';

  @override
  String get reportSinComprobantes =>
      'Ningún cliente solicitó comprobante en este periodo.';

  @override
  String reportComprobantesResumen(int boletas, int facturas) {
    return 'Boletas: $boletas · Facturas: $facturas (todas pendientes de emisión)';
  }

  @override
  String get utensilCodigoDuplicado =>
      'Ese código de barras ya pertenece a otro utensilio.';

  @override
  String get utensilCodigoBarras => 'Código de barras (opcional)';

  @override
  String get utensilEscanearCodigo => 'Escanear código';

  @override
  String get utensilBuscarHint => 'Buscar por nombre o código de barras';

  @override
  String utensilCodigoNoEncontrado(Object p1) {
    return 'Ningún utensilio tiene el código $p1.';
  }

  @override
  String utensilCodigoEtiqueta(Object p1) {
    return 'Código: $p1';
  }

  @override
  String get utensilCodigoAyuda =>
      'GTIN-13, EAN-8 o UPC. Escanéalo con la cámara o escríbelo.';

  @override
  String get businessTitulo => 'Información comercial de La Granja Azul';

  @override
  String get businessSubtitulo =>
      'Se muestra automáticamente en la web pública (pie de página y «Quiénes somos»). Los campos vacíos no se muestran. El nombre y la identidad visual son fijos.';

  @override
  String get businessSoloDueno =>
      'Solo el Superadministrador puede editar la información comercial.';

  @override
  String get businessTelefonoInvalido =>
      'Teléfono no válido: usa de 6 a 15 dígitos (puede llevar +, espacios, guiones o paréntesis).';

  @override
  String get businessWhatsappInvalido =>
      'WhatsApp no válido: un celular peruano de 9 dígitos (9xx xxx xxx) o un número internacional con +.';

  @override
  String businessEnlaceInvalido(Object p1) {
    return 'El enlace de $p1 no es válido: debe ser https:// y del sitio de esa red.';
  }

  @override
  String get businessLogo => 'Logotipo';

  @override
  String get businessLogoAyuda =>
      'PNG o JPG. Se reduce a un JPEG de hasta 100 KB y se guarda en Firestore (no usa Firebase Storage).';

  @override
  String get businessCambiarLogo => 'Elegir logotipo';

  @override
  String get businessQuitarLogo => 'Quitar logotipo';

  @override
  String get businessDatosLegales => 'Datos legales y descripción';

  @override
  String get businessDescripcion => 'Descripción del restaurante';

  @override
  String get businessContacto => 'Contacto y horarios';

  @override
  String get businessDireccion => 'Dirección del establecimiento';

  @override
  String get businessTelefono => 'Teléfono de contacto';

  @override
  String get businessWhatsapp => 'WhatsApp';

  @override
  String get businessWhatsappAyuda => 'Ej.: 987 654 321 o +51 987 654 321';

  @override
  String get businessCorreo => 'Correo electrónico';

  @override
  String get businessHorarios => 'Horarios de atención';

  @override
  String get businessHorariosAyuda =>
      'Texto libre, p. ej. una línea por día o rango.';

  @override
  String get businessRedes => 'Redes sociales';

  @override
  String get businessRedesAyuda =>
      'Enlaces completos (https://…). Déjalos vacíos si no existen.';

  @override
  String get businessQuienesSomos => 'Página «Quiénes somos»';

  @override
  String get businessQuienesSomosAyuda =>
      'Opcional. Si lo dejas vacío, la página solo muestra la información disponible: no se inventa nada.';

  @override
  String get businessGuardar => 'Guardar información comercial';

  @override
  String get businessGuardando => 'Guardando…';

  @override
  String get businessGuardado =>
      'Información comercial guardada. La web pública se actualiza sola.';

  @override
  String get publicHistoria => 'Nuestra historia';

  @override
  String get publicMision => 'Misión';

  @override
  String get publicVision => 'Visión';

  @override
  String get publicQuienesSomos => 'Quiénes somos';

  @override
  String get publicCartaDigital => 'Carta digital';

  @override
  String get publicContacto => 'Contacto';

  @override
  String get publicHorarios => 'Horarios de atención';

  @override
  String get publicSiguenos => 'Síguenos';

  @override
  String get publicExplora => 'Explora';

  @override
  String get publicSobreNosotros => 'Sobre nosotros';

  @override
  String get publicEscribenosWhatsapp => 'Escríbenos por WhatsApp';

  @override
  String publicRucLinea(Object p1) {
    return 'RUC $p1';
  }

  @override
  String get publicSinInformacion =>
      'La información de La Granja Azul aún no está disponible.';

  @override
  String get dashRefrescar => 'Actualizar datos';

  @override
  String get dashVentasHoy => 'Ventas de hoy';

  @override
  String dashVsAyer(Object p1) {
    return '$p1 vs ayer';
  }

  @override
  String get dashVentas7Dias => 'Ventas de los últimos 7 días';

  @override
  String get dashPedidosPorHora => 'Pedidos por hora (hoy)';

  @override
  String get dashPedidosPorEstado => 'Pedidos por estado (7 días)';

  @override
  String get dashTopProductos => 'Productos más vendidos de la semana';

  @override
  String get dashSinVentasSemana => 'Aún no hay ventas registradas esta semana';

  @override
  String get dashSinPedidosHoy => 'Aún no hay pedidos hoy';

  @override
  String get dashSinPedidosSemana => 'Aún no hay pedidos en los últimos 7 días';

  @override
  String get dashSinProductos => 'Aún no hay productos vendidos esta semana';

  @override
  String dashUnidades(Object p1) {
    return '$p1 uds.';
  }

  @override
  String dashPedidosN(Object p1) {
    return '$p1 pedidos';
  }

  @override
  String get dashErrorCarga =>
      'No se pudieron cargar los datos. Pulsa «Actualizar datos» para reintentar.';

  @override
  String dashTruncado(Object p1) {
    return 'Según los $p1 pedidos cobrados más recientes.';
  }

  @override
  String dashTotalSemana(Object p1) {
    return 'Total de la semana: $p1';
  }

  @override
  String get dashTotalPedidos => 'pedidos';

  @override
  String pagingMostrando(Object p1, Object p2, Object p3) {
    return 'Mostrando $p1-$p2 de $p3';
  }

  @override
  String get pagingAnterior => 'Página anterior';

  @override
  String get pagingSiguiente => 'Página siguiente';

  @override
  String pagingPagina(Object p1) {
    return 'Página $p1';
  }

  @override
  String get pagingLimpiarBusqueda => 'Borrar búsqueda';

  @override
  String get dishSearchHint => 'Buscar platos por nombre';

  @override
  String dishSearchNoResults(Object p1) {
    return 'No se encontraron platos para \'$p1\'';
  }

  @override
  String get menuFiltroCategoria => 'Categoría';

  @override
  String get menuTodasLasCategorias => 'Todas las categorías';

  @override
  String get menuSinPlatosEnCategoria => 'Esta categoría aún no tiene platos.';

  @override
  String get recipesFilterAll => 'Todas';

  @override
  String get recipesFilterWith => 'Con receta';

  @override
  String get recipesFilterWithout => 'Sin receta';

  @override
  String get recipesNingunPlato => 'Ningún plato coincide con el filtro.';

  @override
  String get removalEliminar => 'Eliminar';

  @override
  String get removalSoloAdmin =>
      'Solo el Administrador o el Superadministrador pueden eliminar registros.';

  @override
  String removalConfirmTitulo(Object p1) {
    return '¿Eliminar «$p1»?';
  }

  @override
  String get removalConfirmMensaje =>
      'Si el registro no tiene historial se borra definitivamente. Si lo tiene (pedidos, movimientos o compras), se oculta de las listas pero su historial se conserva. Quedará registrado en la auditoría.';

  @override
  String removalEliminado(Object p1) {
    return '«$p1» eliminado.';
  }

  @override
  String removalEliminadoConHistorial(Object p1) {
    return '«$p1» eliminado. Se conserva su historial.';
  }

  @override
  String removalCategoriaConPlatos(Object p1, Object p2) {
    return 'No se puede eliminar la categoría «$p1»: tiene $p2 platos. Elimina o cambia de categoría esos platos primero.';
  }

  @override
  String removalMesaOcupada(Object p1) {
    return 'La mesa $p1 tiene un pedido activo: no se puede eliminar.';
  }

  @override
  String removalMesaUnida(Object p1) {
    return 'La mesa $p1 está unida a otras: sepárala antes de eliminarla.';
  }

  @override
  String get cashierAgregarPropina => 'Agregar propina';

  @override
  String get cashierMontoPropinaS => 'Monto de propina (S/)';

  @override
  String get cashierMetodoPropina => 'Método de la propina';

  @override
  String get cashierTotalConsumo => 'Total consumo';

  @override
  String get cashierPropina => 'Propina';

  @override
  String get cashierTotalARecibir => 'Total a recibir';

  @override
  String get cashierPropinaInvalida =>
      'La propina debe ser mayor que 0, con máximo 2 decimales y hasta S/ 100,000.00.';

  @override
  String get cashierPropinaMetodo =>
      'La propina solo puede ser en efectivo, Yape o Plin.';

  @override
  String get cashierPropinaNoEsVenta =>
      'La propina no es venta: no va en el comprobante ni en el total del pedido.';

  @override
  String cashierPropinasEn(Object p1) {
    return 'Propinas en $p1';
  }

  @override
  String get cashierPropinasCierreNota =>
      'Las propinas no son ventas. La de efectivo suma al efectivo esperado del cajón; Yape y Plin no pasan por el cajón.';

  @override
  String cashierPropinasCaja(Object p1) {
    return 'Propinas · $p1';
  }

  @override
  String get reportPropinas => 'Propinas';

  @override
  String reportPropinasTotal(Object total, Object ops) {
    return 'Total de propinas: $total · $ops';
  }

  @override
  String get reportPropinasPorMetodo => 'Por método';

  @override
  String get reportPropinasPorMesero => 'Por mesero';

  @override
  String get reportSinPropinas => 'No se registraron propinas en este periodo.';

  @override
  String get reportPropinasNota =>
      'Las propinas no suman en el total vendido, el ticket promedio ni el desglose por método de pago.';
}
