-- Fase 4: control de inventario.
-- kardex_movimientos se crea al final de la Fase 5 para resolver sus FK opcionales.

CREATE TABLE existencias (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id     BIGINT NOT NULL,
    almacen_id      BIGINT NOT NULL,
    cantidad        NUMERIC(14, 3) NOT NULL,
    stock_reservado NUMERIC(14, 3) NOT NULL,
    costo_promedio  NUMERIC(14, 4) NOT NULL,
    actualizado_en  TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_existencias_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_existencias_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_existencias_producto_almacen
        UNIQUE (producto_id, almacen_id),
    CONSTRAINT ck_existencias_cantidad
        CHECK (cantidad >= 0),
    CONSTRAINT ck_existencias_stock_reservado
        CHECK (stock_reservado >= 0 AND stock_reservado <= cantidad),
    CONSTRAINT ck_existencias_costo_promedio
        CHECK (costo_promedio >= 0)
);

CREATE TABLE lotes (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id          BIGINT NOT NULL,
    almacen_id           BIGINT NOT NULL,
    recepcion_detalle_id BIGINT,
    numero_lote          VARCHAR(80) NOT NULL,
    fecha_vencimiento    DATE,
    cantidad_disponible  NUMERIC(14, 3) NOT NULL,
    CONSTRAINT fk_lotes_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_lotes_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_lotes_recepcion_detalle
        FOREIGN KEY (recepcion_detalle_id) REFERENCES recepcion_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_lotes_producto_almacen_numero
        UNIQUE (producto_id, almacen_id, numero_lote),
    CONSTRAINT ck_lotes_cantidad_disponible
        CHECK (cantidad_disponible >= 0)
);

CREATE TABLE traslados (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    almacen_origen_id  BIGINT NOT NULL,
    almacen_destino_id BIGINT NOT NULL,
    usuario_id         BIGINT NOT NULL,
    fecha              TIMESTAMPTZ NOT NULL,
    estado             VARCHAR(20) NOT NULL,
    motivo             VARCHAR(200),
    CONSTRAINT fk_traslados_almacen_origen
        FOREIGN KEY (almacen_origen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_traslados_almacen_destino
        FOREIGN KEY (almacen_destino_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_traslados_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_traslados_almacenes_diferentes
        CHECK (almacen_origen_id <> almacen_destino_id),
    CONSTRAINT ck_traslados_estado
        CHECK (estado IN ('BORRADOR', 'EN_TRANSITO', 'RECIBIDO', 'ANULADO'))
);

CREATE TABLE traslado_detalles (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    traslado_id BIGINT NOT NULL,
    producto_id BIGINT NOT NULL,
    lote_id     BIGINT,
    cantidad    NUMERIC(14, 3) NOT NULL,
    CONSTRAINT fk_traslado_detalles_traslado
        FOREIGN KEY (traslado_id) REFERENCES traslados (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_traslado_detalles_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_traslado_detalles_lote
        FOREIGN KEY (lote_id) REFERENCES lotes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_traslado_detalles_cantidad
        CHECK (cantidad > 0)
);

CREATE TABLE ajustes_inventario (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id BIGINT NOT NULL,
    almacen_id BIGINT NOT NULL,
    fecha      TIMESTAMPTZ NOT NULL,
    tipo       VARCHAR(30) NOT NULL,
    motivo     VARCHAR(200) NOT NULL,
    estado     VARCHAR(20) NOT NULL,
    CONSTRAINT fk_ajustes_inventario_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ajustes_inventario_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_ajustes_inventario_tipo
        CHECK (tipo IN ('CONTEO', 'MERMA', 'VENCIMIENTO', 'DANO', 'OTRO')),
    CONSTRAINT ck_ajustes_inventario_estado
        CHECK (estado IN ('BORRADOR', 'APLICADO', 'ANULADO'))
);

CREATE TABLE ajuste_detalles (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ajuste_id      BIGINT NOT NULL,
    producto_id    BIGINT NOT NULL,
    lote_id        BIGINT,
    cantidad       NUMERIC(14, 3) NOT NULL,
    costo_unitario NUMERIC(14, 4) NOT NULL,
    CONSTRAINT fk_ajuste_detalles_ajuste
        FOREIGN KEY (ajuste_id) REFERENCES ajustes_inventario (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ajuste_detalles_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ajuste_detalles_lote
        FOREIGN KEY (lote_id) REFERENCES lotes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_ajuste_detalles_cantidad
        CHECK (cantidad <> 0),
    CONSTRAINT ck_ajuste_detalles_costo_unitario
        CHECK (costo_unitario >= 0)
);

CREATE INDEX idx_existencias_almacen_id ON existencias (almacen_id);
CREATE INDEX idx_lotes_recepcion_detalle_id ON lotes (recepcion_detalle_id);
CREATE INDEX idx_lotes_fefo ON lotes (producto_id, almacen_id, fecha_vencimiento);
CREATE INDEX idx_traslados_almacen_origen_id ON traslados (almacen_origen_id);
CREATE INDEX idx_traslados_almacen_destino_id ON traslados (almacen_destino_id);
CREATE INDEX idx_traslados_usuario_id ON traslados (usuario_id);
CREATE INDEX idx_traslado_detalles_traslado_id ON traslado_detalles (traslado_id);
CREATE INDEX idx_traslado_detalles_producto_id ON traslado_detalles (producto_id);
CREATE INDEX idx_traslado_detalles_lote_id ON traslado_detalles (lote_id);
CREATE INDEX idx_ajustes_inventario_usuario_id ON ajustes_inventario (usuario_id);
CREATE INDEX idx_ajustes_inventario_almacen_id ON ajustes_inventario (almacen_id);
CREATE INDEX idx_ajuste_detalles_ajuste_id ON ajuste_detalles (ajuste_id);
CREATE INDEX idx_ajuste_detalles_producto_id ON ajuste_detalles (producto_id);
CREATE INDEX idx_ajuste_detalles_lote_id ON ajuste_detalles (lote_id);
