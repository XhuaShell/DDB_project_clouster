-- ============================================================
--  NODO 2 - LONDRES (VM2: 192.168.1.20)
--  Base de datos: db_global
--  Galera Cluster - MariaDB
-- ============================================================

-- ==========================================
--  CONFIGURACIÓN GALERA - NODO LONDRES
-- ==========================================
-- Archivo: /etc/mysql/mariadb.conf.d/99-galera.cnf
--
-- [mysqld]
-- binlog_format=ROW
-- default-storage-engine=innodb
-- innodb_autoinc_lock_mode=2
-- bind-address=0.0.0.0
--
-- wsrep_on=ON
-- wsrep_provider=/usr/lib/galera/libgalera_smm.so
-- wsrep_cluster_name="galera_global_cluster"
-- wsrep_cluster_address="gcomm://192.168.1.10,192.168.1.20,192.168.1.30"
-- wsrep_node_name="nodo_londres"
-- wsrep_node_address="192.168.1.20"
-- wsrep_sst_method=rsync
-- ==========================================

CREATE DATABASE IF NOT EXISTS db_global
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE db_global;

-- ============================================================
--  TABLA PRINCIPAL: clientes_londres
--  Representa clientes registrados en Londres / UK
-- ============================================================
CREATE TABLE IF NOT EXISTS clientes_londres (
    id_cliente        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    national_id       VARCHAR(20)     NOT NULL UNIQUE COMMENT 'National Insurance Number UK',
    first_name        VARCHAR(100)    NOT NULL,
    last_name         VARCHAR(100)    NOT NULL,
    email             VARCHAR(150)    NOT NULL UNIQUE,
    phone             VARCHAR(25),
    borough           VARCHAR(80)     NOT NULL DEFAULT 'City of London',
    postcode          VARCHAR(15)     NOT NULL,
    address_line1     VARCHAR(200),
    address_line2     VARCHAR(200),
    date_of_birth     DATE,
    gender            ENUM('Male','Female','Non-binary','Prefer not to say') DEFAULT 'Prefer not to say',
    annual_income_gbp DECIMAL(15,2)   COMMENT 'Ingreso anual en GBP',
    membership_tier   ENUM('bronze','silver','gold','platinum') DEFAULT 'bronze',
    status            ENUM('active','inactive','suspended') NOT NULL DEFAULT 'active',
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'london',
    created_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        DATETIME        ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_national_id (national_id),
    INDEX idx_postcode    (postcode),
    INDEX idx_tier        (membership_tier)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: productos_londres
--  Catálogo de productos disponibles en Londres
-- ============================================================
CREATE TABLE IF NOT EXISTS productos_londres (
    id_producto       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sku_code          VARCHAR(30)     NOT NULL UNIQUE,
    product_name      VARCHAR(200)    NOT NULL,
    description       TEXT,
    category          VARCHAR(80)     NOT NULL,
    subcategory       VARCHAR(80),
    price_gbp         DECIMAL(12,2)   NOT NULL COMMENT 'Precio en Libras Esterlinas',
    price_eur         DECIMAL(12,2)   COMMENT 'Precio equivalente en EUR',
    stock_quantity    INT UNSIGNED    NOT NULL DEFAULT 0,
    reorder_level     INT UNSIGNED    NOT NULL DEFAULT 10,
    supplier          VARCHAR(150),
    warehouse_location VARCHAR(80)    DEFAULT 'London - East',
    vat_rate          DECIMAL(5,2)    NOT NULL DEFAULT 20.00 COMMENT 'VAT Reino Unido 20%',
    is_active         TINYINT(1)      NOT NULL DEFAULT 1,
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'london',
    created_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_sku      (sku_code),
    INDEX idx_category (category),
    INDEX idx_active   (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: pedidos_londres
--  Pedidos realizados desde nodo Londres
-- ============================================================
CREATE TABLE IF NOT EXISTS pedidos_londres (
    id_order          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_number      VARCHAR(30)     NOT NULL UNIQUE,
    id_cliente        INT UNSIGNED    NOT NULL,
    id_producto       INT UNSIGNED    NOT NULL,
    quantity          INT UNSIGNED    NOT NULL DEFAULT 1,
    unit_price_gbp    DECIMAL(12,2)   NOT NULL,
    discount_pct      DECIMAL(5,2)    NOT NULL DEFAULT 0.00,
    subtotal_gbp      DECIMAL(12,2)   GENERATED ALWAYS AS
                      (quantity * unit_price_gbp * (1 - discount_pct/100)) STORED,
    vat_amount_gbp    DECIMAL(12,2)   GENERATED ALWAYS AS
                      (quantity * unit_price_gbp * (1 - discount_pct/100) * 0.20) STORED,
    total_gbp         DECIMAL(12,2)   GENERATED ALWAYS AS
                      (quantity * unit_price_gbp * (1 - discount_pct/100) * 1.20) STORED,
    order_status      ENUM('pending','confirmed','dispatched','delivered','returned','cancelled')
                      NOT NULL DEFAULT 'pending',
    payment_method    ENUM('credit_card','debit_card','bank_transfer','paypal','apple_pay','klarna')
                      DEFAULT 'credit_card',
    delivery_address  TEXT,
    delivery_postcode VARCHAR(15),
    courier_service   VARCHAR(50)     DEFAULT 'Royal Mail',
    tracking_number   VARCHAR(50),
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'london',
    ordered_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    delivered_at      DATETIME,
    notes             TEXT,
    CONSTRAINT fk_london_cliente  FOREIGN KEY (id_cliente)  REFERENCES clientes_londres(id_cliente),
    CONSTRAINT fk_london_producto FOREIGN KEY (id_producto) REFERENCES productos_londres(id_producto),
    INDEX idx_order_number  (order_number),
    INDEX idx_order_status  (order_status),
    INDEX idx_ordered_at    (ordered_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  DATOS DE EJEMPLO - NODO LONDRES
-- ============================================================
INSERT INTO clientes_londres
    (national_id, first_name, last_name, email, phone, borough, postcode, gender, annual_income_gbp, membership_tier)
VALUES
    ('NI-AB123456C', 'Oliver',    'Thompson',  'o.thompson@mail.co.uk',  '+447911123456', 'Westminster',     'SW1A 1AA', 'Male',   65000.00, 'gold'),
    ('NI-CD234567D', 'Charlotte', 'Williams',  'c.williams@mail.co.uk',  '+447922234567', 'Kensington',      'W8 4PT',  'Female', 92000.00, 'platinum'),
    ('NI-EF345678E', 'Harry',     'Johnson',   'h.johnson@mail.co.uk',   '+447933345678', 'Shoreditch',      'E1 6RF',  'Male',   48000.00, 'silver'),
    ('NI-GH456789F', 'Amelia',    'Brown',     'a.brown@mail.co.uk',     '+447944456789', 'Greenwich',       'SE10 8XJ','Female', 37000.00, 'bronze'),
    ('NI-IJ567890G', 'George',    'Davies',    'g.davies@mail.co.uk',    '+447955567890', 'Camden',          'NW1 8NH', 'Male',   55000.00, 'silver');

INSERT INTO productos_londres
    (sku_code, product_name, description, category, price_gbp, price_eur, stock_quantity, supplier, warehouse_location)
VALUES
    ('LON-TECH-001', 'MacBook Air M3',       '13" Apple MacBook Air M3 chip 8GB',      'Technology', 1099.00, 1299.00, 18, 'Apple UK Ltd',         'London - West'),
    ('LON-TECH-002', 'Dyson V15 Detect',     'Cordless vacuum cleaner intelligent',    'Home',        599.99,  709.00, 35, 'Dyson Ltd',            'London - North'),
    ('LON-FOOD-001', 'Earl Grey Premium Tea','100 bags Fortnum & Mason blend',         'Food',          8.50,   10.10, 300,'Fortnum & Mason',      'London - Central'),
    ('LON-FASH-001', 'Burberry Trench Coat', 'Classic honey trench coat cotton',       'Fashion',    1750.00, 2070.00,  8, 'Burberry Group PLC',   'London - Mayfair'),
    ('LON-BOOK-001', 'Oxford Dict. English', 'Oxford English Dictionary 20th Ed',      'Books',         49.99,  59.00, 60, 'Oxford Univ. Press',   'London - East');

INSERT INTO pedidos_londres
    (order_number, id_cliente, id_producto, quantity, unit_price_gbp, payment_method, delivery_postcode, courier_service)
VALUES
    ('LON-2024-00001', 1, 1, 1, 1099.00, 'credit_card',   'SW1A 1AA', 'DHL Express'),
    ('LON-2024-00002', 2, 4, 1, 1750.00, 'bank_transfer', 'W8 4PT',   'Royal Mail'),
    ('LON-2024-00003', 3, 2, 1,  599.99, 'paypal',        'E1 6RF',   'Hermes'),
    ('LON-2024-00004', 4, 3, 3,    8.50, 'debit_card',    'SE10 8XJ', 'Royal Mail'),
    ('LON-2024-00005', 5, 5, 2,   49.99, 'apple_pay',     'NW1 8NH',  'Yodel');

-- ============================================================
--  VERIFICACIÓN DEL CLÚSTER
-- ============================================================
-- SHOW STATUS LIKE 'wsrep_%';
-- SELECT VARIABLE_NAME, VARIABLE_VALUE FROM information_schema.GLOBAL_STATUS
--   WHERE VARIABLE_NAME IN ('wsrep_cluster_size','wsrep_connected','wsrep_ready');
