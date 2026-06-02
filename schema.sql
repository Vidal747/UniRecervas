DROP DATABASE IF EXISTS poli_space_reservation;
CREATE DATABASE poli_space_reservation
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE poli_space_reservation;

-- =========================================================
-- 1. USERS
-- Clase base abstracta: User
-- =========================================================

CREATE TABLE `users` (
  `id` char(36) NOT NULL DEFAULT uuid(),
  `identification` varchar(50) NOT NULL,
  `name` varchar(150) NOT NULL,
  `phone` varchar(100) DEFAULT NULL,
  `institutional_email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `status` enum('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
    
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_identification` (`identification`),
  UNIQUE KEY `uq_users_institutional_email` (`institutional_email`),
  KEY `idx_users_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- =========================================================
-- 2. STUDENTS
-- Especializacion de User
-- =========================================================

CREATE TABLE students (
    user_id CHAR(36) NOT NULL,
    student_code VARCHAR(50) NOT NULL,
    program VARCHAR(150) NOT NULL,
    semester INT NOT NULL,

    PRIMARY KEY (user_id),
    UNIQUE KEY uq_students_student_code (student_code),

    CONSTRAINT chk_students_semester
        CHECK (semester > 0),

    CONSTRAINT fk_students_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;


-- =========================================================
-- 3. ADMINISTRATORS
-- Especializacion de User
-- =========================================================

CREATE TABLE administrators (
    user_id CHAR(36) NOT NULL,
    employee_code VARCHAR(50) NOT NULL,
    position VARCHAR(150) NOT NULL,

    PRIMARY KEY (user_id),
    UNIQUE KEY uq_administrators_employee_code (employee_code),

    CONSTRAINT fk_administrators_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;


-- =========================================================
-- 4. SPACES
-- Espacios fisicos reservables
-- =========================================================

CREATE TABLE spaces (
    id CHAR(36) NOT NULL DEFAULT (UUID()),
    name VARCHAR(150) NOT NULL,
    type ENUM(
        'CLASSROOM',
        'LABORATORY',
        'COURT',
        'AUDITORIUM',
        'OTHER'
    ) NOT NULL,
    location VARCHAR(200) NOT NULL,
    capacity INT NOT NULL,
    status ENUM(
        'AVAILABLE',
        'DISABLED',
        'UNDER_MAINTENANCE',
        'RESTRICTED'
    ) NOT NULL DEFAULT 'AVAILABLE',
    description TEXT NULL,

    created_by_administrator_id CHAR(36) NULL,
    updated_by_administrator_id CHAR(36) NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_spaces_type (type),
    KEY idx_spaces_status (status),
    KEY idx_spaces_location (location),
    KEY idx_spaces_created_by_administrator (created_by_administrator_id),
    KEY idx_spaces_updated_by_administrator (updated_by_administrator_id),

    CONSTRAINT chk_spaces_capacity
        CHECK (capacity >= 0),

    CONSTRAINT fk_spaces_created_by_administrator
        FOREIGN KEY (created_by_administrator_id)
        REFERENCES administrators(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    CONSTRAINT fk_spaces_updated_by_administrator
        FOREIGN KEY (updated_by_administrator_id)
        REFERENCES administrators(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;


-- =========================================================
-- 5. RESOURCES
-- Recursos reutilizables asignables a espacios
-- =========================================================

CREATE TABLE resources (
    id CHAR(36) NOT NULL DEFAULT (UUID()),
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    status ENUM(
        'AVAILABLE',
        'DISABLED',
        'UNDER_MAINTENANCE'
    ) NOT NULL DEFAULT 'AVAILABLE',

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_resources_name (name),
    KEY idx_resources_status (status)
) ENGINE = InnoDB;


-- =========================================================
-- 6. SPACE_RESOURCES
-- Entidad puente entre Space y Resource
-- Relacion muchos a muchos con cantidad
-- =========================================================

CREATE TABLE space_resources (
    id CHAR(36) NOT NULL DEFAULT (UUID()),
    space_id CHAR(36) NOT NULL,
    resource_id CHAR(36) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    UNIQUE KEY uq_space_resources_space_resource (space_id, resource_id),

    KEY idx_space_resources_space (space_id),
    KEY idx_space_resources_resource (resource_id),

    CONSTRAINT chk_space_resources_quantity
        CHECK (quantity > 0),

    CONSTRAINT fk_space_resources_space
        FOREIGN KEY (space_id)
        REFERENCES spaces(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_space_resources_resource
        FOREIGN KEY (resource_id)
        REFERENCES resources(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;


-- =========================================================
-- 7. RESERVATIONS
-- Entidad central del dominio
-- =========================================================

CREATE TABLE reservations (
    id CHAR(36) NOT NULL DEFAULT (UUID()),

    student_id CHAR(36) NOT NULL,
    space_id CHAR(36) NOT NULL,
    approved_by_administrator_id CHAR(36) NULL,

    date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    purpose VARCHAR(500) NOT NULL,

    status ENUM(
        'PENDING',
        'APPROVED',
        'REJECTED',
        'CANCELLED',
        'COMPLETED',
        'RESCHEDULED'
    ) NOT NULL DEFAULT 'PENDING',

    observations TEXT NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_reservations_student (student_id),
    KEY idx_reservations_space (space_id),
    KEY idx_reservations_administrator (approved_by_administrator_id),
    KEY idx_reservations_date (date),
    KEY idx_reservations_status (status),
    KEY idx_reservations_space_date_time (space_id, date, start_time, end_time),

    CONSTRAINT chk_reservations_time_range
        CHECK (start_time < end_time),

    CONSTRAINT fk_reservations_student
        FOREIGN KEY (student_id)
        REFERENCES students(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_reservations_space
        FOREIGN KEY (space_id)
        REFERENCES spaces(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_reservations_approved_by_administrator
        FOREIGN KEY (approved_by_administrator_id)
        REFERENCES administrators(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;


-- =========================================================
-- 8. BLOCKED_PERIODS
-- Periodos donde un espacio no puede reservarse
-- =========================================================

CREATE TABLE blocked_periods (
    id CHAR(36) NOT NULL DEFAULT (UUID()),

    space_id CHAR(36) NOT NULL,
    date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    reason VARCHAR(500) NOT NULL,

    type ENUM(
        'CLASS_USAGE',
        'MAINTENANCE',
        'INSTITUTIONAL_EVENT',
        'HOLIDAY',
        'TEMPORARY_CLOSURE'
    ) NOT NULL,

    created_by_administrator_id CHAR(36) NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_blocked_periods_space (space_id),
    KEY idx_blocked_periods_administrator (created_by_administrator_id),
    KEY idx_blocked_periods_date (date),
    KEY idx_blocked_periods_type (type),
    KEY idx_blocked_periods_space_date_time (space_id, date, start_time, end_time),

    CONSTRAINT chk_blocked_periods_time_range
        CHECK (start_time < end_time),

    CONSTRAINT fk_blocked_periods_space
        FOREIGN KEY (space_id)
        REFERENCES spaces(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_blocked_periods_created_by_administrator
        FOREIGN KEY (created_by_administrator_id)
        REFERENCES administrators(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;


-- =========================================================
-- 9. NOTIFICATIONS
-- Historial de notificaciones enviadas al estudiante
-- =========================================================

CREATE TABLE notifications (
    id CHAR(36) NOT NULL DEFAULT (UUID()),

    student_id CHAR(36) NOT NULL,
    reservation_id CHAR(36) NULL,

    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,

    type ENUM(
        'APPROVAL',
        'REJECTION',
        'REMINDER',
        'CANCELLATION',
        'RESCHEDULE'
    ) NOT NULL,

    status ENUM(
        'PENDING',
        'SENT',
        'READ'
    ) NOT NULL DEFAULT 'PENDING',

    sent_at DATETIME NULL,
    read_at DATETIME NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_notifications_student (student_id),
    KEY idx_notifications_reservation (reservation_id),
    KEY idx_notifications_type (type),
    KEY idx_notifications_status (status),

    CONSTRAINT fk_notifications_student
        FOREIGN KEY (student_id)
        REFERENCES students(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_notifications_reservation
        FOREIGN KEY (reservation_id)
        REFERENCES reservations(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;
