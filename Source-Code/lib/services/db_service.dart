import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DbService {
  DbService._();
  static final DbService instance = DbService._();

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'pawpulse.db');
    return openDatabase(
      path,
      version: 8,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createUsers(db);
        await _createPets(db);
        await _createMedications(db);
        await _createDoseRecords(db);
        await _createSideEffects(db);
        await _createVeterinarians(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 1) {
          await _createUsers(db);
        }
        if (oldVersion < 2) {
          await _createPets(db);
        }
        if (oldVersion < 3) {
          await _createMedications(db);
        }
        if (oldVersion < 4) {
          await _upgradeMedicationsV4(db);
        }
        if (oldVersion < 5) {
          await _upgradeMedicationsV5(db);
        }
        if (oldVersion < 6) {
          await _createDoseRecords(db);
        }
        if (oldVersion < 7) {
          await _createSideEffects(db);
        }
        if (oldVersion < 8) {
          await _createVeterinarians(db);
          await _upgradeUsersV8(db);
        }
      },
    );
  }

  Future<void> _createUsers(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        photo_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createPets(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        breed TEXT NOT NULL DEFAULT '',
        date_of_birth TEXT,
        age_text TEXT,
        gender TEXT NOT NULL,
        weight_kg REAL,
        allergies TEXT NOT NULL DEFAULT '',
        medical_conditions TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        photo_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_pets_user_id ON pets(user_id)',
    );
  }

  Future<void> _createMedications(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        pet_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT '',
        dosage REAL NOT NULL,
        dosage_unit TEXT NOT NULL,
        administration_method TEXT NOT NULL DEFAULT '',
        start_date TEXT NOT NULL,
        end_date TEXT,
        frequency TEXT NOT NULL,
        frequency_type TEXT NOT NULL DEFAULT 'once_daily',
        schedule_times TEXT NOT NULL DEFAULT '',
        schedule_days TEXT NOT NULL DEFAULT '',
        instructions TEXT NOT NULL DEFAULT '',
        veterinarian_name TEXT NOT NULL DEFAULT '',
        total_quantity REAL,
        remaining_quantity REAL,
        low_stock_threshold REAL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_medications_user_id ON medications(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_medications_pet_id ON medications(pet_id)',
    );
  }

  Future<void> _upgradeMedicationsV4(Database db) async {
    final columns = await db.rawQuery("PRAGMA table_info(medications)");
    final names = columns.map((c) => c['name'] as String).toSet();
    if (!names.contains('frequency_type')) {
      await db.execute(
        "ALTER TABLE medications ADD COLUMN frequency_type TEXT NOT NULL DEFAULT 'once_daily'",
      );
    }
    if (!names.contains('schedule_times')) {
      await db.execute(
        "ALTER TABLE medications ADD COLUMN schedule_times TEXT NOT NULL DEFAULT ''",
      );
    }
    if (!names.contains('schedule_days')) {
      await db.execute(
        "ALTER TABLE medications ADD COLUMN schedule_days TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  Future<void> _upgradeMedicationsV5(Database db) async {
    final columns = await db.rawQuery("PRAGMA table_info(medications)");
    final names = columns.map((c) => c['name'] as String).toSet();
    if (!names.contains('low_stock_threshold')) {
      await db.execute(
        'ALTER TABLE medications ADD COLUMN low_stock_threshold REAL',
      );
    }
  }

  Future<void> _createDoseRecords(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS dose_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        pet_id INTEGER NOT NULL,
        medication_id INTEGER NOT NULL,
        scheduled_date TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        status TEXT NOT NULL,
        logged_at TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE,
        FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_dose_user_date ON dose_records(user_id, scheduled_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_dose_pet ON dose_records(pet_id)',
    );
  }

  Future<void> _createSideEffects(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS side_effects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        pet_id INTEGER NOT NULL,
        medication_id INTEGER NOT NULL,
        symptoms TEXT NOT NULL,
        observed_at TEXT NOT NULL,
        severity TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE,
        FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_side_effects_pet ON side_effects(pet_id, observed_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_side_effects_user ON side_effects(user_id, observed_at)',
    );
  }

  Future<void> _createVeterinarians(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS veterinarians (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        pet_id INTEGER,
        name TEXT NOT NULL,
        clinic_name TEXT NOT NULL DEFAULT '',
        phone TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_vets_user_id ON veterinarians(user_id)',
    );
  }

  Future<void> _upgradeUsersV8(Database db) async {
    final columns = await db.rawQuery("PRAGMA table_info(users)");
    final names = columns.map((c) => c['name'] as String).toSet();
    if (!names.contains('photo_path')) {
      await db.execute('ALTER TABLE users ADD COLUMN photo_path TEXT');
    }
  }
}
