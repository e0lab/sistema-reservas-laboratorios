-- Consultas analíticas y operativas clave
-- ============================================================================

USE reservas_laboratorios_db;

-- 1. INNER JOIN: Equipos disponibles con el nombre y pabellón de su laboratorio
SELECT
    e.codigo_patrimonial,
    e.nombre AS equipo,
    e.categoria,
    l.nombre AS laboratorio,
    l.pabellon
FROM equipos e
INNER JOIN laboratorios l ON e.laboratorio_id = l.id
WHERE e.estado = 'disponible'
ORDER BY l.nombre, e.nombre;

-- 2. LEFT JOIN + GROUP BY + agregación condicional: Resumen de inventario por laboratorio
SELECT
    l.codigo,
    l.nombre AS laboratorio,
    COUNT(e.id) AS total_equipos,
    SUM(CASE WHEN e.estado = 'disponible' THEN 1 ELSE 0 END) AS disponibles,
    SUM(CASE WHEN e.estado = 'prestado' THEN 1 ELSE 0 END) AS prestados,
    SUM(CASE WHEN e.estado = 'mantenimiento' THEN 1 ELSE 0 END) AS en_mantenimiento
FROM laboratorios l
LEFT JOIN equipos e ON l.id = e.laboratorio_id
GROUP BY l.id, l.codigo, l.nombre
ORDER BY total_equipos DESC;

-- 3. Uso de la VISTA: Préstamos activos y retrasados (los más urgentes primero)
SELECT
    prestamo_id,
    usuario,
    equipo,
    laboratorio,
    fecha_devolucion_esperada,
    estado_prestamo
FROM vw_prestamos_detalle
WHERE estado_prestamo IN ('activo', 'retrasado')
ORDER BY fecha_devolucion_esperada ASC;

-- 4. GROUP BY + HAVING: Usuarios que han solicitado al menos 2 préstamos
SELECT
    u.codigo_universitario,
    CONCAT(u.nombres, ' ', u.apellidos) AS usuario,
    COUNT(p.id) AS total_prestamos
FROM usuarios u
INNER JOIN prestamos p ON u.id = p.usuario_id
GROUP BY u.id, u.codigo_universitario, u.nombres, u.apellidos
HAVING COUNT(p.id) >= 2
ORDER BY total_prestamos DESC;

-- 5. Anti-JOIN (LEFT JOIN + IS NULL): Equipos que nunca han sido prestados
SELECT
    e.codigo_patrimonial,
    e.nombre AS equipo,
    e.estado,
    l.nombre AS laboratorio
FROM equipos e
INNER JOIN laboratorios l ON e.laboratorio_id = l.id
LEFT JOIN prestamos p ON e.id = p.equipo_id
WHERE p.id IS NULL
ORDER BY e.codigo_patrimonial;