-- Fase 5: punto de venta (POS), caja y kardex.
-- kardex_movimientos se crea al final porque referencia detalles de fases anteriores.

CREATE TABLE cajas (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    almacen_id BIGINT NOT NULL,
    codigo     VARCHAR(30) NOT NULL UNIQUE,
    nombre     VARCHAR(80) NOT NULL,
    activo     BOOLEAN NOT NULL,
    CONSTRAINT fk_cajas_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE turnos_caja (
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    caja_id           BIGINT NOT NULL,
    usuario_id        BIGINT NOT NULL,
    fecha_apertura    TIMESTAMPTZ NOT NULL,
    fecha_cierre      TIMESTAMPTZ,
    saldo_inicial     NUMERIC(14, 2) NOT NULL,
    efectivo_esperado NUMERIC(14, 2),
    efectivo_contado  NUMERIC(14, 2),
    estado            VARCHAR(20) NOT NULL,
    CONSTRAINT fk_turnos_caja_caja
        FOREIGN KEY (caja_id) REFERENCES cajas (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_turnos_caja_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_turnos_caja_fecha_cierre
        CHECK (fecha_cierre IS NULL OR fecha_cierre >= fecha_apertura),
    CONSTRAINT ck_turnos_caja_saldo_inicial
        CHECK (saldo_inicial >= 0),
    CONSTRAINT ck_turnos_caja_estado
        CHECK (estado IN ('ABIERTO', 'CERRADO'))
);

CREATE UNIQUE INDEX uq_turnos_caja_caja_abierta
    ON turnos_caja (caja_id)
    WHERE estado = 'ABIERTO';

CREATE TABLE movimientos_caja (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    turno_caja_id BIGINT NOT NULL,
    usuario_id    BIGINT NOT NULL,
    tipo          VARCHAR(20) NOT NULL,
    monto         NUMERIC(14, 2) NOT NULL,
    motivo        VARCHAR(200) NOT NULL,
    fecha         TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_movimientos_caja_turno
        FOREIGN KEY (turno_caja_id) REFERENCES turnos_caja (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_movimientos_caja_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_movimientos_caja_tipo
        CHECK (tipo IN ('INGRESO', 'EGRESO', 'RETIRO')),
    CONSTRAINT ck_movimientos_caja_monto
        CHECK (monto > 0)
);

CREATE TABLE ventas (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cliente_id       BIGINT,
    turno_caja_id    BIGINT NOT NULL,
    usuario_id       BIGINT NOT NULL,
    codigo_venta     VARCHAR(40) NOT NULL UNIQUE,
    fecha_venta      TIMESTAMPTZ NOT NULL,
    estado           VARCHAR(20) NOT NULL,
    subtotal         NUMERIC(14, 2) NOT NULL,
    descuento_total  NUMERIC(14, 2) NOT NULL,
    impuesto_total   NUMERIC(14, 2) NOT NULL,
    total            NUMERIC(14, 2) NOT NULL,
    anulada_por_id   BIGINT,
    anulada_en       TIMESTAMPTZ,
    motivo_anulacion VARCHAR(200),
    CONSTRAINT fk_ventas_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ventas_turno_caja
        FOREIGN KEY (turno_caja_id) REFERENCES turnos_caja (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ventas_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_ventas_anulada_por
        FOREIGN KEY (anulada_por_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_ventas_estado
        CHECK (estado IN ('PENDIENTE', 'COMPLETADA', 'ANULADA')),
    CONSTRAINT ck_ventas_descuento_total
        CHECK (descuento_total >= 0),
    CONSTRAINT ck_ventas_impuesto_total
        CHECK (impuesto_total >= 0),
    CONSTRAINT ck_ventas_total
        CHECK (total = subtotal - descuento_total + impuesto_total)
);

CREATE TABLE venta_detalles (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id        BIGINT NOT NULL,
    producto_id     BIGINT NOT NULL,
    cantidad        NUMERIC(14, 3) NOT NULL,
    precio_unitario NUMERIC(14, 2) NOT NULL,
    costo_unitario  NUMERIC(14, 4) NOT NULL,
    porcentaje_iva  NUMERIC(7, 4) NOT NULL,
    monto_iva       NUMERIC(14, 2) NOT NULL,
    descuento       NUMERIC(14, 2) NOT NULL DEFAULT 0,
    subtotal        NUMERIC(14, 2) NOT NULL,
    CONSTRAINT fk_venta_detalles_venta
        FOREIGN KEY (venta_id) REFERENCES ventas (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_venta_detalles_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_venta_detalles_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT ck_venta_detalles_precio_unitario
        CHECK (precio_unitario >= 0),
    CONSTRAINT ck_venta_detalles_costo_unitario
        CHECK (costo_unitario >= 0),
    CONSTRAINT ck_venta_detalles_descuento
        CHECK (descuento >= 0)
);

CREATE TABLE pagos (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id       BIGINT NOT NULL,
    metodo_pago    VARCHAR(30) NOT NULL,
    monto          NUMERIC(14, 2) NOT NULL,
    monto_recibido NUMERIC(14, 2),
    cambio         NUMERIC(14, 2) NOT NULL DEFAULT 0,
    referencia     VARCHAR(120),
    estado         VARCHAR(20) NOT NULL,
    fecha_pago     TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_pagos_venta
        FOREIGN KEY (venta_id) REFERENCES ventas (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_pagos_metodo_pago
        CHECK (metodo_pago IN ('EFECTIVO', 'TARJETA_CREDITO', 'TARJETA_DEBITO', 'TRANSFERENCIA', 'OTRO')),
    CONSTRAINT ck_pagos_monto
        CHECK (monto > 0),
    CONSTRAINT ck_pagos_cambio
        CHECK (cambio >= 0),
    CONSTRAINT ck_pagos_estado
        CHECK (estado IN ('APROBADO', 'RECHAZADO', 'ANULADO'))
);

CREATE TABLE devoluciones (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    venta_id         BIGINT NOT NULL,
    usuario_id       BIGINT NOT NULL,
    fecha            TIMESTAMPTZ NOT NULL,
    motivo           VARCHAR(200) NOT NULL,
    estado           VARCHAR(20) NOT NULL,
    total            NUMERIC(14, 2) NOT NULL DEFAULT 0,
    metodo_reembolso VARCHAR(30) NOT NULL,
    CONSTRAINT fk_devoluciones_venta
        FOREIGN KEY (venta_id) REFERENCES ventas (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_devoluciones_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_devoluciones_estado
        CHECK (estado IN ('PENDIENTE', 'APROBADA', 'RECHAZADA')),
    CONSTRAINT ck_devoluciones_total
        CHECK (total >= 0),
    CONSTRAINT ck_devoluciones_metodo_reembolso
        CHECK (metodo_reembolso IN ('EFECTIVO', 'TARJETA', 'NOTA_CREDITO', 'OTRO'))
);

CREATE TABLE devolucion_detalles (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    devolucion_id        BIGINT NOT NULL,
    venta_detalle_id     BIGINT NOT NULL,
    cantidad             NUMERIC(14, 3) NOT NULL,
    importe              NUMERIC(14, 2) NOT NULL,
    reingresa_inventario BOOLEAN NOT NULL,
    CONSTRAINT fk_devolucion_detalles_devolucion
        FOREIGN KEY (devolucion_id) REFERENCES devoluciones (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_devolucion_detalles_venta_detalle
        FOREIGN KEY (venta_detalle_id) REFERENCES venta_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_devolucion_detalles_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT ck_devolucion_detalles_importe
        CHECK (importe >= 0)
);

CREATE TABLE kardex_movimientos (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id            BIGINT NOT NULL,
    almacen_id             BIGINT NOT NULL,
    lote_id                BIGINT,
    usuario_id             BIGINT NOT NULL,
    tipo_movimiento        VARCHAR(30) NOT NULL,
    cantidad               NUMERIC(14, 3) NOT NULL,
    costo_unitario         NUMERIC(14, 4) NOT NULL,
    saldo_cantidad         NUMERIC(14, 3) NOT NULL,
    saldo_valor            NUMERIC(18, 4) NOT NULL,
    costo_promedio         NUMERIC(14, 4) NOT NULL,
    fecha                  TIMESTAMPTZ NOT NULL,
    venta_detalle_id       BIGINT,
    recepcion_detalle_id   BIGINT,
    ajuste_detalle_id      BIGINT,
    devolucion_detalle_id  BIGINT,
    traslado_detalle_id    BIGINT,
    CONSTRAINT fk_kardex_producto
        FOREIGN KEY (producto_id) REFERENCES productos (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_almacen
        FOREIGN KEY (almacen_id) REFERENCES almacenes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_lote
        FOREIGN KEY (lote_id) REFERENCES lotes (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_venta_detalle
        FOREIGN KEY (venta_detalle_id) REFERENCES venta_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_recepcion_detalle
        FOREIGN KEY (recepcion_detalle_id) REFERENCES recepcion_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_ajuste_detalle
        FOREIGN KEY (ajuste_detalle_id) REFERENCES ajuste_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_devolucion_detalle
        FOREIGN KEY (devolucion_detalle_id) REFERENCES devolucion_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_kardex_traslado_detalle
        FOREIGN KEY (traslado_detalle_id) REFERENCES traslado_detalles (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_kardex_tipo_movimiento
        CHECK (tipo_movimiento IN (
            'ENTRADA_COMPRA',
            'SALIDA_VENTA',
            'ENTRADA_DEVOLUCION',
            'AJUSTE_ENTRADA',
            'AJUSTE_SALIDA',
            'TRASLADO_ENTRADA',
            'TRASLADO_SALIDA'
        )),
    CONSTRAINT ck_kardex_cantidad
        CHECK (cantidad <> 0),
    CONSTRAINT ck_kardex_costo_unitario
        CHECK (costo_unitario >= 0),
    CONSTRAINT ck_kardex_saldo_cantidad
        CHECK (saldo_cantidad >= 0),
    CONSTRAINT ck_kardex_un_origen
        CHECK (num_nonnulls(
            venta_detalle_id,
            recepcion_detalle_id,
            ajuste_detalle_id,
            devolucion_detalle_id,
            traslado_detalle_id
        ) = 1)
);

CREATE INDEX idx_cajas_almacen_id ON cajas (almacen_id);
CREATE INDEX idx_turnos_caja_caja_id ON turnos_caja (caja_id);
CREATE INDEX idx_turnos_caja_usuario_id ON turnos_caja (usuario_id);
CREATE INDEX idx_movimientos_caja_turno_id ON movimientos_caja (turno_caja_id);
CREATE INDEX idx_movimientos_caja_usuario_id ON movimientos_caja (usuario_id);
CREATE INDEX idx_ventas_cliente_id ON ventas (cliente_id);
CREATE INDEX idx_ventas_turno_caja_id ON ventas (turno_caja_id);
CREATE INDEX idx_ventas_usuario_id ON ventas (usuario_id);
CREATE INDEX idx_ventas_anulada_por_id ON ventas (anulada_por_id);
CREATE INDEX idx_venta_detalles_venta_id ON venta_detalles (venta_id);
CREATE INDEX idx_venta_detalles_producto_id ON venta_detalles (producto_id);
CREATE INDEX idx_pagos_venta_id ON pagos (venta_id);
CREATE INDEX idx_devoluciones_venta_id ON devoluciones (venta_id);
CREATE INDEX idx_devoluciones_usuario_id ON devoluciones (usuario_id);
CREATE INDEX idx_devolucion_detalles_devolucion_id ON devolucion_detalles (devolucion_id);
CREATE INDEX idx_devolucion_detalles_venta_detalle_id ON devolucion_detalles (venta_detalle_id);
CREATE INDEX idx_kardex_producto_almacen_fecha ON kardex_movimientos (producto_id, almacen_id, fecha);
CREATE INDEX idx_kardex_lote_id ON kardex_movimientos (lote_id);
CREATE INDEX idx_kardex_usuario_id ON kardex_movimientos (usuario_id);
CREATE INDEX idx_kardex_venta_detalle_id ON kardex_movimientos (venta_detalle_id);
CREATE INDEX idx_kardex_recepcion_detalle_id ON kardex_movimientos (recepcion_detalle_id);
CREATE INDEX idx_kardex_ajuste_detalle_id ON kardex_movimientos (ajuste_detalle_id);
CREATE INDEX idx_kardex_devolucion_detalle_id ON kardex_movimientos (devolucion_detalle_id);
CREATE INDEX idx_kardex_traslado_detalle_id ON kardex_movimientos (traslado_detalle_id);

-- El kardex es inmutable: las correcciones se registran con movimientos inversos.
REVOKE UPDATE, DELETE ON kardex_movimientos FROM PUBLIC;
