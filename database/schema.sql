--=================================
-- Sistema de reserva de laboratorio y préstamos de equipos
-- creado con mariaDB
--=================================

-- 1. creación de la base de datos
CREATE DATABASE IF NOT EXISTS reservas_laboratorios_db
    CHARACTER SET utf8mb4;

USE reservas_laboratorios_db;

-- 2. Borramos las tablas en orden inverso a sus dependencias.
-- Esto permitirá re-ejecutar el script las veces que necesitemos.

DROP TABLE IF EXISTS prestamos;
DROP TABLE IF EXISTS equipos;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS laboratorios;

-- 3. Creación tabla padre: LABORATORIOS

CREATE TABLE laboratorios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    pabellon VARCHAR(100) NOT NULL,
    capacidad SMALLINT UNSIGNED NOT NULL, 
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_laboratorios_codigo UNIQUE (codigo),
    CONSTRAINT chk_laboratorios_capacidad CHECK (capacidad > 0)
) ENGINE=InnoDB;

-- 4. tabla hija de laboratorios: EQUIPOS

CREATE TABLE equipos(
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_patrimonial VARCHAR(30) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    categoria ENUM('computo', 'electronica', 'audiovisual', 'redes', 'otro') NOT NULL,
    estado ENUM('disponible', 'prestado', 'mantenimiento', 'baja')NOT NULL DEFAULT 'disponible',
    laboratorio_id INT UNSIGNED NOT NULL,
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_equipos_codigo UNIQUE (codigo_patrimonial),
    CONSTRAINT fk_equipos_laboratorio
        FOREIGN KEY (laboratorio_id)
        REFERENCES laboratorios (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_equipos_estado (estado)
) ENGINE = InnoDB;

-- 5. tabla padres: usuarios 
CREATE TABLE usuarios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_universitario VARCHAR(20) NOT NULL,
    nombres VARCHAR(80) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    correo VARCHAR(120) NOT NULL,
    rol ENUM("estudiante", "docente", "administrador") NOT NULL DEFAULT "estudiante",
    creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uq_usuarios_codigo UNIQUE (codigo_universitario),
    CONSTRAINT uq_usuarios_correo UNIQUE (correo),
    CONSTRAINT chk_usuarios_correo CHECK (correo LIKE "%@%")
    ) ENGINE = InnoDB;

-- 6. Tabla transaccional PRESTAMOS

    CREATE TABLE prestamos(
        id INT UNSIGNED NOT NULL AUTO_INCREMENT,
        usuario_id INT UNSIGNED NOT NULL,
        equipo_id INT UNSIGNED NOT NULL,
        fecha_prestamo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        fecha_devolucion_esperada DATETIME NOT NULL,
        fecha_devolucion_real  DATETIME NULL,
        estado ENUM("activo","devuelto","retrasado","cancelado") NOT NULL DEFAULT "activo",
        observaciones VARCHAR(300) NULL,
        PRIMARY KEY (id),
        CONSTRAINT fk_prestamos_usuario
            FOREIGN KEY (usuario_id)
            REFERENCES usuarios (id)
            ON DELETE RESTRICT
            ON UPDATE CASCADE,
        CONSTRAINT fk_prestamos_equipo
            FOREIGN KEY (equipo_id)
            REFERENCES equipos (id) 
            ON DELETE RESTRICT
            ON UPDATE CASCADE,
        CONSTRAINT chk_prestamos_fecha_esperada
            CHECK (fecha_devolucion_esperada > fecha_prestamo),
        CONSTRAINT chk_prestamos_fecha_real
            CHECK (fecha_devolucion_real IS NULL OR fecha_devolucion_real >= fecha_prestamo),
        INDEX idx_prestamos_estado (estado),
        INDEX idx_prestamos_fecha (fecha_prestamo)
     ) ENGINE = InnoDB;
     

