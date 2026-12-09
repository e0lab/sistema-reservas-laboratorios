-- ============================================================================
-- Datos de prueba realistas (Seed)
-- Orden de carga: tablas padre -> tablas hijas -> tabla transaccional
-- Nota: Para recargar desde cero, ejecuta primero schema.sql y views_and_triggers.sql
-- ============================================================================

USE reservas_laboratorios_db;

-- 1. Laboratorios (IDs 1, 2, 3)
INSERT INTO laboratorios (codigo, nombre, pabellon, capacidad) VALUES
    ('LAB-SIS-01', 'Laboratorio de Sistemas y Bases de Datos', 'Pabellón A', 30),
    ('LAB-ELE-02', 'Laboratorio de Electrónica y Robótica', 'Pabellón B', 24),
    ('LAB-RED-03', 'Laboratorio de Redes y Telecomunicaciones', 'Pabellón C', 20);

-- 2. Equipos (IDs 1 al 8; el equipo 6 inicia en 'mantenimiento' a propósito)
INSERT INTO equipos (codigo_patrimonial, nombre, categoria, estado, laboratorio_id) VALUES
    ('EQ-COMP-001', 'Laptop Dell Latitude 5430', 'computo', 'disponible', 1),
    ('EQ-COMP-002', 'Laptop Lenovo ThinkPad E14', 'computo', 'disponible', 1),
    ('EQ-AUD-001', 'Proyector Epson PowerLite X49', 'audiovisual', 'disponible', 1),
    ('EQ-ELE-001', 'Osciloscopio Digital Tektronix TBS1052C', 'electronica', 'disponible', 2),
    ('EQ-ELE-002', 'Kit Arduino Mega 2560 + Sensores', 'electronica', 'disponible', 2),
    ('EQ-ELE-003', 'Multímetro Digital Fluke 117', 'electronica', 'mantenimiento', 2),
    ('EQ-RED-001', 'Router Cisco ISR 4321', 'redes', 'disponible', 3),
    ('EQ-RED-002', 'Switch Cisco Catalyst 2960', 'redes', 'disponible', 3);

-- 3. Usuarios (IDs 1 al 5)
INSERT INTO usuarios (codigo_universitario, nombres, apellidos, correo, rol) VALUES
    ('20240011', 'Valeria', 'Quispe Morales', 'v.quispe@universidad.edu.pe', 'estudiante'),
    ('20240025', 'Diego', 'Fernández Rojas', 'd.fernandez@universidad.edu.pe', 'estudiante'),
    ('20240042', 'Camila', 'Salazar Paredes', 'c.salazar@universidad.edu.pe', 'estudiante'),
    ('20230108', 'Mateo', 'Vargas Huamán', 'm.vargas@universidad.edu.pe', 'estudiante'),
    ('DOC-009', 'Ricardo', 'Mendoza Silva', 'r.mendoza@universidad.edu.pe', 'docente');

-- 4. Préstamos (históricos devueltos, activos y 1 retrasado)
-- Los triggers marcarán automáticamente los equipos 1, 5 y 7 como 'prestado'
INSERT INTO prestamos (
    usuario_id, equipo_id, fecha_prestamo, fecha_devolucion_esperada,
    fecha_devolucion_real, estado, observaciones
) VALUES
    (1, 1, '2026-11-10 09:00:00', '2026-11-10 13:00:00', '2026-11-10 12:45:00', 'devuelto', 'Práctica de modelado relacional'),
    (2, 4, '2026-11-18 14:00:00', '2026-11-18 18:00:00', '2026-11-18 17:50:00', 'devuelto', 'Medición de señales en laboratorio'),
    (1, 1, '2026-12-08 08:30:00', '2026-12-10 18:00:00', NULL, 'activo', 'Desarrollo de API para proyecto final'),
    (3, 5, '2026-12-08 10:00:00', '2026-12-09 18:00:00', NULL, 'activo', 'Prototipo de sensores de temperatura'),
    (4, 7, '2026-12-01 09:00:00', '2026-12-03 18:00:00', NULL, 'retrasado', 'Configuración de VLANs y enrutamiento');