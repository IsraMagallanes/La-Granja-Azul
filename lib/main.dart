import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'features/removal/controllers/removal_providers.dart';
import 'features/removal/repositories/firestore_removal_repository.dart';
import 'features/business/controllers/business_providers.dart';
import 'features/business/repositories/firestore_business_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/tables/controllers/table_providers.dart';
import 'features/tables/repositories/firestore_table_repository.dart';
import 'features/cashier/controllers/cash_providers.dart';
import 'features/cashier/repositories/firestore_cash_repository.dart';
import 'features/inventory/controllers/inventory_providers.dart';
import 'features/inventory/repositories/firestore_inventory_repository.dart';
import 'features/utensils/controllers/utensil_providers.dart';
import 'features/utensils/repositories/firestore_utensil_repository.dart';
import 'features/orders/controllers/order_providers.dart';
import 'features/reports/controllers/report_providers.dart';
import 'features/reports/repositories/firestore_reports_repository.dart';
import 'features/orders/repositories/firestore_order_repository.dart';
import 'features/reservations/controllers/reservation_providers.dart';
import 'features/reservations/repositories/firestore_reservation_repository.dart';

import 'features/attendance/controllers/attendance_providers.dart';
import 'features/attendance/repositories/firestore_attendance_repositories.dart';
import 'features/audit/repositories/firestore_audit.dart';
import 'features/menu/controllers/menu_providers.dart';
import 'features/menu/repositories/firestore_dish_photo_repository.dart';
import 'features/menu/repositories/firestore_menu_repository.dart';

import 'features/auth/controllers/auth_providers.dart';
import 'features/auth/repositories/firebase_auth_repository.dart';
import 'features/identity/controllers/identity_providers.dart';
import 'features/settings/controllers/settings_providers.dart';
import 'features/settings/repositories/preferences_repository.dart';
import 'features/staff/controllers/staff_providers.dart';
import 'features/staff/repositories/firebase_staff_account_creator.dart';
import 'features/staff/repositories/firestore_restriction_repository.dart';
import 'features/staff/repositories/firestore_staff_repository.dart';
import 'features/users/controllers/user_providers.dart';
import 'features/users/repositories/firestore_user_repository.dart';
import 'core/local/app_database.dart';
import 'core/local/database_connection.dart';
import 'features/menu/repositories/cached_menu_repository.dart';
import 'features/menu/repositories/menu_local_store.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final firestore = FirebaseFirestore.instance;
  // Persistencia propia de Firestore (caché del SDK): se activa de forma explícita
  // en Android y Windows. En web queda en su valor por defecto (sin persistencia)
  // para evitar los conflictos entre pestañas; ahí la copia offline de la carta
  // la da SQLite (WebAssembly).
  if (!kIsWeb) {
    firestore.settings = const Settings(persistenceEnabled: true);
  }
  // Base SQLite local (Drift). Se abre al primer uso; si falla, la carta sigue
  // funcionando solo con Firestore (ver CachedMenuRepository).
  final database = AppDatabase(openAppDatabaseConnection());
  final menu = CachedMenuRepository(
    remote: FirestoreMenuRepository(firestore),
    local: DriftMenuLocalStore(database),
  );
  final accounts = FirebaseStaffAccountCreator();

  runApp(
    ProviderScope(
      overrides: [
        identitySessionTokenProvider.overrideWithValue(
          () async => FirebaseAuth.instance.currentUser?.getIdToken(),
        ),
        tableRepositoryProvider.overrideWithValue(
          FirestoreTableRepository(firestore),
        ),
        orderRepositoryProvider.overrideWithValue(
          FirestoreOrderRepository(firestore),
        ),
        inventoryRepositoryProvider.overrideWithValue(
          FirestoreInventoryRepository(firestore),
        ),
        removalRepositoryProvider.overrideWithValue(
          FirestoreRemovalRepository(firestore),
        ),
        utensilRepositoryProvider.overrideWithValue(
          FirestoreUtensilRepository(firestore),
        ),
        reportsRepositoryProvider.overrideWithValue(
          FirestoreReportsRepository(firestore),
        ),
        businessRepositoryProvider.overrideWithValue(
          FirestoreBusinessRepository(firestore),
        ),
        cashRepositoryProvider.overrideWithValue(
          FirestoreCashRepository(firestore),
        ),
        reservationRepositoryProvider.overrideWithValue(
          FirestoreReservationRepository(firestore),
        ),
        menuRepositoryProvider.overrideWithValue(menu),
        menuCacheStatusProvider.overrideWith((ref) => menu.status),
        dishPhotoRepositoryProvider.overrideWithValue(
          FirestoreDishPhotoRepository(FirebaseFirestore.instance),
        ),
        authRepositoryProvider.overrideWithValue(
          FirebaseAuthRepository(FirebaseAuth.instance),
        ),
        preferencesRepositoryProvider.overrideWithValue(
          FirestorePreferencesRepository(firestore),
        ),
        userRepositoryProvider.overrideWithValue(
          FirestoreUserRepository(firestore),
        ),
        staffRepositoryProvider.overrideWithValue(
          FirestoreStaffRepository(firestore, accounts),
        ),
        restrictionRepositoryProvider.overrideWithValue(
          FirestoreRestrictionRepository(firestore),
        ),
        auditRepositoryProvider.overrideWithValue(
          FirestoreAuditRepository(firestore),
        ),
        workerAttendanceRepositoryProvider.overrideWithValue(
          FirestoreWorkerAttendanceRepository(firestore),
        ),
        qrGenerationRepositoryProvider.overrideWithValue(
          FirestoreQrGenerationRepository(firestore),
        ),
        qrScanRepositoryProvider.overrideWithValue(
          FirestoreQrScanRepository(firestore),
        ),
        attendanceAdminRepositoryProvider.overrideWithValue(
          FirestoreAttendanceAdminRepository(firestore),
        ),
      ],
      child: const GranjaAzulApp(),
    ),
  );
}
