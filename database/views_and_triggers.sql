-- vistas y triggers de reglas de negocio
-- ejecutar Después de schema.sql y antes de seed.sql

USE reservas_laboratorios_db;

-- 1. Vista : resumen legible de préstamos (Evita repetir 3 join en cada consulta)

CREATE OR REPLACE VIEW vw_prestamos_detalle AS
SELECT
    p.id AS prestamo_id,
    u.codigo_universitario,
    CONCAT(u.nombres, ' ', u.apellidos) AS usuario,
    u.rol,
    e.codigo_patrimonial,
    e.nombre AS equipo,
    e.categoria,
    l.nombre AS laboratorio,
    p.fecha_prestamo,
    p.fecha_devolucion_esperada,
    p.fecha_devolucion_real,
    p.estado AS estado_prestamo,
    p.observaciones
FROM prestamos p
INNER JOIN usuarios u ON p.usuario_id = u.id
INNER JOIN equipos e ON p.equipo_id = e.id
INNER JOIN laboratorios l ON e.laboratorio_id = l.id;

-- Limpiar triggers previos para poder re-ejecutar el script sin errores
DROP TRIGGER IF EXISTS trg_prestamos_before_insert;
DROP TRIGGER IF EXISTS trg_prestamos_after_insert;
DROP TRIGGER IF EXISTS trg_prestamos_after_update;

DELIMITER //

-- 2. TRIGGER BEFORE INSERT: Impide prestar un equipo que no esté disponible
CREATE TRIGGER trg_prestamos_before_insert
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
    DECLARE v_estado_equipo VARCHAR(20);

    IF NEW.estado IN ('activo', 'retrasado') THEN
        SELECT estado INTO v_estado_equipo
        FROM equipos
        WHERE id = NEW.equipo_id;

        IF v_estado_equipo IS NOT NULL AND v_estado_equipo <> 'disponible' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'No se puede prestar el equipo: no se encuentra disponible.';
        END IF;
    END IF;
END //

-- 3. TRIGGER AFTER INSERT: Marca el equipo como 'prestado' automáticamente
CREATE TRIGGER trg_prestamos_after_insert
AFTER INSERT ON prestamos
FOR EACH ROW
BEGIN
    IF NEW.estado IN ('activo', 'retrasado') THEN
        UPDATE equipos
        SET estado = 'prestado'
        WHERE id = NEW.equipo_id;
    END IF;
END //

-- 4. TRIGGER AFTER UPDATE: Libera el equipo a 'disponible' al devolver o cancelar
CREATE TRIGGER trg_prestamos_after_update
AFTER UPDATE ON prestamos
FOR EACH ROW
BEGIN
    IF OLD.estado IN ('activo', 'retrasado')
       AND NEW.estado IN ('devuelto', 'cancelado') THEN
        UPDATE equipos
        SET estado = 'disponible'
        WHERE id = NEW.equipo_id;
    END IF;
END //

DELIMITER ;