-- ============================================================
--  NODO 1 - COLOMBIA (VM1: 192.168.1.10)
--  Base de datos: db_global
--  Galera Cluster - MariaDB
-- ============================================================

-- ==========================================
--  CONFIGURACIÓN INICIAL DEL CLÚSTER
-- ==========================================
-- Archivo: /etc/mysql/mariadb.conf.d/99-galera.cnf
--
-- [mysqld]
-- binlog_format=ROW
-- default-storage-engine=innodb
-- innodb_autoinc_lock_mode=2
-- bind-address=0.0.0.0
--
-- # Galera Provider
-- wsrep_on=ON
-- wsrep_provider=/usr/lib/galera/libgalera_smm.so
-- wsrep_cluster_name="galera_global_cluster"
-- wsrep_cluster_address="gcomm://192.168.1.10,192.168.1.20,192.168.1.30"
-- wsrep_node_name="nodo_colombia"
-- wsrep_node_address="192.168.1.10"
-- wsrep_sst_method=rsync
-- ==========================================

CREATE DATABASE IF NOT EXISTS db_global
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE db_global;

-- ============================================================
--  TABLA PRINCIPAL: clientes_colombia
--  Representa clientes registrados en Colombia
-- ============================================================
CREATE TABLE IF NOT EXISTS clientes_colombia (
    id_cliente        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cedula            VARCHAR(20)     NOT NULL UNIQUE,
    nombres           VARCHAR(100)    NOT NULL,
    apellidos         VARCHAR(100)    NOT NULL,
    correo            VARCHAR(150)    NOT NULL UNIQUE,
    telefono          VARCHAR(20),
    ciudad            VARCHAR(80)     NOT NULL DEFAULT 'Bogotá',
    departamento      VARCHAR(80),
    direccion         TEXT,
    fecha_nacimiento  DATE,
    genero            ENUM('M','F','Otro') DEFAULT 'Otro',
    estrato           TINYINT UNSIGNED CHECK (estrato BETWEEN 1 AND 6),
    ingreso_mensual   DECIMAL(15,2),
    estado            ENUM('activo','inactivo','suspendido') NOT NULL DEFAULT 'activo',
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'colombia',
    fecha_registro    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ultima_actualizacion DATETIME     ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_cedula    (cedula),
    INDEX idx_ciudad    (ciudad),
    INDEX idx_estado    (estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: productos_colombia
--  Catálogo de productos disponibles en Colombia
-- ============================================================
CREATE TABLE IF NOT EXISTS productos_colombia (
    id_producto       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo_sku        VARCHAR(30)     NOT NULL UNIQUE,
    nombre_producto   VARCHAR(200)    NOT NULL,
    descripcion       TEXT,
    categoria         VARCHAR(80)     NOT NULL,
    subcategoria      VARCHAR(80),
    precio_cop        DECIMAL(15,2)   NOT NULL COMMENT 'Precio en Pesos Colombianos',
    precio_usd        DECIMAL(10,2)   COMMENT 'Precio equivalente en USD',
    stock_disponible  INT UNSIGNED    NOT NULL DEFAULT 0,
    stock_minimo      INT UNSIGNED    NOT NULL DEFAULT 5,
    proveedor         VARCHAR(150),
    ciudad_bodega     VARCHAR(80)     DEFAULT 'Bogotá',
    impuesto_iva      DECIMAL(5,2)    NOT NULL DEFAULT 19.00 COMMENT 'IVA Colombia 19%',
    activo            TINYINT(1)      NOT NULL DEFAULT 1,
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'colombia',
    fecha_creacion    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_sku       (codigo_sku),
    INDEX idx_categoria (categoria),
    INDEX idx_activo    (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: pedidos_colombia
--  Pedidos realizados desde nodo Colombia
-- ============================================================
CREATE TABLE IF NOT EXISTS pedidos_colombia (
    id_pedido         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_orden      VARCHAR(30)     NOT NULL UNIQUE,
    id_cliente        INT UNSIGNED    NOT NULL,
    id_producto       INT UNSIGNED    NOT NULL,
    cantidad          INT UNSIGNED    NOT NULL DEFAULT 1,
    precio_unitario   DECIMAL(15,2)   NOT NULL,
    descuento         DECIMAL(5,2)    NOT NULL DEFAULT 0.00,
    subtotal          DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100)) STORED,
    iva               DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100) * 0.19) STORED,
    total_cop         DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100) * 1.19) STORED,
    estado_pedido     ENUM('pendiente','confirmado','enviado','entregado','cancelado')
                      NOT NULL DEFAULT 'pendiente',
    metodo_pago       ENUM('efectivo','tarjeta','pse','nequi','daviplata','transferencia')
                      DEFAULT 'efectivo',
    direccion_envio   TEXT,
    ciudad_destino    VARCHAR(80),
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'colombia',
    fecha_pedido      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega     DATETIME,
    observaciones     TEXT,
    CONSTRAINT fk_pedido_cliente  FOREIGN KEY (id_cliente)  REFERENCES clientes_colombia(id_cliente),
    CONSTRAINT fk_pedido_producto FOREIGN KEY (id_producto) REFERENCES productos_colombia(id_producto),
    INDEX idx_numero_orden  (numero_orden),
    INDEX idx_estado_pedido (estado_pedido),
    INDEX idx_fecha_pedido  (fecha_pedido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  DATOS DE EJEMPLO - NODO COLOMBIA
-- ============================================================
INSERT INTO clientes_colombia
    (cedula, nombres, apellidos, correo, telefono, ciudad, departamento, genero, estrato, ingreso_mensual)
VALUES
    ('1012345678', 'Valentina',  'Rodríguez Gómez',  'v.rodriguez@email.co', '+573001234567', 'Bogotá',      'Cundinamarca', 'F', 4, 4500000.00),
    ('1098765432', 'Sebastián',  'Martínez López',   's.martinez@email.co',  '+573107654321', 'Medellín',    'Antioquia',    'M', 3, 3200000.00),
    ('1023456789', 'Camila',     'Torres Vargas',    'c.torres@email.co',    '+573209876543', 'Cali',        'Valle',        'F', 5, 6800000.00),
    ('1056789012', 'Andrés',     'Herrera Díaz',     'a.herrera@email.co',   '+573156789012', 'Barranquilla','Atlántico',    'M', 2, 2100000.00),
    ('1034567890', 'Isabella',   'Pérez Castro',     'i.perez@email.co',     '+573234567890', 'Cartagena',   'Bolívar',      'F', 4, 5200000.00);

INSERT INTO productos_colombia
    (codigo_sku, nombre_producto, descripcion, categoria, precio_cop, precio_usd, stock_disponible, proveedor, ciudad_bodega)
VALUES
    ('COL-TEC-001', 'Laptop ProBook 15',       'Portátil 15" Intel i7 16GB RAM',       'Tecnología',  3200000.00, 780.00, 25, 'TechColombia SAS',    'Bogotá'),
    ('COL-TEC-002', 'Smartphone Galaxy X20',   'Celular 5G 256GB pantalla AMOLED',     'Tecnología',  1850000.00, 450.00, 40, 'MobileTech Ltda',     'Medellín'),
    ('COL-ROB-001', 'Café Premium Huila 500g', 'Café especial origen Huila tostado',   'Alimentos',     45000.00,  11.00, 200,'Café del Sur',        'Neiva'),
    ('COL-MOD-001', 'Camisa Lino Premium',     'Camisa 100% lino confección artesanal','Moda',          89000.00,  22.00, 80, 'Textiles Andinos',    'Bogotá'),
    ('COL-HOG-001', 'Silla Ergonómica Office', 'Silla oficina lumbar ajustable',       'Hogar',        320000.00,  78.00, 15, 'Muebles Colombia',    'Cali');

INSERT INTO pedidos_colombia
    (numero_orden, id_cliente, id_producto, cantidad, precio_unitario, metodo_pago, ciudad_destino)
VALUES
    ('COL-2024-00001', 1, 1, 1, 3200000.00, 'tarjeta',     'Bogotá'),
    ('COL-2024-00002', 2, 2, 2, 1850000.00, 'pse',         'Medellín'),
    ('COL-2024-00003', 3, 3, 5,   45000.00, 'nequi',       'Cali'),
    ('COL-2024-00004', 4, 5, 1,  320000.00, 'efectivo',    'Barranquilla'),
    ('COL-2024-00005', 5, 4, 3,   89000.00, 'daviplata',   'Cartagena');

-- ============================================================
--  VERIFICACIÓN DEL CLÚSTER (ejecutar después de conectar)
-- ============================================================
-- SHOW STATUS LIKE 'wsrep_%';
-- SELECT * FROM information_schema.GLOBAL_STATUS WHERE VARIABLE_NAME LIKE 'wsrep%';
