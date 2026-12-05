-- EcoBarrio Circular | 14 tablas | Modelo relacional

-- MySQL 8.0.16+ | Crear en esquema nuevo; no elimina datos.

CREATE DATABASE ecobarrio_circular CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

USE ecobarrio_circular;

CREATE TABLE tipo_socio (
    id_tipo_socio INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_tipo_socio PRIMARY KEY (id_tipo_socio),
    CONSTRAINT uq_tipo_socio_1 UNIQUE (nombre),
    CONSTRAINT ck_tipo_socio_1 CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE socio (
    id_socio INT NOT NULL AUTO_INCREMENT,
    id_tipo_socio INT NOT NULL,
    rut VARCHAR(12) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    telefono VARCHAR(25) NULL,
    correo VARCHAR(150) NULL,
    direccion VARCHAR(250) NOT NULL,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    saldo_puntos DECIMAL(20,5) NOT NULL DEFAULT 0,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_socio PRIMARY KEY (id_socio),
    CONSTRAINT uq_socio_1 UNIQUE (rut),
    CONSTRAINT ck_socio_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_socio_2 CHECK (saldo_puntos >= 0),
    CONSTRAINT ck_socio_3 CHECK (telefono IS NOT NULL OR correo IS NOT NULL),
    CONSTRAINT fk_socio_1 FOREIGN KEY (id_tipo_socio) REFERENCES tipo_socio (id_tipo_socio) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE monitor (
    id_monitor INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(150) NOT NULL,
    usuario_bd VARCHAR(32) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_monitor PRIMARY KEY (id_monitor),
    CONSTRAINT uq_monitor_1 UNIQUE (usuario_bd),
    CONSTRAINT ck_monitor_1 CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE tipo_acopio (
    id_tipo_acopio INT NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(15) NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_tipo_acopio PRIMARY KEY (id_tipo_acopio),
    CONSTRAINT uq_tipo_acopio_1 UNIQUE (codigo),
    CONSTRAINT ck_tipo_acopio_1 CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE punto_acopio (
    id_punto_acopio INT NOT NULL AUTO_INCREMENT,
    id_tipo_acopio INT NOT NULL,
    id_punto_padre INT NULL,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(250) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_punto_acopio PRIMARY KEY (id_punto_acopio),
    CONSTRAINT uq_punto_acopio_1 UNIQUE (codigo),
    CONSTRAINT ck_punto_acopio_1 CHECK (activo IN (0, 1)),
    CONSTRAINT fk_punto_acopio_1 FOREIGN KEY (id_tipo_acopio) REFERENCES tipo_acopio (id_tipo_acopio) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_punto_acopio_2 FOREIGN KEY (id_punto_padre) REFERENCES punto_acopio (id_punto_acopio) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE categoria_material (
    id_categoria_material INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(80) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_categoria_material PRIMARY KEY (id_categoria_material),
    CONSTRAINT uq_categoria_material_1 UNIQUE (nombre),
    CONSTRAINT ck_categoria_material_1 CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE material (
    id_material INT NOT NULL AUTO_INCREMENT,
    id_categoria_material INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    puntos_kg DECIMAL(12,2) NOT NULL,
    precio_referencia_kg DECIMAL(12,2) NOT NULL,
    ficha_tecnica JSON NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_material PRIMARY KEY (id_material),
    CONSTRAINT uq_material_1 UNIQUE (id_categoria_material, nombre),
    CONSTRAINT ck_material_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_material_2 CHECK (puntos_kg >= 0),
    CONSTRAINT ck_material_3 CHECK (precio_referencia_kg >= 0),
    CONSTRAINT ck_material_4 CHECK (JSON_TYPE(ficha_tecnica) = 'OBJECT'),
    CONSTRAINT fk_material_1 FOREIGN KEY (id_categoria_material) REFERENCES categoria_material (id_categoria_material) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE campana (
    id_campana INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(120) NOT NULL,
    descripcion TEXT NOT NULL,
    fecha_hora_inicio DATETIME NOT NULL,
    fecha_hora_termino DATETIME NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_campana PRIMARY KEY (id_campana),
    CONSTRAINT ck_campana_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_campana_2 CHECK (fecha_hora_termino > fecha_hora_inicio)
) ENGINE=InnoDB;

CREATE TABLE entrega (
    id_entrega INT NOT NULL AUTO_INCREMENT,
    id_socio INT NOT NULL,
    id_monitor INT NOT NULL,
    id_punto_acopio INT NOT NULL,
    id_campana INT NULL,
    fecha_hora_entrega DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    peso_total_kg DECIMAL(16,3) NOT NULL DEFAULT 0,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_entrega PRIMARY KEY (id_entrega),
    CONSTRAINT ck_entrega_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_entrega_2 CHECK (peso_total_kg >= 0),
    CONSTRAINT fk_entrega_1 FOREIGN KEY (id_socio) REFERENCES socio (id_socio) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_entrega_2 FOREIGN KEY (id_monitor) REFERENCES monitor (id_monitor) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_entrega_3 FOREIGN KEY (id_punto_acopio) REFERENCES punto_acopio (id_punto_acopio) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_entrega_4 FOREIGN KEY (id_campana) REFERENCES campana (id_campana) ON DELETE RESTRICT ON UPDATE RESTRICT,
    INDEX ix_entrega_1 (id_socio, fecha_hora_entrega)
) ENGINE=InnoDB;

CREATE TABLE detalle_entrega (
    id_detalle_entrega INT NOT NULL AUTO_INCREMENT,
    id_entrega INT NOT NULL,
    id_material INT NOT NULL,
    peso_kg DECIMAL(12,3) NOT NULL,
    puntos_kg_aplicados DECIMAL(12,2) NOT NULL DEFAULT 0,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_detalle_entrega PRIMARY KEY (id_detalle_entrega),
    CONSTRAINT uq_detalle_entrega_1 UNIQUE (id_entrega, id_material),
    CONSTRAINT ck_detalle_entrega_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_detalle_entrega_2 CHECK (peso_kg > 0),
    CONSTRAINT ck_detalle_entrega_3 CHECK (puntos_kg_aplicados >= 0),
    CONSTRAINT fk_detalle_entrega_1 FOREIGN KEY (id_entrega) REFERENCES entrega (id_entrega) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_detalle_entrega_2 FOREIGN KEY (id_material) REFERENCES material (id_material) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE alerta_entrega (
    id_alerta_entrega INT NOT NULL AUTO_INCREMENT,
    id_entrega INT NOT NULL,
    fecha_alerta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    peso_detectado_kg DECIMAL(16,3) NOT NULL,
    peso_maximo_kg DECIMAL(16,3) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_alerta_entrega PRIMARY KEY (id_alerta_entrega),
    CONSTRAINT uq_alerta_entrega_1 UNIQUE (id_entrega),
    CONSTRAINT ck_alerta_entrega_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_alerta_entrega_2 CHECK (peso_detectado_kg > 50),
    CONSTRAINT ck_alerta_entrega_3 CHECK (peso_maximo_kg >= peso_detectado_kg),
    CONSTRAINT fk_alerta_entrega_1 FOREIGN KEY (id_entrega) REFERENCES entrega (id_entrega) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE planta_recicladora (
    id_planta_recicladora INT NOT NULL AUTO_INCREMENT,
    rut VARCHAR(12) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(250) NOT NULL,
    telefono VARCHAR(25) NULL,
    correo VARCHAR(150) NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_planta_recicladora PRIMARY KEY (id_planta_recicladora),
    CONSTRAINT uq_planta_recicladora_1 UNIQUE (rut),
    CONSTRAINT ck_planta_recicladora_1 CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE orden_despacho (
    id_orden_despacho INT NOT NULL AUTO_INCREMENT,
    id_planta_recicladora INT NOT NULL,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_retiro DATETIME NOT NULL,
    monto_total DECIMAL(20,2) NOT NULL DEFAULT 0,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_orden_despacho PRIMARY KEY (id_orden_despacho),
    CONSTRAINT ck_orden_despacho_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_orden_despacho_2 CHECK (monto_total >= 0),
    CONSTRAINT ck_orden_despacho_3 CHECK (fecha_retiro >= fecha_creacion),
    CONSTRAINT fk_orden_despacho_1 FOREIGN KEY (id_planta_recicladora) REFERENCES planta_recicladora (id_planta_recicladora) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE detalle_despacho (
    id_detalle_despacho INT NOT NULL AUTO_INCREMENT,
    id_orden_despacho INT NOT NULL,
    id_material INT NOT NULL,
    peso_kg DECIMAL(12,3) NOT NULL,
    precio_kg_aplicado DECIMAL(12,2) NOT NULL,
    activo TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT pk_detalle_despacho PRIMARY KEY (id_detalle_despacho),
    CONSTRAINT uq_detalle_despacho_1 UNIQUE (id_orden_despacho, id_material),
    CONSTRAINT ck_detalle_despacho_1 CHECK (activo IN (0, 1)),
    CONSTRAINT ck_detalle_despacho_2 CHECK (peso_kg > 0),
    CONSTRAINT ck_detalle_despacho_3 CHECK (precio_kg_aplicado >= 0),
    CONSTRAINT fk_detalle_despacho_1 FOREIGN KEY (id_orden_despacho) REFERENCES orden_despacho (id_orden_despacho) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_detalle_despacho_2 FOREIGN KEY (id_material) REFERENCES material (id_material) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;
-- Automatizaciones MySQL 8.0.18+ | ejecutar despues de 02_Estructura_MySQL.sql
USE ecobarrio_circular;
DELIMITER $$

-- RUT canonico: sin puntos, guion o espacios. Formato, no valida digito verificador.
CREATE TRIGGER bi_socio BEFORE INSERT ON socio FOR EACH ROW
BEGIN
    SET NEW.rut = UPPER(REPLACE(REPLACE(REPLACE(TRIM(NEW.rut),'.',''),'-',''),' ',''));
    IF NEW.rut NOT REGEXP '^[0-9]{7,8}[0-9K]$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Formato de RUT invalido';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM tipo_socio WHERE id_tipo_socio=NEW.id_tipo_socio AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tipo de socio no habilitado';
    END IF;
    SET NEW.saldo_puntos=0;
END$$
CREATE TRIGGER bu_socio BEFORE UPDATE ON socio FOR EACH ROW
BEGIN
    SET NEW.rut = UPPER(REPLACE(REPLACE(REPLACE(TRIM(NEW.rut),'.',''),'-',''),' ',''));
    IF NEW.rut NOT REGEXP '^[0-9]{7,8}[0-9K]$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Formato de RUT invalido';
    END IF;
    IF NEW.id_tipo_socio<>OLD.id_tipo_socio AND NOT EXISTS
       (SELECT 1 FROM tipo_socio WHERE id_tipo_socio=NEW.id_tipo_socio AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tipo de socio no habilitado';
    END IF;
END$$

-- Jerarquia de tres niveles. CENTRAL es el unico codigo permitido para la raiz.
-- UNIQUE(codigo) impide una segunda sede, aun con inserciones concurrentes.
CREATE PROCEDURE sp_validar_acopio(IN p_tipo INT, IN p_padre INT, IN p_codigo VARCHAR(30), IN p_activo TINYINT)
BEGIN
    DECLARE v_tipo VARCHAR(15) DEFAULT NULL;
    DECLARE v_padre_tipo VARCHAR(15) DEFAULT NULL;
    DECLARE v_padre_activo TINYINT DEFAULT 0;
    SELECT MAX(codigo) INTO v_tipo FROM tipo_acopio WHERE id_tipo_acopio=p_tipo AND activo=1;
    IF v_tipo IS NULL OR v_tipo NOT IN ('CENTRAL','ZONAL','BARRIAL') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tipo de acopio no valido';
    END IF;
    IF v_tipo='CENTRAL' THEN
        IF p_padre IS NOT NULL OR p_codigo<>'CENTRAL' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sede central sin padre y con codigo CENTRAL';
        END IF;
    ELSE
        IF p_padre IS NULL OR p_codigo='CENTRAL' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Nodo no central requiere padre y codigo propio';
        END IF;
        SELECT MAX(t.codigo), COALESCE(MAX(p.activo),0) INTO v_padre_tipo,v_padre_activo
          FROM punto_acopio p JOIN tipo_acopio t ON p.id_tipo_acopio=t.id_tipo_acopio
         WHERE p.id_punto_acopio=p_padre;
        IF v_padre_tipo IS NULL OR (v_tipo='ZONAL' AND v_padre_tipo<>'CENTRAL') OR
           (v_tipo='BARRIAL' AND v_padre_tipo<>'ZONAL') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Relacion jerarquica invalida';
        END IF;
        IF p_activo=1 AND v_padre_activo<>1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El centro superior debe estar activo';
        END IF;
    END IF;
END$$
CREATE TRIGGER bu_tipo_acopio BEFORE UPDATE ON tipo_acopio FOR EACH ROW
BEGIN
    IF NEW.codigo<>OLD.codigo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No modificar codigos de niveles jerarquicos';
    END IF;
    IF NEW.activo=0 AND OLD.activo=1 AND EXISTS
       (SELECT 1 FROM punto_acopio WHERE id_tipo_acopio=OLD.id_tipo_acopio AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Existen nodos activos de este tipo';
    END IF;
END$$
CREATE TRIGGER bi_punto_acopio BEFORE INSERT ON punto_acopio FOR EACH ROW
BEGIN
    CALL sp_validar_acopio(NEW.id_tipo_acopio,NEW.id_punto_padre,NEW.codigo,NEW.activo);
END$$
CREATE TRIGGER bu_punto_acopio BEFORE UPDATE ON punto_acopio FOR EACH ROW
BEGIN
    -- No se reescribe la jerarquia historica en este alcance.
    IF NEW.id_tipo_acopio<>OLD.id_tipo_acopio OR NOT (NEW.id_punto_padre <=> OLD.id_punto_padre) OR NEW.codigo<>OLD.codigo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tipo, padre y codigo del nodo son inmutables';
    END IF;
    IF NEW.activo=1 AND OLD.activo=0 THEN
        CALL sp_validar_acopio(NEW.id_tipo_acopio,NEW.id_punto_padre,NEW.codigo,NEW.activo);
    END IF;
    IF NEW.activo=0 AND OLD.activo=1 AND EXISTS
       (SELECT 1 FROM punto_acopio WHERE id_punto_padre=OLD.id_punto_acopio AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Desactive los centros hijos primero';
    END IF;
END$$

-- Identificacion operativa: toda cuenta que recibe monitor_terreno debe estar
-- registrada en monitor.usuario_bd. Los administradores usan cuentas separadas.
CREATE PROCEDURE sp_validar_monitor_sesion(IN p_monitor INT)
BEGIN
    DECLARE v_id INT DEFAULT NULL;
    DECLARE v_activo TINYINT DEFAULT NULL;
    SELECT MAX(id_monitor),MAX(activo) INTO v_id,v_activo
      FROM monitor WHERE usuario_bd=SUBSTRING_INDEX(USER(),'@',1);
    IF v_id IS NOT NULL AND (v_id<>p_monitor OR v_activo<>1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Monitor de sesion no autorizado para este registro';
    END IF;
END$$

-- Validar cabecera de entrega. Las campañas no son obligatorias.
CREATE TRIGGER bi_entrega BEFORE INSERT ON entrega FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM socio WHERE id_socio=NEW.id_socio AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Socio inexistente o inactivo';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM monitor WHERE id_monitor=NEW.id_monitor AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Monitor inexistente o inactivo';
    END IF;
    CALL sp_validar_monitor_sesion(NEW.id_monitor);
    IF NOT EXISTS (SELECT 1 FROM punto_acopio p JOIN tipo_acopio t USING(id_tipo_acopio)
                   WHERE p.id_punto_acopio=NEW.id_punto_acopio AND p.activo=1 AND t.activo=1 AND t.codigo='BARRIAL') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La entrega exige un punto limpio barrial activo';
    END IF;
    IF NEW.id_campana IS NOT NULL AND NOT EXISTS
       (SELECT 1 FROM campana WHERE id_campana=NEW.id_campana AND activo=1
        AND NEW.fecha_hora_entrega BETWEEN fecha_hora_inicio AND fecha_hora_termino) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Campana no habilitada o fuera de vigencia';
    END IF;
    IF NEW.activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La nueva entrega debe nacer activa'; END IF;
    SET NEW.peso_total_kg=0;
END$$
CREATE TRIGGER bu_entrega BEFORE UPDATE ON entrega FOR EACH ROW
BEGIN
    -- Cabecera historica inmutable. Las correcciones de peso se hacen en detalles.
    IF NEW.id_socio<>OLD.id_socio OR NEW.id_monitor<>OLD.id_monitor OR
       NEW.id_punto_acopio<>OLD.id_punto_acopio OR NOT (NEW.id_campana <=> OLD.id_campana) OR
       NEW.fecha_hora_entrega<>OLD.fecha_hora_entrega THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Anule y registre de nuevo para corregir datos de cabecera';
    END IF;
    IF NEW.activo=0 AND NEW.peso_total_kg<>0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Desactive primero los detalles de la entrega';
    END IF;
END$$

-- Acumula diferencias de kg y puntos en la misma transaccion del detalle.
-- La fila de entrega se bloquea con UPDATE: no se pierde una suma concurrente.
-- Alerta unica por entrega: conserva primer peso detectado y maximo historico.
CREATE PROCEDURE sp_aplicar_delta_entrega(IN p_entrega INT, IN p_kg DECIMAL(16,3), IN p_puntos DECIMAL(20,5))
BEGIN
    DECLARE v_socio INT;
    DECLARE v_total DECIMAL(16,3);
    UPDATE entrega SET peso_total_kg=peso_total_kg+p_kg WHERE id_entrega=p_entrega;
    SELECT id_socio,peso_total_kg INTO v_socio,v_total FROM entrega WHERE id_entrega=p_entrega;
    UPDATE socio SET saldo_puntos=saldo_puntos+p_puntos WHERE id_socio=v_socio;
    IF v_total>50 THEN
        INSERT INTO alerta_entrega(id_entrega,peso_detectado_kg,peso_maximo_kg)
        VALUES(p_entrega,v_total,v_total)
        ON DUPLICATE KEY UPDATE peso_maximo_kg=GREATEST(peso_maximo_kg,v_total), activo=1;
    ELSE
        UPDATE alerta_entrega SET activo=0 WHERE id_entrega=p_entrega AND activo=1;
    END IF;
END$$
CREATE TRIGGER bi_detalle_entrega BEFORE INSERT ON detalle_entrega FOR EACH ROW
BEGIN
    DECLARE v_activo TINYINT DEFAULT NULL;
    DECLARE v_monitor INT DEFAULT NULL;
    DECLARE v_tasa DECIMAL(12,2) DEFAULT NULL;
    SELECT activo,id_monitor INTO v_activo,v_monitor FROM entrega WHERE id_entrega=NEW.id_entrega FOR UPDATE;
    IF v_activo IS NULL OR v_activo<>1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Entrega no habilitada';
    END IF;
    CALL sp_validar_monitor_sesion(v_monitor);
    SELECT MAX(m.puntos_kg) INTO v_tasa FROM material m JOIN categoria_material c USING(id_categoria_material)
     WHERE m.id_material=NEW.id_material AND m.activo=1 AND c.activo=1;
    IF v_tasa IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Material no habilitado'; END IF;
    IF NEW.activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Detalle nuevo debe nacer activo'; END IF;
    SET NEW.puntos_kg_aplicados=v_tasa;
END$$
CREATE TRIGGER ai_detalle_entrega AFTER INSERT ON detalle_entrega FOR EACH ROW
BEGIN
    CALL sp_aplicar_delta_entrega(NEW.id_entrega,NEW.peso_kg,NEW.peso_kg*NEW.puntos_kg_aplicados);
END$$
CREATE TRIGGER bu_detalle_entrega BEFORE UPDATE ON detalle_entrega FOR EACH ROW
BEGIN
    DECLARE v_activo TINYINT DEFAULT NULL;
    IF NEW.id_entrega<>OLD.id_entrega OR NEW.id_material<>OLD.id_material OR NEW.puntos_kg_aplicados<>OLD.puntos_kg_aplicados THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Entrega, material y tasa historica son inmutables';
    END IF;
    SELECT activo INTO v_activo FROM entrega WHERE id_entrega=NEW.id_entrega FOR UPDATE;
    IF NEW.activo=1 AND v_activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Reactive primero la cabecera'; END IF;
END$$
CREATE TRIGGER au_detalle_entrega AFTER UPDATE ON detalle_entrega FOR EACH ROW
BEGIN
    CALL sp_aplicar_delta_entrega(NEW.id_entrega,
        NEW.peso_kg*NEW.activo-OLD.peso_kg*OLD.activo,
        NEW.peso_kg*NEW.puntos_kg_aplicados*NEW.activo-OLD.peso_kg*OLD.puntos_kg_aplicados*OLD.activo);
END$$
CREATE TRIGGER bd_detalle_entrega BEFORE DELETE ON detalle_entrega FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Use borrado logico en detalle de entrega'; END$$
CREATE TRIGGER bd_entrega BEFORE DELETE ON entrega FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Use borrado logico en entrega'; END$$
CREATE TRIGGER bd_alerta_entrega BEFORE DELETE ON alerta_entrega FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Conserve la evidencia de auditoria'; END$$

-- Operaciones administrativas atomicas. Ejecutar fuera de otra transaccion.
CREATE PROCEDURE sp_anular_entrega(IN p_entrega INT)
BEGIN
    DECLARE v_id INT DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    SELECT id_entrega INTO v_id FROM entrega WHERE id_entrega=p_entrega FOR UPDATE;
    IF v_id IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Entrega no existe'; END IF;
    UPDATE detalle_entrega SET activo=0 WHERE id_entrega=p_entrega AND activo=1;
    UPDATE entrega SET activo=0 WHERE id_entrega=p_entrega;
    COMMIT;
END$$

-- Despachos: precio aplicado es independiente del precio de referencia futuro.
-- El administrador indica expresamente el precio acordado (puede coincidir con el de referencia).
CREATE TRIGGER bi_orden_despacho BEFORE INSERT ON orden_despacho FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM planta_recicladora WHERE id_planta_recicladora=NEW.id_planta_recicladora AND activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Planta recicladora no habilitada';
    END IF;
    IF NEW.activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden nueva debe nacer activa'; END IF;
    SET NEW.monto_total=0;
END$$
CREATE TRIGGER bu_orden_despacho BEFORE UPDATE ON orden_despacho FOR EACH ROW
BEGIN
    IF NEW.id_planta_recicladora<>OLD.id_planta_recicladora OR NEW.fecha_creacion<>OLD.fecha_creacion THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Planta y fecha de creacion son inmutables';
    END IF;
    IF NEW.activo=0 AND OLD.activo=1 THEN
        IF EXISTS (SELECT 1 FROM detalle_despacho WHERE id_orden_despacho=OLD.id_orden_despacho AND activo=1) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Desactive primero los detalles de despacho';
        END IF;
    END IF;
END$$
CREATE TRIGGER bi_detalle_despacho BEFORE INSERT ON detalle_despacho FOR EACH ROW
BEGIN
    DECLARE v_activo TINYINT DEFAULT NULL;
    SELECT activo INTO v_activo FROM orden_despacho WHERE id_orden_despacho=NEW.id_orden_despacho FOR UPDATE;
    IF v_activo IS NULL OR v_activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden no habilitada'; END IF;
    IF NOT EXISTS (SELECT 1 FROM material m JOIN categoria_material c USING(id_categoria_material)
                   WHERE m.id_material=NEW.id_material AND m.activo=1 AND c.activo=1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Material no habilitado';
    END IF;
    IF NEW.activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Detalle nuevo debe nacer activo'; END IF;
END$$
CREATE TRIGGER ai_detalle_despacho AFTER INSERT ON detalle_despacho FOR EACH ROW
BEGIN
    UPDATE orden_despacho SET monto_total=monto_total+ROUND(NEW.peso_kg*NEW.precio_kg_aplicado,2)
     WHERE id_orden_despacho=NEW.id_orden_despacho;
END$$
CREATE TRIGGER bu_detalle_despacho BEFORE UPDATE ON detalle_despacho FOR EACH ROW
BEGIN
    DECLARE v_activo TINYINT DEFAULT NULL;
    IF NEW.id_orden_despacho<>OLD.id_orden_despacho OR NEW.id_material<>OLD.id_material OR NEW.precio_kg_aplicado<>OLD.precio_kg_aplicado THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden, material y precio aplicado son inmutables';
    END IF;
    SELECT activo INTO v_activo FROM orden_despacho WHERE id_orden_despacho=NEW.id_orden_despacho FOR UPDATE;
    IF NEW.activo=1 AND v_activo<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Reactive primero la orden'; END IF;
END$$
CREATE TRIGGER au_detalle_despacho AFTER UPDATE ON detalle_despacho FOR EACH ROW
BEGIN
    UPDATE orden_despacho SET monto_total=monto_total+
        ROUND(NEW.peso_kg*NEW.precio_kg_aplicado,2)*NEW.activo-ROUND(OLD.peso_kg*OLD.precio_kg_aplicado,2)*OLD.activo
     WHERE id_orden_despacho=NEW.id_orden_despacho;
END$$
CREATE TRIGGER bd_detalle_despacho BEFORE DELETE ON detalle_despacho FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Use borrado logico en detalle de despacho'; END$$
CREATE TRIGGER bd_orden_despacho BEFORE DELETE ON orden_despacho FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Use borrado logico en orden de despacho'; END$$
CREATE PROCEDURE sp_anular_despacho(IN p_orden INT)
BEGIN
    DECLARE v_id INT DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    SELECT id_orden_despacho INTO v_id FROM orden_despacho WHERE id_orden_despacho=p_orden FOR UPDATE;
    IF v_id IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden no existe'; END IF;
    UPDATE detalle_despacho SET activo=0 WHERE id_orden_despacho=p_orden AND activo=1;
    UPDATE orden_despacho SET activo=0 WHERE id_orden_despacho=p_orden;
    COMMIT;
END$$
DELIMITER ;
-- Datos FICTICIOS. Ejecutar una vez sobre esquema nuevo, despues de triggers.
-- Tres o mas filas por tabla (incluidas 3 alertas generadas automaticamente).
USE ecobarrio_circular;
START TRANSACTION;
INSERT INTO tipo_socio(nombre) VALUES ('Vecino'),('Comercio'),('Junta de vecinos');
INSERT INTO socio(id_tipo_socio,rut,nombre,telefono,correo,direccion) VALUES
(1,'12.345.678-5','Pedro Ejemplo','+56 9 0000 0001','pedro@example.com','Direccion ficticia A'),
(2,'76.123.456-0','Comercio Ejemplo','+56 9 0000 0002','comercio@example.com','Direccion ficticia B'),
(3,'65.123.456-7','Junta Vecinal Ejemplo','+56 9 0000 0003','junta@example.com','Direccion ficticia C'),
(1,'11.111.111-1','Ana Ejemplo','+56 9 0000 0004','ana@example.com','Direccion ficticia D');
INSERT INTO monitor(nombre,usuario_bd) VALUES
('Monitor Sur','monitor_demo'),('Monitor Norte','monitor_norte'),('Monitor Centro','monitor_centro');
INSERT INTO tipo_acopio(codigo,nombre) VALUES ('CENTRAL','Sede central'),('ZONAL','Centro zonal'),('BARRIAL','Punto limpio barrial');
INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES
(1,NULL,'CENTRAL','Sede Central','Direccion ficticia central');
INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES
(2,1,'Z-SUR','Centro Zonal Sur','Direccion ficticia sur'),(2,1,'Z-NORTE','Centro Zonal Norte','Direccion ficticia norte');
INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES
(3,2,'PL-S1','Punto Limpio Sur 1','Direccion ficticia S1'),
(3,2,'PL-S2','Punto Limpio Sur 2','Direccion ficticia S2'),
(3,3,'PL-N1','Punto Limpio Norte 1','Direccion ficticia N1');
INSERT INTO categoria_material(nombre) VALUES ('Plasticos'),('Vidrios'),('Metales'),('Cartones'),('Electronicos menores');
INSERT INTO material(id_categoria_material,nombre,puntos_kg,precio_referencia_kg,ficha_tecnica) VALUES
(1,'PET',5,300,JSON_OBJECT('polimero','PET','limpieza','alta','retirar_etiquetas',TRUE)),
(2,'Vidrio transparente',2,100,JSON_OBJECT('color','transparente','sin_ceramica',TRUE)),
(3,'Aluminio',8,900,JSON_OBJECT('aleacion','aluminio','sin_contaminantes',TRUE)),
(4,'Carton corrugado',3,150,JSON_OBJECT('seco',TRUE,'sin_grasa',TRUE)),
(5,'Electronicos menores',10,450,JSON_OBJECT('bateria','retirada','componentes_peligrosos','revisar','voltaje',12));
INSERT INTO campana(nombre,descripcion,fecha_hora_inicio,fecha_hora_termino,activo) VALUES
('Recuperacion postemporal','Recoleccion extraordinaria de residuos recuperables','2026-12-01 08:00:00','2026-12-07 18:00:00',1),
('Apoyo sanitario','Recoleccion de materiales permitidos no contaminados','2026-12-08 08:00:00','2026-12-10 18:00:00',1),
('Limpieza comunitaria anterior','Campana historica de ejemplo','2026-11-01 08:00:00','2026-11-05 18:00:00',0);
INSERT INTO planta_recicladora(rut,nombre,direccion,telefono,correo) VALUES
('76111222K','Planta A Ejemplo','Direccion ficticia planta A',NULL,'planta.a@example.com'),
('762223330','Planta B Ejemplo','Direccion ficticia planta B',NULL,'planta.b@example.com'),
('763334441','Planta C Ejemplo','Direccion ficticia planta C',NULL,'planta.c@example.com');
-- Cada cabecera y sus detalles forman una operacion. ID se genera automaticamente.
-- Entrega 1 = 45 kg, entrega 2 = 10 kg, ambas el mismo dia en puntos distintos.
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,fecha_hora_entrega) VALUES (1,1,4,'2026-12-03 09:00:00');
SET @e1=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e1,1,45);
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,fecha_hora_entrega) VALUES (1,2,6,'2026-12-03 16:00:00');
SET @e2=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e2,4,10);
-- Entrega 3 = 30 + 25 = 55 kg: alerta aunque cada linea sea menor a 50.
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,id_campana,fecha_hora_entrega) VALUES (2,1,4,1,'2026-12-03 10:00:00');
SET @e3=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e3,1,30),(@e3,4,25);
-- Entrega 4 = 70 kg: alerta. El siguiente detalle sube maximo a 75 kg sin duplicar alerta.
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,id_campana,fecha_hora_entrega) VALUES (3,2,6,1,'2026-12-03 11:00:00');
SET @e4=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e4,2,70),(@e4,5,5);
-- Entrega 5 = 50 kg exactos: sin alerta.
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,fecha_hora_entrega) VALUES (1,3,5,'2026-12-04 09:30:00');
SET @e5=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e5,3,50);
-- Entrega 6 = 60 kg: tercera alerta.
INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,fecha_hora_entrega) VALUES (2,3,5,'2026-12-04 10:00:00');
SET @e6=LAST_INSERT_ID();
INSERT INTO detalle_entrega(id_entrega,id_material,peso_kg) VALUES (@e6,3,60);
-- Ventas ficticias. NO constituyen una validacion de stock ni de consolidacion fisica.
INSERT INTO orden_despacho(id_planta_recicladora,fecha_creacion,fecha_retiro) VALUES (1,'2026-12-05 09:00:00','2026-12-06 10:00:00');
SET @o1=LAST_INSERT_ID();
INSERT INTO detalle_despacho(id_orden_despacho,id_material,peso_kg,precio_kg_aplicado) VALUES (@o1,1,60,300),(@o1,4,20,150);
INSERT INTO orden_despacho(id_planta_recicladora,fecha_creacion,fecha_retiro) VALUES (2,'2026-12-05 09:15:00','2026-12-06 11:00:00');
SET @o2=LAST_INSERT_ID();
INSERT INTO detalle_despacho(id_orden_despacho,id_material,peso_kg,precio_kg_aplicado) VALUES (@o2,2,50,100),(@o2,3,40,900);
INSERT INTO orden_despacho(id_planta_recicladora,fecha_creacion,fecha_retiro) VALUES (3,'2026-12-05 09:30:00','2026-12-07 11:00:00');
SET @o3=LAST_INSERT_ID();
INSERT INTO detalle_despacho(id_orden_despacho,id_material,peso_kg,precio_kg_aplicado) VALUES (@o3,5,5,450),(@o3,3,25,850);
COMMIT;
-- Requiere una cuenta administradora del servidor con permisos para crear roles.
-- Roles de base de datos, NO son tablas ni login de socios.
USE ecobarrio_circular;
CREATE SQL SECURITY DEFINER VIEW vw_socios_identificacion AS
SELECT id_socio,rut,nombre FROM socio WHERE activo=1;
CREATE SQL SECURITY DEFINER VIEW vw_monitor_sesion AS
SELECT id_monitor,nombre FROM monitor WHERE activo=1 AND usuario_bd=SUBSTRING_INDEX(USER(),'@',1);
CREATE ROLE IF NOT EXISTS 'administrador_cooperativa','monitor_terreno';
GRANT ALL PRIVILEGES ON ecobarrio_circular.* TO 'administrador_cooperativa';
GRANT SELECT ON ecobarrio_circular.tipo_socio TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.tipo_acopio TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.punto_acopio TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.categoria_material TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.material TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.campana TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.vw_socios_identificacion TO 'monitor_terreno';
GRANT SELECT ON ecobarrio_circular.vw_monitor_sesion TO 'monitor_terreno';
GRANT INSERT (id_socio,id_monitor,id_punto_acopio,id_campana,fecha_hora_entrega)
    ON ecobarrio_circular.entrega TO 'monitor_terreno';
GRANT INSERT (id_entrega,id_material,peso_kg)
    ON ecobarrio_circular.detalle_entrega TO 'monitor_terreno';
SHOW GRANTS FOR 'administrador_cooperativa';
SHOW GRANTS FOR 'monitor_terreno';
-- Ejemplo de REVOKE (comentado; ejecutar solo para retirar un permiso concedido):
-- REVOKE SELECT ON ecobarrio_circular.material FROM 'monitor_terreno';
-- Manual de consultas | Ejecutar tras datos de prueba.
USE ecobarrio_circular;
-- Q01. CTE recursiva: jerarquia completa, incluido historial de nodos inactivos.
WITH RECURSIVE red AS (
    SELECT p.id_punto_acopio,p.id_punto_padre,p.codigo,p.nombre,p.activo,1 AS nivel,
           CAST(p.nombre AS CHAR(600)) AS ruta
    FROM punto_acopio p WHERE p.id_punto_padre IS NULL
    UNION ALL
    SELECT h.id_punto_acopio,h.id_punto_padre,h.codigo,h.nombre,h.activo,r.nivel+1,
           CONCAT(r.ruta,' > ',h.nombre)
    FROM punto_acopio h JOIN red r ON h.id_punto_padre=r.id_punto_acopio
)
SELECT r.nivel,r.codigo,r.ruta,r.activo,t.nombre AS tipo
FROM red r JOIN punto_acopio p USING(id_punto_acopio)
JOIN tipo_acopio t USING(id_tipo_acopio) ORDER BY r.ruta;
-- Q02. JSON: extraer caracteristicas flexibles de materiales.
SELECT nombre, JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica,'$.polimero')) AS polimero,
       JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica,'$.bateria')) AS bateria,
       JSON_EXTRACT(ficha_tecnica,'$.voltaje') AS voltaje,ficha_tecnica
FROM material WHERE activo=1;
-- Q03. INNER JOIN: detalle de recepciones validas y puntos historicos.
SELECT e.id_entrega,e.fecha_hora_entrega,s.nombre AS socio, p.nombre AS punto_limpio,
       mo.nombre AS monitor,m.nombre AS material,d.peso_kg,d.puntos_kg_aplicados,
       d.peso_kg*d.puntos_kg_aplicados AS puntos_generados
FROM entrega e JOIN socio s USING(id_socio) JOIN monitor mo USING(id_monitor)
JOIN punto_acopio p USING(id_punto_acopio) JOIN detalle_entrega d USING(id_entrega)
JOIN material m USING(id_material)
WHERE e.activo=1 AND d.activo=1 ORDER BY e.id_entrega,d.id_detalle_entrega;
-- Q04. LEFT JOIN: socios sin entregas incluidos; no filtrar el lado derecho en WHERE.
SELECT s.id_socio,s.nombre,COUNT(e.id_entrega) AS entregas,
       COALESCE(SUM(e.peso_total_kg),0) AS kilos,s.saldo_puntos
FROM socio s LEFT JOIN entrega e ON e.id_socio=s.id_socio AND e.activo=1 AND e.peso_total_kg>0
GROUP BY s.id_socio,s.nombre,s.saldo_puntos ORDER BY s.id_socio;
-- Q05. Reporte obligatorio: alerta automatica, estado actual y evidencia historica.
SELECT a.id_alerta_entrega,e.id_entrega,s.nombre,e.fecha_hora_entrega,
       a.fecha_alerta,a.peso_detectado_kg,a.peso_maximo_kg,e.peso_total_kg AS peso_actual,a.activo AS alerta_vigente
FROM alerta_entrega a JOIN entrega e USING(id_entrega) JOIN socio s USING(id_socio)
ORDER BY a.id_alerta_entrega;
-- Q06. Reporte complementario diario en toda la red: no bloquea ni sanciona.
SELECT s.id_socio,s.nombre,DATE(e.fecha_hora_entrega) AS dia,COUNT(*) AS entregas,
       COUNT(DISTINCT e.id_punto_acopio) AS puntos_visitados,SUM(e.peso_total_kg) AS total_kg
FROM entrega e JOIN socio s USING(id_socio)
WHERE e.activo=1 AND e.peso_total_kg>0
GROUP BY s.id_socio,s.nombre,DATE(e.fecha_hora_entrega)
HAVING SUM(e.peso_total_kg)>50 ORDER BY dia,s.id_socio;
-- Q07. Impacto: kilogramos recibidos por categoria; no afirmar kg valorizados.
SELECT c.nombre AS categoria,COUNT(DISTINCT e.id_entrega) AS entregas,
       SUM(d.peso_kg) AS kg_recibidos,AVG(d.peso_kg) AS media_kg_por_detalle,
       MAX(d.peso_kg) AS max_kg_por_detalle,MIN(d.peso_kg) AS min_kg_por_detalle
FROM detalle_entrega d JOIN entrega e USING(id_entrega) JOIN material m USING(id_material)
JOIN categoria_material c USING(id_categoria_material)
WHERE d.activo=1 AND e.activo=1 GROUP BY c.id_categoria_material,c.nombre ORDER BY kg_recibidos DESC;
-- Q08. Ventas: montos por planta, sin repetir el total de una orden al unir detalles.
SELECT p.id_planta_recicladora,p.nombre,COUNT(o.id_orden_despacho) AS ordenes,
       COALESCE(SUM(o.monto_total),0) AS ingresos_registrados
FROM planta_recicladora p LEFT JOIN orden_despacho o ON o.id_planta_recicladora=p.id_planta_recicladora AND o.activo=1
GROUP BY p.id_planta_recicladora,p.nombre ORDER BY ingresos_registrados DESC;
-- Q09. Detalle de ventas y precio historico aplicado.
SELECT o.id_orden_despacho,p.nombre AS planta,o.fecha_retiro,m.nombre AS material,d.peso_kg,
       d.precio_kg_aplicado,ROUND(d.peso_kg*d.precio_kg_aplicado,2) AS subtotal
FROM orden_despacho o JOIN planta_recicladora p USING(id_planta_recicladora)
JOIN detalle_despacho d USING(id_orden_despacho) JOIN material m USING(id_material)
WHERE o.activo=1 AND d.activo=1 ORDER BY o.id_orden_despacho,d.id_detalle_despacho;
-- Q10. Campanas: participantes y kilos, incluso campanas sin aportes.
SELECT c.id_campana,c.nombre,c.activo,COUNT(e.id_entrega) AS entregas,
       COUNT(DISTINCT e.id_socio) AS socios,COUNT(DISTINCT e.id_punto_acopio) AS puntos,
       COALESCE(SUM(e.peso_total_kg),0) AS kg_recibidos
FROM campana c LEFT JOIN entrega e ON e.id_campana=c.id_campana AND e.activo=1 AND e.peso_total_kg>0
GROUP BY c.id_campana,c.nombre,c.activo ORDER BY c.id_campana;
-- Q11. Conciliacion de puntos. Diferencia esperada 0 para todos los socios.
SELECT s.id_socio,s.nombre,s.saldo_puntos,COALESCE(x.calculado,0) AS puntos_por_detalles,
       s.saldo_puntos-COALESCE(x.calculado,0) AS diferencia
FROM socio s LEFT JOIN (
    SELECT e.id_socio,SUM(d.peso_kg*d.puntos_kg_aplicados) AS calculado
    FROM entrega e JOIN detalle_entrega d USING(id_entrega)
    WHERE e.activo=1 AND d.activo=1 GROUP BY e.id_socio
) x ON x.id_socio=s.id_socio ORDER BY s.id_socio;
-- Q12. Conciliacion de peso: deben aparecer cero filas.
SELECT e.id_entrega,e.peso_total_kg,COALESCE(SUM(CASE WHEN d.activo=1 THEN d.peso_kg ELSE 0 END),0) AS calculado
FROM entrega e LEFT JOIN detalle_entrega d USING(id_entrega)
GROUP BY e.id_entrega,e.peso_total_kg HAVING e.peso_total_kg<>calculado;
-- Q13. Conciliacion de monto: deben aparecer cero filas.
SELECT o.id_orden_despacho,o.monto_total,COALESCE(SUM(CASE WHEN d.activo=1 THEN ROUND(d.peso_kg*d.precio_kg_aplicado,2) ELSE 0 END),0) AS calculado
FROM orden_despacho o LEFT JOIN detalle_despacho d USING(id_orden_despacho)
GROUP BY o.id_orden_despacho,o.monto_total HAVING o.monto_total<>calculado;
