-- ============================================================
--  GUÍA DE ARRANQUE Y OPERACIÓN DEL CLÚSTER GALERA
--  3 Nodos: Colombia | Londres | Japón
-- ============================================================

-- ============================================================
--  PASO 1: INSTALAR MARIADB + GALERA EN CADA VM
-- ============================================================
-- Ejecutar en las 3 VMs:
--
--   sudo apt update && sudo apt install -y mariadb-server mariadb-client galera-4
--   sudo systemctl stop mariadb

-- ============================================================
--  PASO 2: ARCHIVO DE CONFIGURACIÓN GALERA
--  Copiar en cada VM en: /etc/mysql/mariadb.conf.d/99-galera.cnf
--  Cambiar wsrep_node_name y wsrep_node_address por VM
-- ============================================================

-- ============================================================
--  PASO 3: INICIAR EL CLÚSTER (solo en VM1 - Colombia)
-- ============================================================
-- En VM1 (Colombia):
--   sudo galera_new_cluster
--
-- En VM2 (Londres):
--   sudo systemctl start mariadb
--
-- En VM3 (Japón):
--   sudo systemctl start mariadb

-- ============================================================
--  PASO 4: EJECUTAR LOS SCRIPTS SQL EN ORDEN
-- ============================================================
-- En VM1: mysql -u root -p < node1_colombia.sql
-- En VM2: mysql -u root -p < node2_london.sql
-- En VM3: mysql -u root -p < node3_japan.sql
--
-- ✅ Los datos se REPLICAN automáticamente a todos los nodos.

-- ============================================================
--  PASO 5: CREAR USUARIO DE REPLICACIÓN (ejecutar en VM1)
-- ============================================================
CREATE USER IF NOT EXISTS 'galera_user'@'192.168.1.%'
    IDENTIFIED BY 'GaleraSecure2024!';

GRANT ALL PRIVILEGES ON db_global.* TO 'galera_user'@'192.168.1.%';
FLUSH PRIVILEGES;

-- ============================================================
--  CONSULTAS GLOBALES: VER DATOS DE LOS 3 NODOS EN UNO
-- ============================================================

USE db_global;

-- Ver todos los clientes del sistema global
SELECT 'Colombia' AS nodo, id_cliente, cedula AS doc_id,
       CONCAT(nombres, ' ', apellidos) AS nombre_completo,
       correo, ciudad, estado, fecha_registro
FROM clientes_colombia
UNION ALL
SELECT 'Londres', id_cliente, national_id,
       CONCAT(first_name, ' ', last_name),
       email, borough, status, created_at
FROM clientes_londres
UNION ALL
SELECT 'Japón', id_cliente, numero_mynumber,
       CONCAT(nombre_romaji, ' ', apellido_romaji),
       correo, prefectura, estado, fecha_registro
FROM clientes_japon
ORDER BY fecha_registro DESC;

-- ---------------------------------------------------------------
-- Ver todos los productos del sistema global con moneda local
-- ---------------------------------------------------------------
SELECT 'Colombia' AS nodo, codigo_sku AS sku, nombre_producto,
       categoria, CONCAT('COP ', FORMAT(precio_cop,2)) AS precio,
       stock_disponible AS stock, activo
FROM productos_colombia
UNION ALL
SELECT 'Londres', sku_code, product_name,
       category, CONCAT('GBP ', FORMAT(price_gbp,2)),
       stock_quantity, is_active
FROM productos_londres
UNION ALL
SELECT 'Japón', codigo_jan, nombre_producto,
       categoria, CONCAT('JPY ', FORMAT(precio_jpy,0)),
       stock_disponible, activo
FROM productos_japon
ORDER BY nodo, categoria;

-- ---------------------------------------------------------------
-- Resumen de pedidos por nodo
-- ---------------------------------------------------------------
SELECT 'Colombia' AS nodo,
       COUNT(*) AS total_pedidos,
       SUM(total_cop) AS total_ventas,
       'COP' AS moneda
FROM pedidos_colombia
UNION ALL
SELECT 'Londres',
       COUNT(*),
       SUM(total_gbp),
       'GBP'
FROM pedidos_londres
UNION ALL
SELECT 'Japón',
       COUNT(*),
       SUM(total_jpy),
       'JPY'
FROM pedidos_japon;

-- ---------------------------------------------------------------
-- Verificar estado del clúster Galera
-- ---------------------------------------------------------------
SHOW STATUS LIKE 'wsrep_cluster_size';     -- Debe mostrar: 3
SHOW STATUS LIKE 'wsrep_cluster_status';   -- Debe mostrar: Primary
SHOW STATUS LIKE 'wsrep_connected';        -- Debe mostrar: ON
SHOW STATUS LIKE 'wsrep_ready';            -- Debe mostrar: ON
SHOW STATUS LIKE 'wsrep_local_state_comment'; -- Debe mostrar: Synced

-- ============================================================
--  INSERTAR DATOS DESDE CUALQUIER NODO (replicación activa)
-- ============================================================

-- Insertar cliente nuevo desde nodo Japón — se replica a Colombia y Londres
INSERT INTO clientes_japon
    (numero_mynumber, nombre_romaji, apellido_romaji, correo, prefectura, ciudad)
VALUES
    ('6789-0123-4567', 'Yuki', 'Nakamura', 'y.nakamura@mail.jp', 'Tokyo', 'Akihabara');

-- Insertar pedido nuevo desde nodo Colombia — se replica a todos
INSERT INTO pedidos_colombia
    (numero_orden, id_cliente, id_producto, cantidad, precio_unitario, metodo_pago, ciudad_destino)
VALUES
    ('COL-2024-00006', 1, 2, 1, 1850000.00, 'tarjeta', 'Bogotá');

-- ============================================================
--  MONITOREO CONTINUO DEL CLÚSTER
-- ============================================================
SELECT
    VARIABLE_NAME,
    VARIABLE_VALUE
FROM information_schema.GLOBAL_STATUS
WHERE VARIABLE_NAME IN (
    'wsrep_cluster_size',
    'wsrep_cluster_status',
    'wsrep_connected',
    'wsrep_ready',
    'wsrep_local_state_comment',
    'wsrep_flow_control_paused',
    'wsrep_received',
    'wsrep_replicated',
    'wsrep_local_commits'
)
ORDER BY VARIABLE_NAME;
