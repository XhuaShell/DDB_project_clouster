# Project DDB Fragmentation

## Pasos de Despliegue

Instalar MariaDB + Galera en las 3 VMs ```apt install mariadb-server galera-4``` en cada máquina virtual.

Configurar 99-galera.cnf en cada nodo
Cambiar wsrep_node_name y wsrep_node_address por nodo. El wsrep_cluster_address incluye las 3 IPs.

Arrancar el clúster desde VM1 (Colombia)
galera_new_cluster solo en el primer nodo, luego systemctl start mariadb en VM2 y VM3.

Ejecutar los scripts SQL
Cada script crea su tabla en db_global. La replicación síncrona distribuye los datos automáticamente.

Verificar con wsrep_cluster_size = 3
Cualquier INSERT desde cualquier nodo se replica a los otros dos en tiempo real.
