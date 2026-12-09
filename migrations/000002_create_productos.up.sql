-- Fase 2: productos y catálogo comercial.
-- Requiere categorias, unidades_medida, impuestos y proveedores de la Fase 1.

CREATE TABLE productos (
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categoria_id      BIGINT NOT NULL,
    unidad_medida_id  BIGINT NOT NULL,
    impuesto_id       BIGINT NOT NULL,
    sku               VARCHAR(40) NOT NULL UNIQUE,
    nombre            VARCHAR(150) NOT NULL,
    precio_costo      NUMERIC(14, 4) NOT NULL,
    precio_venta      NUMERIC(14, 2) NOT NULL,
    maneja_lote       BOOLEAN NOT NULL,
    activo            BOOLEAN NOT NULL,
    creado_en         TIMESTAMPTZ NOT NULL,
    actualizado_en    TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (categoria_id) REFERENCES categorias (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_productos_unidad_medida
        FOREIGN KEY (unidad_medida_id) REFERENCES unidades_medida (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_productos_impuesto
        FOREIGN KEY (impuesto_id) REFERENCES impuestos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_productos_precio_costo
        CHECK (precio_costo >= 0),
    CONSTRAINT ck_productos_precio_venta
        CHECK (precio_venta >= 0)
);

CREATE TABLE producto_codigos (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id     BIGINT NOT NULL,
    codigo_barras   VARCHAR(60) NOT NULL UNIQUE,
    tipo            VARCHAR(20) NOT NULL,
    factor_unidades NUMERIC(14, 3) NOT NULL DEFAULT 1,
    principal       BOOLEAN NOT NULL,
    CONSTRAINT fk_producto_codigos_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_producto_codigos_tipo
        CHECK (tipo IN ('UNIDAD', 'CAJA', 'PROVEEDOR')),
    CONSTRAINT ck_producto_codigos_factor_unidades
        CHECK (factor_unidades > 0)
);

CREATE UNIQUE INDEX uq_producto_codigos_principal
    ON producto_codigos (producto_id)
    WHERE principal = TRUE;

CREATE TABLE producto_proveedores (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id            BIGINT NOT NULL,
    proveedor_id           BIGINT NOT NULL,
    codigo_proveedor       VARCHAR(80),
    costo_compra           NUMERIC(14, 4) NOT NULL,
    proveedor_principal    BOOLEAN NOT NULL,
    plazo_entrega_dias     INTEGER NOT NULL,
    cantidad_minima_pedido NUMERIC(14, 3) NOT NULL,
    activo                 BOOLEAN NOT NULL,
    CONSTRAINT fk_producto_proveedores_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_producto_proveedores_proveedor
        FOREIGN KEY (proveedor_id) REFERENCES proveedores (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_producto_proveedores_producto_proveedor
        UNIQUE (producto_id, proveedor_id),
    CONSTRAINT ck_producto_proveedores_costo_compra
        CHECK (costo_compra >= 0),
    CONSTRAINT ck_producto_proveedores_plazo_entrega
        CHECK (plazo_entrega_dias >= 0),
    CONSTRAINT ck_producto_proveedores_cantidad_minima
        CHECK (cantidad_minima_pedido > 0)
);

CREATE UNIQUE INDEX uq_producto_proveedores_principal
    ON producto_proveedores (producto_id)
    WHERE proveedor_principal = TRUE;

CREATE INDEX idx_productos_categoria_id ON productos (categoria_id);
CREATE INDEX idx_productos_unidad_medida_id ON productos (unidad_medida_id);
CREATE INDEX idx_productos_impuesto_id ON productos (impuesto_id);
CREATE INDEX idx_producto_codigos_producto_id ON producto_codigos (producto_id);
CREATE INDEX idx_producto_proveedores_proveedor_id ON producto_proveedores (proveedor_id);
