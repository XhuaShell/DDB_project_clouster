-- ============================================================
--  NODO 3 - JAPÓN (VM3: 192.168.1.30)
--  Base de datos: db_global
--  Galera Cluster - MariaDB
-- ============================================================

-- ==========================================
--  CONFIGURACIÓN GALERA - NODO JAPÓN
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
-- wsrep_node_name="nodo_japon"
-- wsrep_node_address="192.168.1.30"
-- wsrep_sst_method=rsync
-- ==========================================

CREATE DATABASE IF NOT EXISTS db_global
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE db_global;

-- ============================================================
--  TABLA PRINCIPAL: clientes_japon
--  Representa clientes registrados en Japón
-- ============================================================
CREATE TABLE IF NOT EXISTS clientes_japon (
    id_cliente        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_mynumber   VARCHAR(20)     NOT NULL UNIQUE COMMENT 'My Number Card - ID nacional japonés',
    nombre_kanji      VARCHAR(100)    COMMENT 'Nombre en caracteres Kanji',
    nombre_romaji     VARCHAR(100)    NOT NULL COMMENT 'Nombre en romanización Hepburn',
    apellido_romaji   VARCHAR(100)    NOT NULL,
    correo            VARCHAR(150)    NOT NULL UNIQUE,
    telefono          VARCHAR(20),
    prefectura        VARCHAR(80)     NOT NULL DEFAULT 'Tokyo',
    ciudad            VARCHAR(80),
    codigo_postal     VARCHAR(10)     COMMENT 'Formato: 〒XXX-XXXX',
    direccion         TEXT,
    fecha_nacimiento  DATE,
    genero            ENUM('男性','女性','その他') DEFAULT 'その他' COMMENT 'M/F/Otro en japonés',
    ingreso_anual_jpy DECIMAL(15,2)   COMMENT 'Ingreso anual en Yenes',
    nivel_membresia   ENUM('一般','シルバー','ゴールド','プラチナ') DEFAULT '一般'
                      COMMENT 'General/Silver/Gold/Platinum',
    estado            ENUM('有効','無効','停止') NOT NULL DEFAULT '有効'
                      COMMENT 'activo/inactivo/suspendido',
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'japan',
    fecha_registro    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ultima_actualizacion DATETIME     ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_mynumber   (numero_mynumber),
    INDEX idx_prefectura (prefectura),
    INDEX idx_membresia  (nivel_membresia)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: productos_japon
--  Catálogo de productos disponibles en Japón
-- ============================================================
CREATE TABLE IF NOT EXISTS productos_japon (
    id_producto       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo_jan        VARCHAR(20)     NOT NULL UNIQUE COMMENT 'JAN Code - Barcode japonés EAN-13',
    nombre_producto   VARCHAR(200)    NOT NULL,
    nombre_kanji      VARCHAR(200)    COMMENT 'Nombre en japonés',
    descripcion       TEXT,
    categoria         VARCHAR(80)     NOT NULL,
    subcategoria      VARCHAR(80),
    precio_jpy        DECIMAL(15,2)   NOT NULL COMMENT 'Precio en Yenes Japoneses',
    precio_usd        DECIMAL(10,2)   COMMENT 'Precio equivalente USD',
    stock_disponible  INT UNSIGNED    NOT NULL DEFAULT 0,
    stock_minimo      INT UNSIGNED    NOT NULL DEFAULT 10,
    fabricante        VARCHAR(150),
    almacen           VARCHAR(80)     DEFAULT 'Tokyo - Shinjuku',
    impuesto_consumo  DECIMAL(5,2)    NOT NULL DEFAULT 10.00 COMMENT 'Impuesto consumo Japón 10%',
    activo            TINYINT(1)      NOT NULL DEFAULT 1,
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'japan',
    fecha_creacion    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_jan      (codigo_jan),
    INDEX idx_categoria(categoria),
    INDEX idx_activo   (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  TABLA: pedidos_japon
--  Pedidos realizados desde nodo Japón
-- ============================================================
CREATE TABLE IF NOT EXISTS pedidos_japon (
    id_pedido         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_orden      VARCHAR(30)     NOT NULL UNIQUE,
    id_cliente        INT UNSIGNED    NOT NULL,
    id_producto       INT UNSIGNED    NOT NULL,
    cantidad          INT UNSIGNED    NOT NULL DEFAULT 1,
    precio_unitario   DECIMAL(15,2)   NOT NULL,
    descuento         DECIMAL(5,2)    NOT NULL DEFAULT 0.00,
    subtotal_jpy      DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100)) STORED,
    impuesto_jpy      DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100) * 0.10) STORED,
    total_jpy         DECIMAL(15,2)   GENERATED ALWAYS AS
                      (cantidad * precio_unitario * (1 - descuento/100) * 1.10) STORED,
    estado_pedido     ENUM('保留中','確認済','発送済','配達済','返品','キャンセル')
                      NOT NULL DEFAULT '保留中'
                      COMMENT 'pendiente/confirmado/enviado/entregado/devuelto/cancelado',
    metodo_pago       ENUM('現金','クレジット','コンビニ払い','PayPay','LINE_Pay','銀行振込')
                      DEFAULT '現金'
                      COMMENT 'efectivo/crédito/konbini/PayPay/LINEPay/transferencia',
    direccion_entrega TEXT,
    codigo_postal_entrega VARCHAR(10),
    servicio_envio    VARCHAR(50)     DEFAULT 'ヤマト運輸' COMMENT 'Yamato Transport',
    numero_seguimiento VARCHAR(50),
    nodo_origen       VARCHAR(30)     NOT NULL DEFAULT 'japan',
    fecha_pedido      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega     DATETIME,
    notas             TEXT,
    CONSTRAINT fk_japan_cliente  FOREIGN KEY (id_cliente)  REFERENCES clientes_japon(id_cliente),
    CONSTRAINT fk_japan_producto FOREIGN KEY (id_producto) REFERENCES productos_japon(id_producto),
    INDEX idx_numero_orden  (numero_orden),
    INDEX idx_estado_pedido (estado_pedido),
    INDEX idx_fecha_pedido  (fecha_pedido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
--  DATOS DE EJEMPLO - NODO JAPÓN
-- ============================================================
INSERT INTO clientes_japon
    (numero_mynumber, nombre_kanji, nombre_romaji, apellido_romaji, correo, telefono, prefectura, ciudad, codigo_postal, nivel_membresia, ingreso_anual_jpy)
VALUES
    ('1234-5678-9012', '山田 太郎',   'Taro',    'Yamada',   't.yamada@mail.jp',    '+81-3-1234-5678', 'Tokyo',    'Shinjuku',  '〒160-0022', 'ゴールド',    5800000.00),
    ('2345-6789-0123', '佐藤 花子',   'Hanako',  'Sato',     'h.sato@mail.jp',      '+81-6-2345-6789', 'Osaka',    'Namba',     '〒542-0076', 'プラチナ',   12000000.00),
    ('3456-7890-1234', '鈴木 一郎',   'Ichiro',  'Suzuki',   'i.suzuki@mail.jp',    '+81-75-3456-7890','Kyoto',    'Gion',      '〒605-0073', 'シルバー',    3200000.00),
    ('4567-8901-2345', '田中 美咲',   'Misaki',  'Tanaka',   'm.tanaka@mail.jp',    '+81-52-4567-8901','Aichi',    'Nagoya',    '〒460-0008', '一般',        2800000.00),
    ('5678-9012-3456', '伊藤 健二',   'Kenji',   'Ito',      'k.ito@mail.jp',       '+81-92-5678-9012','Fukuoka',  'Hakata',    '〒812-0012', 'シルバー',    4100000.00);

INSERT INTO productos_japon
    (codigo_jan, nombre_producto, nombre_kanji, descripcion, categoria, precio_jpy, precio_usd, stock_disponible, fabricante, almacen)
VALUES
    ('4901234567890', 'Sony WH-1000XM5',        'ソニー ワイヤレスヘッドホン', 'Auriculares inalámbricos cancelación ruido', 'Tecnología', 45000.00, 300.00, 22, 'Sony Corporation',      'Tokyo - Akihabara'),
    ('4902345678901', 'Nintendo Switch OLED',   'ニンテンドースイッチ有機EL',  'Consola portátil pantalla OLED 7"',          'Tecnología', 37980.00, 253.00, 15, 'Nintendo Co. Ltd',      'Osaka - Den Den Town'),
    ('4903456789012', 'Matcha Premium Uji 50g', '宇治抹茶プレミアム',          'Té verde matcha ceremonial grado A',         'Alimentos',   3200.00,  21.00,180, 'Ippodo Tea Co.',        'Kyoto - Nakagyo'),
    ('4904567890123', 'Kimono Seide Traditional','シルク着物 伝統柄',           'Kimono seda natural patrón tradicional',     'Moda',       95000.00, 633.00,  6, 'Kyoto Kimono Craft',    'Kyoto - Nishiki'),
    ('4905678901234', 'Instant Ramen Nissin',   '日清カップヌードル 30個入',    'Pack 30 unidades cup noodles variados',      'Alimentos',   2800.00,  19.00,250, 'Nissin Food Products',  'Tokyo - Shibuya');

INSERT INTO pedidos_japon
    (numero_orden, id_cliente, id_producto, cantidad, precio_unitario, metodo_pago, codigo_postal_entrega, servicio_envio)
VALUES
    ('JPN-2024-00001', 1, 1, 1,  45000.00, 'クレジット',    '〒160-0022', 'ヤマト運輸'),
    ('JPN-2024-00002', 2, 2, 2,  37980.00, 'PayPay',        '〒542-0076', '佐川急便'),
    ('JPN-2024-00003', 3, 3, 3,   3200.00, '現金',          '〒605-0073', '日本郵便'),
    ('JPN-2024-00004', 4, 4, 1,  95000.00, '銀行振込',      '〒460-0008', 'ヤマト運輸'),
    ('JPN-2024-00005', 5, 5, 5,   2800.00, 'コンビニ払い',  '〒812-0012', 'ゆうパック');

-- ============================================================
--  VERIFICACIÓN DEL CLÚSTER
-- ============================================================
-- SHOW STATUS LIKE 'wsrep_%';
-- SELECT VARIABLE_NAME, VARIABLE_VALUE FROM information_schema.GLOBAL_STATUS
--   WHERE VARIABLE_NAME IN ('wsrep_cluster_size','wsrep_connected','wsrep_ready');
