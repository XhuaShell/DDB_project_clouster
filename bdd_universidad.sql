
-- 1. CREAR Y SELECCIONAR LA BASE DE DATOS
CREATE DATABASE IF NOT EXISTS bdd_universidad
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE bdd_universidad;

-- ============================================================
-- TABLAS
-- ============================================================

-- Facultades (catálogo pequeño)
CREATE TABLE IF NOT EXISTS facultad (
    id_facultad   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(80)  NOT NULL,
    codigo        CHAR(4)      NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Estudiantes
CREATE TABLE IF NOT EXISTS estudiante (
    id_estudiante INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cedula        VARCHAR(20)  NOT NULL UNIQUE,
    nombres       VARCHAR(60)  NOT NULL,
    apellidos     VARCHAR(60)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    id_facultad   TINYINT UNSIGNED NOT NULL,
    fecha_ingreso DATE         NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_est_fac FOREIGN KEY (id_facultad)
        REFERENCES facultad(id_facultad) ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Profesores
CREATE TABLE IF NOT EXISTS profesor (
    id_profesor   SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cedula        VARCHAR(20)  NOT NULL UNIQUE,
    nombres       VARCHAR(60)  NOT NULL,
    apellidos     VARCHAR(60)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    id_facultad   TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_prof_fac FOREIGN KEY (id_facultad)
        REFERENCES facultad(id_facultad) ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Materias
CREATE TABLE IF NOT EXISTS materia (
    id_materia    SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo        VARCHAR(10)  NOT NULL UNIQUE,
    nombre        VARCHAR(100) NOT NULL,
    creditos      TINYINT UNSIGNED NOT NULL DEFAULT 3,
    id_facultad   TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_mat_fac FOREIGN KEY (id_facultad)
        REFERENCES facultad(id_facultad) ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Matrículas  (estudiante ↔ materia ↔ profesor por periodo)
CREATE TABLE IF NOT EXISTS matricula (
    id_matricula  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT UNSIGNED NOT NULL,
    id_materia    SMALLINT UNSIGNED NOT NULL,
    id_profesor   SMALLINT UNSIGNED NOT NULL,
    periodo       CHAR(6)      NOT NULL COMMENT 'Ej: 2024-1',
    nota_final    DECIMAL(4,2) NULL,
    UNIQUE KEY uq_mat (id_estudiante, id_materia, periodo),
    CONSTRAINT fk_mat_est  FOREIGN KEY (id_estudiante) REFERENCES estudiante(id_estudiante) ON UPDATE CASCADE,
    CONSTRAINT fk_mat_mat  FOREIGN KEY (id_materia)    REFERENCES materia(id_materia)       ON UPDATE CASCADE,
    CONSTRAINT fk_mat_prof FOREIGN KEY (id_profesor)   REFERENCES profesor(id_profesor)     ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- DATOS DE EJEMPLO (pocos registros)
-- ============================================================

INSERT IGNORE INTO facultad (nombre, codigo) VALUES
  ('Ingeniería de Sistemas',  'INGS'),
  ('Administración',          'ADMI'),
  ('Ciencias Básicas',        'CIEN');

INSERT IGNORE INTO estudiante (cedula, nombres, apellidos, email, id_facultad, fecha_ingreso) VALUES
  ('1001', 'Carlos',  'Gómez',   'cgomez@uni.edu',   1, '2023-02-01'),
  ('1002', 'Lucía',   'Martínez','lmartinez@uni.edu', 1, '2023-02-01'),
  ('1003', 'Andrés',  'Torres',  'atorres@uni.edu',   2, '2024-02-01');

INSERT IGNORE INTO profesor (cedula, nombres, apellidos, email, id_facultad) VALUES
  ('2001', 'Diana',  'Ramírez', 'dramirez@uni.edu', 1),
  ('2002', 'Felipe', 'Vargas',  'fvargas@uni.edu',  2);

INSERT IGNORE INTO materia (codigo, nombre, creditos, id_facultad) VALUES
  ('INS101', 'Fundamentos de Programación', 3, 1),
  ('INS201', 'Base de Datos',               3, 1),
  ('ADM101', 'Contabilidad General',        3, 2);

INSERT IGNORE INTO matricula (id_estudiante, id_materia, id_profesor, periodo, nota_final) VALUES
  (1, 1, 1, '2024-1', 4.50),
  (1, 2, 1, '2024-1', 3.80),
  (2, 1, 1, '2024-1', 4.00),
  (3, 3, 2, '2024-1', 3.50);

-- ============================================================
-- USUARIO DE APLICACIÓN (mínimo privilegio — editable en nodos)
-- Ajusta el host '%' al rango de IP real de tu red
-- ============================================================

CREATE USER IF NOT EXISTS 'uni_app'@'%' IDENTIFIED BY 'CambiarEstaContrasena123!';
GRANT SELECT, INSERT, UPDATE, DELETE ON bdd_universidad.* TO 'uni_app'@'%';
FLUSH PRIVILEGES;

-- ============================================================
-- FIN DEL SCRIPT
-- ============================================================
