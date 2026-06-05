## 1. Entrar al contenedor

En el host:

```bash id="y7m2qv"
docker exec -it galera1 bash
```

## 2. Actualizar paquetes

Dentro del contenedor:

```bash id="r4c8tn"
apt update
```

## 3. Instalar SSH

```bash id="k6x1pw"
apt install -y openssh-server
```

## 4. Crear directorio runtime de sshd

Porque en containers a veces no existe:

```bash id="z9n5fh"
mkdir /run/sshd
```

## 5. Poner contraseña a root

```bash id="j2v8md"
passwd
```

pones una contraseña cualquiera para el test.

## 6. Permitir login root (solo para pruebas)

Edita:

```bash id="q1t7rx"
nano /etc/ssh/sshd_config
```

Busca:

```text id="a4m9zc"
#PermitRootLogin prohibit-password
```

y cámbialo por:

```text id="b6w2kp"
PermitRootLogin yes
```

---

## 7. Arrancar sshd

```bash id="u3f8vn"
/usr/sbin/sshd
```

---

## 8. Verificar que está escuchando

```bash id="c5r1yl"
ss -tulpn
```

Deberías ver algo tipo:

```text id="f8q4mx"
0.0.0.0:22
```

---

## 9. Ver IP del contenedor

```bash id="w2n7pa"
ip a
```

---

## 10. Desde el host Debian

```bash id="h9x6tr"
ssh root@IP_DEL_CONTENEDOR
```
