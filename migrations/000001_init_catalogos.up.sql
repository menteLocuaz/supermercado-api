-- Fase 1: catálogos y usuarios base.
-- El orden de creación respeta las dependencias de las llaves foráneas.

CREATE TABLE roles (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(200),
    activo      BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE usuarios (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rol_id         BIGINT NOT NULL,
    nombre         VARCHAR(120) NOT NULL,
    usuario        VARCHAR(60) NOT NULL UNIQUE,
    password_hash  TEXT NOT NULL,
    activo         BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    actualizado_en TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_usuarios_rol
        FOREIGN KEY (rol_id) REFERENCES roles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE categorias (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    activo      BOOLEAN NOT NULL
);

CREATE TABLE unidades_medida (
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo            VARCHAR(10) NOT NULL UNIQUE,
    nombre            VARCHAR(50) NOT NULL,
    permite_decimales BOOLEAN NOT NULL
);

CREATE TABLE impuestos (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo     VARCHAR(20) NOT NULL UNIQUE,
    nombre     VARCHAR(80) NOT NULL,
    porcentaje NUMERIC(7, 4) NOT NULL,
    activo     BOOLEAN NOT NULL,
    CONSTRAINT ck_impuestos_porcentaje
        CHECK (porcentaje BETWEEN 0 AND 100)
);

CREATE TABLE clientes (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tipo_documento   VARCHAR(10) NOT NULL,
    numero_documento VARCHAR(30) NOT NULL UNIQUE,
    nombres          VARCHAR(100) NOT NULL,
    telefono         VARCHAR(25),
    email            VARCHAR(120),
    activo           BOOLEAN NOT NULL,
    creado_en        TIMESTAMPTZ NOT NULL
);

CREATE TABLE proveedores (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_documento VARCHAR(30) NOT NULL UNIQUE,
    razon_social     VARCHAR(150) NOT NULL,
    telefono         VARCHAR(25),
    email            VARCHAR(100),
    activo           BOOLEAN NOT NULL,
    creado_en        TIMESTAMPTZ NOT NULL
);

CREATE TABLE almacenes (
    id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(120) NOT NULL,
    activo BOOLEAN NOT NULL
);

CREATE INDEX idx_usuarios_rol_id ON usuarios (rol_id);
