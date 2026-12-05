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
