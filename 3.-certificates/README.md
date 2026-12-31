# 3.-certificates

Este directorio almacena los certificados X.509 y la clave privada TLS utilizados para la comunicación segura (HTTPS / mTLS) entre los microservicios en Python (`client-app` y `server-app`) y con **Envoy Proxy**.

---

## 📄 Contenido del Directorio

* **`san.cnf`**: Archivo de configuración OpenSSL con extensiones SAN (*Subject Alternative Name*) y capacidad de CA básica (`CA:TRUE`).
* **`generate.sh`**: Genera una clave privada RSA 2048 y un certificado X.509 autofirmado (730 días).
* **`render-secrets.sh`**: Genera los `Secrets` de Kubernetes de `7.-k8s-manifests/` a partir de `server.crt` y `server.key`.
* **`ensure-certs.sh`**: Ejecuta los dos anteriores **solo si faltan** los archivos. Lo llaman `deploy.sh` y `ms-prepare.sh`.

> 🔐 **`server.key`, `server.crt` y los `Secrets` generados no se versionan** (están en `.gitignore`).
> Cada entorno genera su propia clave de laboratorio la primera vez que despliega. Nunca hagas commit de una clave privada, aunque sea de pruebas.

---

## 🌐 Dominios y Nombres Alternativos (SAN) Soportados

Configurados en [`san.cnf`](san.cnf):
* `DNS.1 = server`
* `DNS.2 = server.example.com`
* `DNS.3 = server.local`
* `DNS.4 = localhost`
* `DNS.5 = server.opa-ms.svc.cluster.local`
* `DNS.6 = server-app`
* `DNS.7 = server-app.opa-ms`
* `DNS.8 = server-app.opa-ms.svc.cluster.local`
* `DNS.9 = client-app`
* `DNS.10 = client-app.opa-ms`
* `DNS.11 = client-app.opa-ms.svc.cluster.local`
* `IP.1  = 127.0.0.1`

---

## 🔄 Cómo Generar / Regenerar los Certificados

Se generan automáticamente al desplegar. Para forzar una clave y un certificado nuevos (por ejemplo, para extender fechas o añadir dominios en `san.cnf`):

```bash
make certs
# equivalente a:
3.-certificates/generate.sh && 3.-certificates/render-secrets.sh
```

---

## ☸️ Despliegue en Kubernetes (Secret)

`7.-k8s-manifests/deploy.sh` aplica los `Secrets` generados (`server-tls-secret`, `server-backend-ca` y `client-secret`). Si prefieres crearlos a mano:

```bash
kubectl create secret tls server-tls-secret \
  --cert=3.-certificates/server.crt \
  --key=3.-certificates/server.key \
  -n opa-ms
```

---

## 🐍 Integración con los Microservicios Python

Los servicios [`server.py`](../4.-apps/server-app-1.0.0/server.py) y [`client.py`](../4.-apps/client-app-1.0.0/client.py) detectan automáticamente estos certificados si están en esta carpeta o montados en `certs/`:

1. **`server-app`**:
   * Usa `server.crt` y `server.key` para levantar el listener HTTPS.
2. **`client-app`**:
   * Utiliza `server.crt` como CA bundle confiable (`verify='3.-certificates/server.crt'`) al realizar peticiones HTTPS hacia el servidor.
