-- ============================================================
-- SOLUCIÓN — Proyecto FinCore S.A. (Miguel Camayo)
-- Incluye los datos originales de datos_fincore.sql (sin modificar) y los objetos de la solución
-- Proyecto Avanzado SQL — IPS Datax
-- Motor: MySQL 8.0+
-- ============================================================

DROP DATABASE IF EXISTS fincore_sa;
CREATE DATABASE fincore_sa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE fincore_sa;

-- ------------------------------------------------------------
-- TABLA: clientes
-- ------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente      INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    documento       VARCHAR(20)  NOT NULL UNIQUE,
    email           VARCHAR(100),
    telefono        VARCHAR(20),
    ciudad          VARCHAR(50),
    segmento        ENUM('Personal','Empresarial') NOT NULL,
    categoria_riesgo CHAR(1)     NOT NULL COMMENT 'A=Excelente, B=Bueno, C=Regular, D=Alto riesgo',
    fecha_alta      DATE         NOT NULL,
    activo          TINYINT(1)   NOT NULL DEFAULT 1
);

-- ------------------------------------------------------------
-- TABLA: productos_credito
-- ------------------------------------------------------------
CREATE TABLE productos_credito (
    id_producto     INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(80)  NOT NULL,
    tipo            ENUM('Personal','Empresarial','Hipotecario','Automotriz') NOT NULL,
    tasa_anual      DECIMAL(5,2) NOT NULL COMMENT 'Tasa nominal anual en %',
    plazo_min_meses INT          NOT NULL,
    plazo_max_meses INT          NOT NULL,
    monto_min       DECIMAL(12,2) NOT NULL,
    monto_max       DECIMAL(12,2) NOT NULL
);

-- ------------------------------------------------------------
-- TABLA: prestamos
-- ------------------------------------------------------------
CREATE TABLE prestamos (
    id_prestamo     INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente      INT           NOT NULL,
    id_producto     INT           NOT NULL,
    monto_otorgado  DECIMAL(12,2) NOT NULL,
    tasa_aplicada   DECIMAL(5,2)  NOT NULL,
    plazo_meses     INT           NOT NULL,
    fecha_otorgamiento DATE       NOT NULL,
    fecha_vencimiento  DATE       NOT NULL,
    cuota_mensual   DECIMAL(10,2) NOT NULL,
    saldo_pendiente DECIMAL(12,2) NOT NULL,
    estado          ENUM('Activo','Cancelado','Vencido','Refinanciado') NOT NULL DEFAULT 'Activo',
    dias_mora       INT           NOT NULL DEFAULT 0,
    FOREIGN KEY (id_cliente)  REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_producto) REFERENCES productos_credito(id_producto)
);

-- ------------------------------------------------------------
-- TABLA: pagos
-- ------------------------------------------------------------
CREATE TABLE pagos (
    id_pago         INT AUTO_INCREMENT PRIMARY KEY,
    id_prestamo     INT           NOT NULL,
    fecha_pago      DATE          NOT NULL,
    monto_pagado    DECIMAL(10,2) NOT NULL,
    tipo_pago       ENUM('Cuota','Prepago','Mora') NOT NULL,
    canal           ENUM('App','Sucursal','Transferencia','Débito Automático') NOT NULL,
    registrado_por  VARCHAR(50)   NOT NULL DEFAULT 'sistema',
    FOREIGN KEY (id_prestamo) REFERENCES prestamos(id_prestamo)
);

-- ------------------------------------------------------------
-- TABLA: auditoria_prestamos (el alumno la llena con trigger)
-- ------------------------------------------------------------
CREATE TABLE auditoria_prestamos (
    id_auditoria    INT AUTO_INCREMENT PRIMARY KEY,
    id_prestamo     INT           NOT NULL,
    campo_modificado VARCHAR(50)  NOT NULL,
    valor_anterior  VARCHAR(100),
    valor_nuevo     VARCHAR(100),
    fecha_cambio    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario         VARCHAR(50)   NOT NULL DEFAULT (USER())
);

-- ------------------------------------------------------------
-- TABLA: resumen_mensual (el alumno la llena con procedimiento)
-- ------------------------------------------------------------
CREATE TABLE resumen_mensual (
    id_resumen      INT AUTO_INCREMENT PRIMARY KEY,
    anio            INT           NOT NULL,
    mes             INT           NOT NULL,
    total_prestamos INT           NOT NULL DEFAULT 0,
    monto_total_otorgado DECIMAL(14,2) NOT NULL DEFAULT 0,
    total_pagos_recibidos DECIMAL(14,2) NOT NULL DEFAULT 0,
    prestamos_vencidos   INT       NOT NULL DEFAULT 0,
    tasa_morosidad  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    fecha_generacion DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_anio_mes (anio, mes)
);

-- ============================================================
-- INSERTS
-- ============================================================

INSERT INTO productos_credito (nombre, tipo, tasa_anual, plazo_min_meses, plazo_max_meses, monto_min, monto_max) VALUES
('Crédito Personal Flex',    'Personal',     28.00,  6,  48,   1000.00,  50000.00),
('Crédito Personal Plus',    'Personal',     22.00, 12,  60,   5000.00,  80000.00),
('Crédito Empresarial Básico','Empresarial', 18.00, 12,  36,  10000.00, 200000.00),
('Crédito Empresarial Pro',  'Empresarial',  15.50, 24,  72,  50000.00, 500000.00),
('Crédito Hipotecario',      'Hipotecario',  12.00, 60, 240, 100000.00,1000000.00),
('Crédito Automotriz',       'Automotriz',   19.50, 24,  72,   8000.00, 120000.00);

INSERT INTO clientes (nombre, documento, email, telefono, ciudad, segmento, categoria_riesgo, fecha_alta) VALUES
-- Categoría A (excelente) — 6 clientes
('Carlos Méndez Torres',     'DNI-10234567', 'cmendez@email.com',    '555-1001', 'Ciudad de México', 'Personal',    'A', '2021-03-15'),
('Laura Ramírez Vega',       'DNI-10234568', 'lramirez@email.com',   '555-1002', 'Guadalajara',      'Personal',    'A', '2021-05-20'),
('Inversiones GHL S.A.',     'RUC-20512345', 'contacto@ghl.com',     '555-2001', 'Monterrey',        'Empresarial', 'A', '2020-11-10'),
('Distribuidora Pacífico',   'RUC-20512346', 'dpacif@empresa.com',   '555-2002', 'Ciudad de México', 'Empresarial', 'A', '2021-01-08'),
('Miguel Ángel Fuentes',     'DNI-10234571', 'mfuentes@email.com',   '555-1005', 'Puebla',           'Personal',    'A', '2022-02-14'),
('Sofía Castillo Herrera',   'DNI-10234572', 'scastillo@email.com',  '555-1006', 'Guadalajara',      'Personal',    'A', '2022-07-30'),
-- Categoría B (bueno) — 6 clientes
('Roberto Silva Pardo',      'DNI-10234569', 'rsilva@email.com',     '555-1003', 'Monterrey',        'Personal',    'B', '2021-08-12'),
('Ana Patricia Ochoa',       'DNI-10234570', 'apochoa@email.com',    '555-1004', 'Puebla',           'Personal',    'B', '2022-01-25'),
('Tech Solutions MX S.A.',   'RUC-20512347', 'info@techsol.com',     '555-2003', 'Ciudad de México', 'Empresarial', 'B', '2021-06-18'),
('Constructora Norteña',     'RUC-20512348', 'cnortena@empresa.com', '555-2004', 'Monterrey',        'Empresarial', 'B', '2021-09-05'),
('Diego Hernández Cruz',     'DNI-10234575', 'dhernandez@email.com', '555-1009', 'Ciudad de México', 'Personal',    'B', '2022-04-10'),
('Valentina Torres Ruiz',    'DNI-10234576', 'vtorres@email.com',    '555-1010', 'Guadalajara',      'Personal',    'B', '2022-09-22'),
-- Categoría C (regular) — 5 clientes
('Jorge Luis Paredes',       'DNI-10234573', 'jparedes@email.com',   '555-1007', 'Ciudad de México', 'Personal',    'C', '2022-03-18'),
('Importadora del Centro',   'RUC-20512349', 'imp.centro@emp.com',   '555-2005', 'Puebla',           'Empresarial', 'C', '2022-05-30'),
('Patricia Morales Díaz',    'DNI-10234577', 'pmorales@email.com',   '555-1011', 'Monterrey',        'Personal',    'C', '2022-11-05'),
('Comercial Rápida S.R.L.',  'RUC-20512351', 'crapida@empresa.com',  '555-2007', 'Ciudad de México', 'Empresarial', 'C', '2023-01-20'),
('Fernando López Salinas',   'DNI-10234579', 'flopez@email.com',     '555-1013', 'Puebla',           'Personal',    'C', '2023-03-08'),
-- Categoría D (alto riesgo) — 3 clientes
('Elena Gutiérrez Blanco',   'DNI-10234574', 'egutierrez@email.com', '555-1008', 'Guadalajara',      'Personal',    'D', '2022-06-05'),
('Servicios Omega Ltda.',     'RUC-20512350', 'omega@empresa.com',    '555-2006', 'Ciudad de México', 'Empresarial', 'D', '2022-08-15'),
('Andrés Ramírez Soto',      'DNI-10234578', 'aramirez@email.com',   '555-1012', 'Monterrey',        'Personal',    'D', '2022-12-12');

INSERT INTO prestamos (id_cliente, id_producto, monto_otorgado, tasa_aplicada, plazo_meses, fecha_otorgamiento, fecha_vencimiento, cuota_mensual, saldo_pendiente, estado, dias_mora) VALUES
-- Préstamos ACTIVOS
(1,  2, 45000.00, 22.00, 36, '2023-01-10', '2026-01-10', 1672.00, 28000.00, 'Activo', 0),
(2,  1, 15000.00, 28.00, 24, '2023-03-15', '2025-03-15',  820.00,  6500.00, 'Activo', 0),
(3,  4,180000.00, 15.50, 60, '2022-06-01', '2027-06-01', 4320.00,130000.00, 'Activo', 0),
(4,  3, 90000.00, 18.00, 36, '2023-02-20', '2026-02-20', 3250.00, 62000.00, 'Activo', 0),
(5,  6, 35000.00, 19.50, 48, '2023-05-10', '2027-05-10', 1050.00, 28000.00, 'Activo', 0),
(6,  2, 25000.00, 22.00, 24, '2023-07-01', '2025-07-01', 1285.00, 15000.00, 'Activo', 0),
(7,  1, 20000.00, 28.00, 36, '2022-11-15', '2025-11-15',  855.00, 12000.00, 'Activo', 0),
(8,  2, 30000.00, 22.00, 36, '2023-04-20', '2026-04-20', 1115.00, 22500.00, 'Activo', 0),
(9,  3, 75000.00, 18.00, 24, '2023-06-01', '2025-06-01', 3740.00, 45000.00, 'Activo', 0),
(10, 4,250000.00, 15.50, 72, '2022-09-10', '2028-09-10', 5100.00,200000.00, 'Activo', 0),
(11, 1, 12000.00, 28.00, 18, '2023-08-05', '2025-02-05',  820.00,  7000.00, 'Activo', 0),
(12, 2, 18000.00, 22.00, 24, '2023-09-12', '2025-09-12',  925.00, 12000.00, 'Activo', 0),
(5,  5,200000.00, 12.00,120, '2022-04-01', '2032-04-01', 2860.00,175000.00, 'Activo', 0),
-- Préstamos VENCIDOS (para ejercicios de mora y aging)
(13, 1, 10000.00, 28.00, 12, '2022-08-01', '2023-08-01',  960.00,  8500.00, 'Vencido', 95),
(18, 1,  8000.00, 28.00, 12, '2022-10-15', '2023-10-15',  768.00,  7200.00, 'Vencido',180),
(19, 3, 55000.00, 18.00, 24, '2021-12-01', '2023-12-01', 2740.00, 40000.00, 'Vencido', 62),
-- Préstamos CANCELADOS
(1,  1, 10000.00, 28.00, 12, '2022-01-01', '2023-01-01',  955.00,     0.00, 'Cancelado', 0),
(2,  6, 20000.00, 19.50, 24, '2021-06-01', '2023-06-01', 1015.00,     0.00, 'Cancelado', 0),
(3,  3, 50000.00, 18.00, 18, '2021-03-01', '2022-09-01', 3180.00,     0.00, 'Cancelado', 0),
-- Préstamos REFINANCIADOS
(14, 3, 40000.00, 18.00, 24, '2022-07-01', '2024-07-01', 1990.00, 18000.00, 'Refinanciado', 0),
(20, 2, 22000.00, 22.00, 24, '2022-09-01', '2024-09-01', 1130.00, 10000.00, 'Refinanciado', 0);

INSERT INTO pagos (id_prestamo, fecha_pago, monto_pagado, tipo_pago, canal) VALUES
-- Pagos del préstamo 1 (Carlos Méndez)
(1, '2023-02-10', 1672.00, 'Cuota', 'Débito Automático'),
(1, '2023-03-10', 1672.00, 'Cuota', 'Débito Automático'),
(1, '2023-04-10', 1672.00, 'Cuota', 'Débito Automático'),
(1, '2023-05-10', 1672.00, 'Cuota', 'Débito Automático'),
(1, '2023-06-10', 1672.00, 'Cuota', 'Débito Automático'),
(1, '2023-07-10', 1672.00, 'Cuota', 'Débito Automático'),
-- Pagos del préstamo 2 (Laura Ramírez)
(2, '2023-04-15',  820.00, 'Cuota', 'App'),
(2, '2023-05-15',  820.00, 'Cuota', 'App'),
(2, '2023-06-15',  820.00, 'Cuota', 'App'),
(2, '2023-07-15',  820.00, 'Cuota', 'App'),
(2, '2023-08-15',  820.00, 'Cuota', 'App'),
-- Pagos del préstamo 3 (Inversiones GHL)
(3, '2022-07-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2022-08-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2022-09-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2022-10-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2022-11-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2022-12-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2023-01-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2023-02-01', 4320.00, 'Cuota', 'Transferencia'),
(3, '2023-03-01', 4320.00, 'Cuota', 'Transferencia'),
-- Pagos del préstamo 7 (Roberto Silva)
(7, '2022-12-15',  855.00, 'Cuota', 'Sucursal'),
(7, '2023-01-15',  855.00, 'Cuota', 'Sucursal'),
(7, '2023-02-15',  855.00, 'Cuota', 'Sucursal'),
(7, '2023-03-15',  855.00, 'Cuota', 'Sucursal'),
-- Prepago del préstamo 5
(5, '2023-10-15', 5000.00, 'Prepago', 'Transferencia'),
-- Pagos con mora (préstamos vencidos)
(14, '2023-09-20',  960.00, 'Cuota', 'Sucursal'),
(14, '2023-09-20',  150.00, 'Mora',  'Sucursal'),
(15, '2024-04-10',  768.00, 'Cuota', 'App'),
(15, '2024-04-10',  220.00, 'Mora',  'App'),
-- Pagos del préstamo 17 (Cancelado — Laura)
(17, '2021-07-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2021-08-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2021-09-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2021-10-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2021-11-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2021-12-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-01-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-02-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-03-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-04-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-05-01', 1015.00, 'Cuota', 'Débito Automático'),
(17, '2022-06-01', 1015.00, 'Cuota', 'Débito Automático'),
-- Pagos del préstamo 9 (Tech Solutions)
(9, '2023-07-01', 3740.00, 'Cuota', 'Transferencia'),
(9, '2023-08-01', 3740.00, 'Cuota', 'Transferencia'),
(9, '2023-09-01', 3740.00, 'Cuota', 'Transferencia'),
(9, '2023-10-01', 3740.00, 'Cuota', 'Transferencia'),
(9, '2023-11-01', 3740.00, 'Cuota', 'Transferencia'),
(9, '2023-12-01', 3740.00, 'Cuota', 'Transferencia');


-- Consulta de información de cada tabla

SELECT * FROM auditoria_prestamos;
SELECT * FROM clientes;
SELECT * FROM pagos;
SELECT * FROM prestamos;
SELECT * FROM productos_credito;
SELECT * FROM resumen_mensual;

-- Parte 1 — Exploración y función personalizada

-- Registros por tabla

SELECT 'clientes' AS tabla, COUNT(*) AS registros FROM clientes
UNION ALL SELECT 'pagos', COUNT(*) FROM pagos
UNION ALL SELECT 'prestamos', COUNT(*) FROM prestamos
UNION ALL SELECT 'productos_credito', COUNT(*) FROM productos_credito;

DROP FUNCTION IF EXISTS fn_clasificar_mora;

DELIMITER //

-- Clasifica un préstamo según sus días de mora (política de aging)
CREATE FUNCTION fn_clasificar_mora(p_dias_mora INT)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE v_categoria VARCHAR(50);

    -- Se evalúa del tramo más alto al más bajo: gana la primera condición que se cumple
    SET v_categoria = CASE
        WHEN p_dias_mora > 90 THEN 'Mora Crítica (+90d)'
        WHEN p_dias_mora > 60 THEN 'Mora Grave (61-90d)'
        WHEN p_dias_mora > 30 THEN 'Mora Media (31-60d)'
        WHEN p_dias_mora > 0  THEN 'Mora Temprana (1-30d)'
        ELSE 'Al día'
    END;

    RETURN v_categoria;
END //

DELIMITER ;

-- validación de acuerdo a los días en mora

SELECT fn_clasificar_mora(0)   AS d0,    -- Al día
       fn_clasificar_mora(30)  AS d30,   -- Mora Temprana (1-30d)
       fn_clasificar_mora(31)  AS d31,   -- Mora Media (31-60d)
       fn_clasificar_mora(60)  AS d60,   -- Mora Media (31-60d)
       fn_clasificar_mora(90)  AS d90,   -- Mora Grave (61-90d)
       fn_clasificar_mora(91)  AS d91,   -- Mora Crítica (+90d)
       fn_clasificar_mora(180) AS d180;  -- Mora Crítica (+90d)


-- Validación consultando el id de prestamo 15

SELECT id_prestamo, dias_mora, fn_clasificar_mora(dias_mora) AS clasificacion
FROM prestamos
WHERE estado = 'Vencido';

-- Parte 2 — Vistas de análisis

-- Vista 1: estado de la cartera. Une cada préstamo con su cliente y su producto,
-- calcula el porcentaje de saldo restante (saldo_pendiente / monto_otorgado)
-- y clasifica la mora con fn_clasificar_mora. 

DROP VIEW IF EXISTS vw_estado_cartera;

CREATE VIEW vw_estado_cartera AS
			SELECT
				p.id_prestamo,
				c.id_cliente,
				c.nombre AS cliente,
				c.documento,
				c.email AS correo,
				c.telefono,
				c.segmento,
				c.categoria_riesgo,
				pc.nombre AS producto,
				pc.tipo AS tipo_credito,
				p.monto_otorgado,
				p.tasa_aplicada,
				p.saldo_pendiente,
				ROUND((p.saldo_pendiente / p.monto_otorgado) * 100, 2) AS porcentaje_saldo_restante,
				p.estado,
				p.dias_mora,
				fn_clasificar_mora(p.dias_mora) AS clasificacion
FROM prestamos p
JOIN clientes c ON c.id_cliente = p.id_cliente
JOIN productos_credito pc ON pc.id_producto = p.id_producto
;

-- Validación vista estado cartera

SELECT * FROM vw_estado_cartera;
                    
-- Vista resumen clientes

-- Vista 2: resumen por cliente. LEFT JOIN para incluir clientes sin préstamos (aparecen en 0). Mora activa = días de mora máximos > 0

DROP VIEW IF EXISTS vw_resumen_clientes;

CREATE VIEW vw_resumen_clientes AS
			SELECT
				c.nombre AS cliente,
                COUNT(p.id_prestamo)                AS total_prestamos,
                COALESCE(SUM(p.monto_otorgado), 0)  AS monto_total_otorgado,
				COALESCE(SUM(p.saldo_pendiente), 0) AS saldo_consolidado,
				COALESCE(MAX(p.dias_mora), 0)       AS dias_mora_maximo,
				CASE 
						WHEN COALESCE(MAX(p.dias_mora), 0) > 0 THEN 'Sí' ELSE 'No' END AS mora_activa
FROM clientes c
LEFT JOIN prestamos p ON p.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nombre
;

-- Validación resumen clientes

SELECT * FROM vw_resumen_clientes;

-- Parte 3 — Trigger de auditoría

DROP TRIGGER IF EXISTS trg_auditoria_estado;


DELIMITER $$

-- Registra en auditoria_prestamos cada cambio en estado o dias_mora de un préstamo,
-- guardando el valor anterior y el nuevo (una fila por campo modificado).

CREATE TRIGGER trg_auditoria_estado
AFTER UPDATE ON prestamos
FOR EACH ROW
BEGIN
    -- Cambio en el estado
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO auditoria_prestamos (id_prestamo, campo_modificado, valor_anterior, valor_nuevo)
        VALUES (NEW.id_prestamo, 'estado', OLD.estado, NEW.estado);
    END IF;

    -- Cambio en los días de mora
    IF OLD.dias_mora <> NEW.dias_mora THEN
        INSERT INTO auditoria_prestamos (id_prestamo, campo_modificado, valor_anterior, valor_nuevo)
        VALUES (NEW.id_prestamo, 'dias_mora', OLD.dias_mora, NEW.dias_mora);
    END IF;
END $$

DELIMITER ;
        
-- Prueba de funcionamiento trigger trg_auditoria_estado

UPDATE prestamos SET estado = 'Vencido', dias_mora = 45 WHERE id_prestamo = 1;
SELECT * FROM auditoria_prestamos;   -- 2 filas: estado y dias_mora

UPDATE prestamos SET estado = 'Activo', dias_mora = 0 WHERE id_prestamo = 1;
SELECT * FROM auditoria_prestamos;   -- 4 filas en total

SELECT id_prestamo, estado, dias_mora FROM prestamos WHERE id_prestamo = 1;   -- Activo, 0: como al inicio

-- Parte 4 — Procedimientos almacenados

DROP PROCEDURE IF EXISTS sp_registrar_pago;

DELIMITER //

-- Registra un pago sobre un préstamo: valida los datos, inserta el pago, descuenta el saldo
-- y cancela el préstamo si el saldo llega a cero. Todo en una transacción con manejo de errores.
CREATE PROCEDURE sp_registrar_pago(
									IN  p_id_prestamo  INT,
									IN  p_monto_pagado DECIMAL(10,2),
									IN  p_tipo_pago    VARCHAR(20),
									IN  p_canal        VARCHAR(30),
									OUT p_mensaje      VARCHAR(200)
									)
BEGIN
    DECLARE v_estado      VARCHAR(20)   DEFAULT NULL;
    DECLARE v_saldo       DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_nuevo_saldo DECIMAL(12,2) DEFAULT NULL;

    -- Si ocurre cualquier error SQL: deshace todo y devuelve un mensaje
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_mensaje = 'Error: no se pudo registrar el pago, la operación fue revertida';
    END;

    START TRANSACTION;

    -- Busca el préstamo y bloquea la fila mientras dure la transacción
    SELECT estado, saldo_pendiente
    INTO v_estado, v_saldo
    FROM prestamos
    WHERE id_prestamo = p_id_prestamo
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('Error: no existe el préstamo ', p_id_prestamo);
    ELSEIF v_estado NOT IN ('Activo', 'Vencido') THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('Error: el préstamo ', p_id_prestamo, ' está ', v_estado, ' y no admite pagos');
    ELSEIF p_tipo_pago NOT IN ('Cuota', 'Prepago', 'Mora') THEN
        ROLLBACK;
        SET p_mensaje = 'Error: tipo de pago inválido (Cuota, Prepago o Mora)';
    ELSEIF p_canal NOT IN ('App', 'Sucursal', 'Transferencia', 'Débito Automático') THEN
        ROLLBACK;
        SET p_mensaje = 'Error: canal inválido (App, Sucursal, Transferencia o Débito Automático)';
    ELSEIF p_monto_pagado <= 0 THEN
        ROLLBACK;
        SET p_mensaje = 'Error: el monto debe ser mayor a cero';
    ELSEIF p_monto_pagado > v_saldo THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('Error: el monto supera el saldo pendiente (', v_saldo, ')');
    ELSE
        INSERT INTO pagos (id_prestamo, fecha_pago, monto_pagado, tipo_pago, canal)
        VALUES (p_id_prestamo, CURDATE(), p_monto_pagado, p_tipo_pago, p_canal);

        -- El nuevo saldo se calcula antes del UPDATE (ver nota abajo)
        SET v_nuevo_saldo = v_saldo - p_monto_pagado;

        UPDATE prestamos
        SET saldo_pendiente = v_nuevo_saldo,
            estado = CASE WHEN v_nuevo_saldo = 0 THEN 'Cancelado' ELSE estado END
        WHERE id_prestamo = p_id_prestamo;

        COMMIT;
        SET p_mensaje = CONCAT('Pago registrado en el préstamo ', p_id_prestamo, '. Saldo: ', v_nuevo_saldo);
    END IF;
END //

DELIMITER ;

-- Rechazos (no modifican datos)
CALL sp_registrar_pago(17, 100, 'Cuota', 'App', @m);  SELECT @m;
CALL sp_registrar_pago(20, 100, 'Cuota', 'App', @m);  SELECT @m;

-- Pago válido
CALL sp_registrar_pago(1, 100, 'Cuota', 'App', @m);   SELECT @m;   -- Saldo: 27900.00
SELECT * FROM pagos ORDER BY id_pago DESC LIMIT 1;

-- Revertir la prueba 
DELETE FROM pagos WHERE id_pago > 47;
UPDATE prestamos SET saldo_pendiente = 28000.00 WHERE id_prestamo = 1;


-- Procedimiento resumen general 

DROP PROCEDURE IF EXISTS sp_generar_resumen_mensual;

DELIMITER //

-- Calcula los indicadores de un mes y los guarda en resumen_mensual.
-- Si el mes ya existe lo actualiza (no duplica), gracias a UNIQUE (anio, mes).

CREATE PROCEDURE sp_generar_resumen_mensual(
    IN p_anio INT,
    IN p_mes  INT
)
BEGIN
    DECLARE v_total_prestamos INT           DEFAULT 0;
    DECLARE v_monto_total     DECIMAL(14,2) DEFAULT 0;
    DECLARE v_pagos_recibidos DECIMAL(14,2) DEFAULT 0;
    DECLARE v_vencidos        INT           DEFAULT 0;
    DECLARE v_tasa_morosidad  DECIMAL(5,2)  DEFAULT 0;

    -- Validación del parámetro
    IF p_mes < 1 OR p_mes > 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mes inválido: debe estar entre 1 y 12';
    END IF;

    -- Préstamos otorgados en el período, su monto y cuántos están vencidos
    SELECT COUNT(*),
           COALESCE(SUM(monto_otorgado), 0),
           COALESCE(SUM(estado = 'Vencido'), 0)
    INTO v_total_prestamos, v_monto_total, v_vencidos
    FROM prestamos
    WHERE YEAR(fecha_otorgamiento) = p_anio
      AND MONTH(fecha_otorgamiento) = p_mes;

    -- Pagos recibidos en el período
    SELECT COALESCE(SUM(monto_pagado), 0)
    INTO v_pagos_recibidos
    FROM pagos
    WHERE YEAR(fecha_pago) = p_anio
      AND MONTH(fecha_pago) = p_mes;

    -- Tasa de morosidad: % de los préstamos del período que están vencidos
    IF v_total_prestamos > 0 THEN
        SET v_tasa_morosidad = ROUND(v_vencidos / v_total_prestamos * 100, 2);
    END IF;

    -- Inserta, o actualiza si ya existe ese año y mes
    INSERT INTO resumen_mensual
        (anio, mes, total_prestamos, monto_total_otorgado, total_pagos_recibidos, prestamos_vencidos, tasa_morosidad)
    VALUES
        (p_anio, p_mes, v_total_prestamos, v_monto_total, v_pagos_recibidos, v_vencidos, v_tasa_morosidad)
    ON DUPLICATE KEY UPDATE
        total_prestamos       = v_total_prestamos,
        monto_total_otorgado  = v_monto_total,
        total_pagos_recibidos = v_pagos_recibidos,
        prestamos_vencidos    = v_vencidos,
        tasa_morosidad        = v_tasa_morosidad,
        fecha_generacion      = NOW();
END //

DELIMITER ;

-- Validación procedimiento sp_generar_resumen_mensual

CALL sp_generar_resumen_mensual(2022, 8);
CALL sp_generar_resumen_mensual(2023, 1);
CALL sp_generar_resumen_mensual(2023, 7);

SELECT * FROM resumen_mensual ORDER BY anio, mes;

-- Procedimiento refinanciar prestamo

DROP PROCEDURE IF EXISTS sp_refinanciar_prestamo;

DELIMITER //

-- Refinancia un préstamo: marca el original como Refinanciado y crea uno nuevo que toma el
-- saldo pendiente como monto. Ambas operaciones van en una transacción (juntas o ninguna).
CREATE PROCEDURE sp_refinanciar_prestamo(
    IN  p_id_prestamo INT,
    IN  p_nuevo_plazo INT,
    IN  p_nueva_tasa  DECIMAL(5,2),
    OUT p_mensaje     VARCHAR(200)
)
BEGIN
    DECLARE v_id_cliente  INT           DEFAULT NULL;
    DECLARE v_id_producto INT           DEFAULT NULL;
    DECLARE v_estado      VARCHAR(20)   DEFAULT NULL;
    DECLARE v_saldo       DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_tasa_mes    DECIMAL(12,8) DEFAULT 0;
    DECLARE v_cuota       DECIMAL(10,2) DEFAULT 0;
    DECLARE v_nuevo_id    INT           DEFAULT NULL;

    -- Ante cualquier error SQL: deshace todo y avisa
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_mensaje = 'Error: no se pudo refinanciar, la operación fue revertida';
    END;

    START TRANSACTION;

    -- Lee el préstamo original y bloquea la fila
    SELECT id_cliente, id_producto, estado, saldo_pendiente
    INTO v_id_cliente, v_id_producto, v_estado, v_saldo
    FROM prestamos
    WHERE id_prestamo = p_id_prestamo
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('Error: no existe el préstamo ', p_id_prestamo);
    ELSEIF v_estado NOT IN ('Activo', 'Vencido') THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('Error: el préstamo ', p_id_prestamo, ' está ', v_estado, ' y no se puede refinanciar');
    ELSEIF v_saldo <= 0 THEN
        ROLLBACK;
        SET p_mensaje = 'Error: el préstamo no tiene saldo pendiente para refinanciar';
    ELSEIF p_nuevo_plazo <= 0 OR p_nueva_tasa < 0 THEN
        ROLLBACK;
        SET p_mensaje = 'Error: el plazo debe ser mayor a cero y la tasa no puede ser negativa';
    ELSE
        -- Cuota mensual con la fórmula de cuota fija (sistema francés)
        IF p_nueva_tasa = 0 THEN
            SET v_cuota = ROUND(v_saldo / p_nuevo_plazo, 2);
        ELSE
            SET v_tasa_mes = p_nueva_tasa / 100 / 12;
            SET v_cuota = ROUND(v_saldo * v_tasa_mes / (1 - POW(1 + v_tasa_mes, -p_nuevo_plazo)), 2);
        END IF;

        -- 1) Marca el original como Refinanciado
        UPDATE prestamos
        SET estado = 'Refinanciado'
        WHERE id_prestamo = p_id_prestamo;

        -- 2) Crea el nuevo préstamo con el saldo pendiente como monto
        INSERT INTO prestamos
            (id_cliente, id_producto, monto_otorgado, tasa_aplicada, plazo_meses,
             fecha_otorgamiento, fecha_vencimiento, cuota_mensual, saldo_pendiente, estado, dias_mora)
        VALUES
            (v_id_cliente, v_id_producto, v_saldo, p_nueva_tasa, p_nuevo_plazo,
             CURDATE(), DATE_ADD(CURDATE(), INTERVAL p_nuevo_plazo MONTH), v_cuota, v_saldo, 'Activo', 0);

        SET v_nuevo_id = LAST_INSERT_ID();

        COMMIT;
        SET p_mensaje = CONCAT('Préstamo ', p_id_prestamo, ' refinanciado. Nuevo préstamo: ', v_nuevo_id,
                               ', monto ', v_saldo, ', cuota ', v_cuota);
    END IF;
END //

DELIMITER ;	


-- Validación procedimiento refinanciación de crédito

CALL sp_refinanciar_prestamo(15, 24, 20, @m);  SELECT @m;
SELECT * FROM prestamos WHERE id_prestamo IN (15, 22);
SELECT * FROM auditoria_prestamos;

-- Devolver los datos a su estado original (en este orden)
DELETE FROM prestamos WHERE id_prestamo = 22;
UPDATE prestamos SET estado = 'Vencido' WHERE id_prestamo = 15;

-- Parte 6 — Optimización

-- EXPLAIN ANTES de los índices (consulta del historial de pagos)
-- Conductora: productos_credito (rows=6, key=NULL, type=ALL), con Using temporary y
-- Using filesort. Las demás tablas ya usaban índice (llaves foráneas / llave primaria).

EXPLAIN SELECT pa.id_pago,
       pa.fecha_pago,
       pa.monto_pagado,
       pa.tipo_pago,
       pa.canal,
       p.id_prestamo,
       c.nombre  AS cliente,
       pc.nombre AS producto,
       p.estado  AS estado_prestamo
FROM pagos pa
JOIN prestamos p          ON p.id_prestamo = pa.id_prestamo
JOIN clientes c           ON c.id_cliente  = p.id_cliente
JOIN productos_credito pc ON pc.id_producto = p.id_producto
ORDER BY pa.fecha_pago DESC, pa.id_pago DESC
LIMIT 20;

-- Índices creados (columnas con mayor uso en filtros, JOIN y ORDER BY)
-- Nota: id_cliente, id_producto (prestamos) e id_prestamo (pagos) ya tienen índice automático por su llave foránea.

-- 1) idx_pagos_fecha: acelera el ORDER BY fecha_pago DESC, id_pago DESC del historial de pagos
CREATE INDEX idx_pagos_fecha ON pagos (fecha_pago, id_pago);

-- 2) idx_prestamos_estado: acelera los filtros por estado (vistas, reporte ejecutivo, sp_registrar_pago)
CREATE INDEX idx_prestamos_estado ON prestamos (estado);

-- 3) idx_prestamos_dias_mora: acelera las consultas por días de mora (aging, trigger)
CREATE INDEX idx_prestamos_dias_mora ON prestamos (dias_mora);

-- Actualiza las estadísticas para que el optimizador las use
ANALYZE TABLE pagos, prestamos;

-- EXPLAIN DESPUÉS de los índices (misma consulta)
-- Conductora: pagos. prestamos, productos_credito y clientes: type=eq_ref, rows=1.
-- Desapareció Using temporary. Queda Using filesort en pagos porque, con solo 47 filas,
-- el optimizador prefiere leer y ordenar a usar el índice.

EXPLAIN SELECT pa.id_pago,
       pa.fecha_pago,
       pa.monto_pagado,
       pa.tipo_pago,
       pa.canal,
       p.id_prestamo,
       c.nombre  AS cliente,
       pc.nombre AS producto,
       p.estado  AS estado_prestamo
FROM pagos pa
JOIN prestamos p          ON p.id_prestamo = pa.id_prestamo
JOIN clientes c           ON c.id_cliente  = p.id_cliente
JOIN productos_credito pc ON pc.id_producto = p.id_producto
ORDER BY pa.fecha_pago DESC, pa.id_pago DESC
LIMIT 20;

-- Nota: el enunciado habla de cinco consultas, pero la Parte 5 describe cuatro
-- (aging, top 5, historial de pagos y reporte ejecutivo); se resuelven las cuatro.

-- Parte 5 — Análisis avanzado de cartera

-- Aging de cartera: préstamos Activos y Vencidos agrupados por tramo de mora.
-- El porcentaje se calcula dividiendo el saldo de cada tramo entre el saldo total de
-- los préstamos Activos y Vencidos (subconsulta con el mismo filtro de estado).

SELECT clasificacion AS tramo_mora,
	   COUNT(*) AS cantidad_prestamos,
       SUM(saldo_pendiente) AS saldo_en_riesgo,
       ROUND(SUM(saldo_pendiente) /
             (SELECT SUM(saldo_pendiente)
              FROM vw_estado_cartera
              WHERE estado IN ('Activo', 'Vencido')) * 100, 2) AS pct_del_total
FROM vw_estado_cartera
WHERE estado IN ('Activo', 'Vencido')
GROUP BY clasificacion
ORDER BY MIN(dias_mora)
;

-- Top 5 de exposición crediticia vs. el promedio de saldo por cliente

SELECT c.cliente,
       c.saldo_consolidado,
       ROUND(prom.promedio, 2) AS promedio_cartera,
       ROUND(c.saldo_consolidado - prom.promedio, 2) AS diferencia,
       ROUND(c.saldo_consolidado / prom.promedio, 2) AS veces_el_promedio
FROM vw_resumen_clientes c
CROSS JOIN (SELECT AVG(saldo_consolidado) AS promedio
            FROM vw_resumen_clientes
            WHERE total_prestamos > 0) prom
ORDER BY c.saldo_consolidado DESC
LIMIT 5;


-- Historial de pagos: los 20 pagos más recientes con el préstamo, cliente y producto afectados

SELECT pa.id_pago,
       pa.fecha_pago,
       pa.monto_pagado,
       pa.tipo_pago,
       pa.canal,
       p.id_prestamo,
       c.nombre  AS cliente,
       pc.nombre AS producto,
       p.estado  AS estado_prestamo
       
FROM pagos pa
JOIN prestamos p          ON p.id_prestamo = pa.id_prestamo
JOIN clientes c           ON c.id_cliente  = p.id_cliente
JOIN productos_credito pc ON pc.id_producto = p.id_producto
ORDER BY pa.fecha_pago DESC, pa.id_pago DESC
LIMIT 20;

-- Reporte ejecutivo: cartera (préstamos Activos y Vencidos) por segmento y categoría de riesgo.
-- Cartera en riesgo = saldo de los créditos vencidos / saldo total del grupo.
SELECT segmento,
       categoria_riesgo,
       COUNT(*) AS total_creditos,
       ROUND(AVG(tasa_aplicada), 2) AS tasa_promedio,
       SUM(estado = 'Vencido') AS creditos_vencidos,
       SUM(saldo_pendiente) AS saldo_total,
       SUM(CASE WHEN estado = 'Vencido' THEN saldo_pendiente ELSE 0 END) AS saldo_en_riesgo,
       ROUND(SUM(CASE WHEN estado = 'Vencido' THEN saldo_pendiente ELSE 0 END)
             / SUM(saldo_pendiente) * 100, 2) AS pct_cartera_en_riesgo
FROM vw_estado_cartera
WHERE estado IN ('Activo', 'Vencido')
GROUP BY segmento, categoria_riesgo
ORDER BY segmento, categoria_riesgo;