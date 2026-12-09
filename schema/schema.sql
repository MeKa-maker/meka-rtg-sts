-- =====================================================
-- MEKA RTG & STS
-- SCHEMA.SQL V6 FINAL
-- Cloudflare D1 / SQLite
-- =====================================================

PRAGMA foreign_keys = ON;

-- =====================================================
-- USERS
-- =====================================================

CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'USER',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- ENGINE TYPES
-- =====================================================

CREATE TABLE engine_types (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    category TEXT NOT NULL
        CHECK(category IN ('RTG','STS')),

    name TEXT NOT NULL,

    manufacturer TEXT,

    arrival_year INTEGER,

    description TEXT,

    image_url TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    UNIQUE(category, name)
);

-- =====================================================
-- FUNCTIONS
-- =====================================================

CREATE TABLE functions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    engine_type_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    function_type TEXT NOT NULL
        CHECK(function_type IN ('PRIMARY','SUPPORT')),

    display_order INTEGER DEFAULT 0,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(engine_type_id)
        REFERENCES engine_types(id)
        ON DELETE CASCADE,

    UNIQUE(engine_type_id, name)
);

-- =====================================================
-- MOTORS
-- =====================================================

CREATE TABLE motors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    function_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(function_id)
        REFERENCES functions(id)
        ON DELETE CASCADE
);

-- =====================================================
-- MOTOR COMPARTMENTS
-- =====================================================

CREATE TABLE motor_compartments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    motor_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(motor_id)
        REFERENCES motors(id)
        ON DELETE CASCADE
);

-- =====================================================
-- ENCODERS
-- =====================================================

CREATE TABLE encoders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    motor_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(motor_id)
        REFERENCES motors(id)
        ON DELETE CASCADE
);

-- =====================================================
-- MOTOR SENSORS
-- =====================================================

CREATE TABLE motor_sensors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    motor_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(motor_id)
        REFERENCES motors(id)
        ON DELETE CASCADE
);

-- =====================================================
-- MOTOR LIMIT SWITCHES
-- =====================================================

CREATE TABLE motor_limit_switches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    motor_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(motor_id)
        REFERENCES motors(id)
        ON DELETE CASCADE
);

-- =====================================================
-- FUNCTION SENSORS
-- =====================================================

CREATE TABLE function_sensors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    function_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(function_id)
        REFERENCES functions(id)
        ON DELETE CASCADE
);

-- =====================================================
-- FUNCTION LIMIT SWITCHES
-- =====================================================

CREATE TABLE function_limit_switches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    function_id INTEGER NOT NULL,

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(function_id)
        REFERENCES functions(id)
        ON DELETE CASCADE
);

-- =====================================================
-- TOOLS
-- Outils de démontage et/ou réglage
-- pour moteurs, codeurs, capteurs et limit switch
-- =====================================================

CREATE TABLE tools (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    component_type TEXT NOT NULL
        CHECK(component_type IN (

            'MOTOR',
            'ENCODER',

            'MOTOR_SENSOR',
            'MOTOR_LIMIT_SWITCH',

            'FUNCTION_SENSOR',
            'FUNCTION_LIMIT_SWITCH'

        )),

    component_id INTEGER NOT NULL,

    tool_type TEXT NOT NULL
        CHECK(tool_type IN (
            'DISASSEMBLY',
            'ADJUSTMENT'
        )),

    name TEXT NOT NULL,

    description TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- DOCUMENTS
-- =====================================================

CREATE TABLE documents (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    engine_type_id INTEGER NOT NULL,

    title TEXT NOT NULL,

    document_type TEXT
        CHECK(document_type IN (
            'MANUAL',
            'ELECTRICAL_DIAGRAM',
            'MECHANICAL_DRAWING',
            'HYDRAULIC_DIAGRAM',
            'MAINTENANCE_PROCEDURE',
            'SPARE_PARTS_CATALOG',
            'TECHNICAL_NOTE',
            'OTHER'
        )),

    description TEXT,

    file_name TEXT NOT NULL,

    file_path TEXT NOT NULL,

    uploaded_by INTEGER,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(engine_type_id)
        REFERENCES engine_types(id)
        ON DELETE CASCADE,

    FOREIGN KEY(uploaded_by)
        REFERENCES users(id)
        ON DELETE SET NULL
);

-- =====================================================
-- DOCUMENTS ASSOCIES AUX FONCTIONS
-- =====================================================

CREATE TABLE document_functions (

    document_id INTEGER NOT NULL,

    function_id INTEGER NOT NULL,

    PRIMARY KEY(document_id, function_id),

    FOREIGN KEY(document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE,

    FOREIGN KEY(function_id)
        REFERENCES functions(id)
        ON DELETE CASCADE
);

-- =====================================================
-- TRAININGS
-- =====================================================

CREATE TABLE trainings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    engine_type_id INTEGER NOT NULL,

    title TEXT NOT NULL,

    description TEXT,

    duration_hours REAL,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(engine_type_id)
        REFERENCES engine_types(id)
        ON DELETE CASCADE
);

-- =====================================================
-- TRAINING DOCUMENTS
-- =====================================================

CREATE TABLE training_documents (

    training_id INTEGER NOT NULL,

    document_id INTEGER NOT NULL,

    PRIMARY KEY(training_id, document_id),

    FOREIGN KEY(training_id)
        REFERENCES trainings(id)
        ON DELETE CASCADE,

    FOREIGN KEY(document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE
);

-- =====================================================
-- PHOTOS
-- Toutes les photos :
-- plaque signalétique
-- vue générale
-- détail
-- démontage
-- réglage
-- formation
-- =====================================================

CREATE TABLE photos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    component_type TEXT NOT NULL,

    component_id INTEGER NOT NULL,

    photo_type TEXT NOT NULL
        CHECK(photo_type IN (
            'NAMEPLATE',
            'GENERAL',
            'DETAIL',
            'DISASSEMBLY',
            'ADJUSTMENT',
            'TRAINING'
        )),

    title TEXT,

    description TEXT,

    file_path TEXT NOT NULL,

    uploaded_by INTEGER,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(uploaded_by)
        REFERENCES users(id)
        ON DELETE SET NULL
);

-- =====================================================
-- INDEXES
-- =====================================================

CREATE INDEX idx_functions_engine_type
ON functions(engine_type_id);

CREATE INDEX idx_functions_type
ON functions(function_type);

CREATE INDEX idx_functions_display_order
ON functions(display_order);

CREATE INDEX idx_motors_function
ON motors(function_id);

CREATE INDEX idx_motor_compartments_motor
ON motor_compartments(motor_id);

CREATE INDEX idx_encoders_motor
ON encoders(motor_id);

CREATE INDEX idx_motor_sensors_motor
ON motor_sensors(motor_id);

CREATE INDEX idx_motor_limit_switches_motor
ON motor_limit_switches(motor_id);

CREATE INDEX idx_function_sensors_function
ON function_sensors(function_id);

CREATE INDEX idx_function_limit_switches_function
ON function_limit_switches(function_id);

CREATE INDEX idx_tools_component
ON tools(component_type, component_id);

CREATE INDEX idx_tools_type
ON tools(tool_type);

CREATE INDEX idx_documents_engine
ON documents(engine_type_id);

CREATE INDEX idx_documents_type
ON documents(document_type);

CREATE INDEX idx_document_functions_function
ON document_functions(function_id);

CREATE INDEX idx_trainings_engine
ON trainings(engine_type_id);

CREATE INDEX idx_photos_component
ON photos(component_type, component_id);

CREATE INDEX idx_photos_type
ON photos(photo_type);

-- =====================================================
-- DONNÉES DE BASE RECOMMANDÉES
-- =====================================================

INSERT INTO functions (
    engine_type_id,
    name,
    function_type,
    display_order
)
SELECT
    0,
    '',
    '',
    0
WHERE 0;

-- Fonctions principales attendues :
-- Levage
-- Chariot
-- Translation

-- Fonctions support attendues :
-- Commande
-- Communication
-- Supervision
-- Alimentation
-- Autre

-- =====================================================
-- FIN DU SCHEMA V6
-- =====================================================
