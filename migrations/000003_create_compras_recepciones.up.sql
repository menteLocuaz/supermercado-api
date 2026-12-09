-- Fase 3: compras y recepciones.
-- El producto de una recepción se deduce de orden_compra_detalle_id.

CREATE TABLE ordenes_compra (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    proveedor_id           BIGINT NOT NULL,
    almacen_destino_id     BIGINT NOT NULL,
    usuario_id             BIGINT NOT NULL,
    codigo_oc              VARCHAR(40) NOT NULL UNIQUE,
    fecha_emision          TIMESTAMPTZ NOT NULL,
    fecha_entrega_esperada DATE,
    estado                 VARCHAR(20) NOT NULL,
    subtotal               NUMERIC(14, 2) NOT NULL,
    impuestos              NUMERIC(14, 2) NOT NULL,
    total                  NUMERIC(14, 2) NOT NULL,
    CONSTRAINT fk_ordenes_compra_proveedor
        FOREIGN KEY (proveedor_id) REFERENCES proveedores (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ordenes_compra_almacen_destino
        FOREIGN KEY (almacen_destino_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ordenes_compra_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_ordenes_compra_estado
        CHECK (estado IN ('BORRADOR', 'EMITIDA', 'PARCIAL', 'COMPLETA', 'CANCELADA')),
    CONSTRAINT ck_ordenes_compra_total
        CHECK (total = subtotal + impuestos)
);

CREATE TABLE orden_compra_detalles (
    id                    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    orden_compra_id       BIGINT NOT NULL,
    producto_id           BIGINT NOT NULL,
    cantidad_solicitada   NUMERIC(14, 3) NOT NULL,
    precio_costo_pactado  NUMERIC(14, 4) NOT NULL,
    porcentaje_impuesto   NUMERIC(7, 4) NOT NULL,
    subtotal              NUMERIC(14, 2) NOT NULL,
    CONSTRAINT fk_orden_compra_detalles_orden
        FOREIGN KEY (orden_compra_id) REFERENCES ordenes_compra (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_orden_compra_detalles_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_orden_compra_detalles_orden_producto
        UNIQUE (orden_compra_id, producto_id),
    CONSTRAINT ck_orden_compra_detalles_cantidad
        CHECK (cantidad_solicitada > 0),
    CONSTRAINT ck_orden_compra_detalles_precio_costo
        CHECK (precio_costo_pactado >= 0)
);

CREATE TABLE recepciones (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    orden_compra_id  BIGINT NOT NULL,
    almacen_id       BIGINT NOT NULL,
    usuario_id       BIGINT NOT NULL,
    numero_remision  VARCHAR(60) NOT NULL,
    fecha_recepcion  TIMESTAMPTZ NOT NULL,
    estado           VARCHAR(20) NOT NULL,
    observaciones    TEXT,
    CONSTRAINT fk_recepciones_orden_compra
        FOREIGN KEY (orden_compra_id) REFERENCES ordenes_compra (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_recepciones_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_recepciones_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_recepciones_estado
        CHECK (estado IN ('BORRADOR', 'CONFIRMADA', 'ANULADA'))
);

CREATE TABLE recepcion_detalles (
    id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    recepcion_id            BIGINT NOT NULL,
    orden_compra_detalle_id BIGINT NOT NULL,
    cantidad_recibida       NUMERIC(14, 3) NOT NULL,
    cantidad_rechazada      NUMERIC(14, 3) NOT NULL DEFAULT 0,
    motivo_rechazo          VARCHAR(200),
    costo_unitario_real     NUMERIC(14, 4) NOT NULL,
    numero_lote             VARCHAR(80),
    fecha_vencimiento       DATE,
    CONSTRAINT fk_recepcion_detalles_recepcion
        FOREIGN KEY (recepcion_id) REFERENCES recepciones (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_recepcion_detalles_orden_detalle
        FOREIGN KEY (orden_compra_detalle_id) REFERENCES orden_compra_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_recepcion_detalles_cantidad_recibida
        CHECK (cantidad_recibida >= 0),
    CONSTRAINT ck_recepcion_detalles_cantidad_rechazada
        CHECK (cantidad_rechazada >= 0),
    CONSTRAINT ck_recepcion_detalles_cantidad_total
        CHECK (cantidad_recibida + cantidad_rechazada > 0),
    CONSTRAINT ck_recepcion_detalles_costo_unitario
        CHECK (costo_unitario_real >= 0)
);

CREATE INDEX idx_ordenes_compra_proveedor_id ON ordenes_compra (proveedor_id);
CREATE INDEX idx_ordenes_compra_almacen_destino_id ON ordenes_compra (almacen_destino_id);
CREATE INDEX idx_ordenes_compra_usuario_id ON ordenes_compra (usuario_id);
CREATE INDEX idx_orden_compra_detalles_producto_id ON orden_compra_detalles (producto_id);
CREATE INDEX idx_recepciones_orden_compra_id ON recepciones (orden_compra_id);
CREATE INDEX idx_recepciones_almacen_id ON recepciones (almacen_id);
CREATE INDEX idx_recepciones_usuario_id ON recepciones (usuario_id);
CREATE INDEX idx_recepcion_detalles_recepcion_id ON recepcion_detalles (recepcion_id);
CREATE INDEX idx_recepcion_detalles_orden_detalle_id ON recepcion_detalles (orden_compra_detalle_id);
