# llavero

Gestor de contraseñas propio ([Vaultwarden](https://github.com/dani-garcia/vaultwarden),
compatible con las apps de Bitwarden) en el VPS.

```
docker-compose.yml             # el servicio: versión fija, solo en 127.0.0.1:8222
deploy.sh                      # lo ejecuta el VPS en cada push a main
secrets.env.example            # plantilla de secrets.env (solo la dirección)
.github/workflows/deploy.yml   # prueba que arranca con el registro cerrado y despliega
```

```
iPhone / PC ──Tailscale (HTTPS)──> tailscale serve ──> 127.0.0.1:8222 ──> vaultwarden
                                                                            └─ apps/datos/vaultwarden
```

**No lo publiques** por el túnel de Cloudflare ni con `tailscale funnel`.

## Puesta en marcha (una vez)

1. En [Tailscale → DNS](https://login.tailscale.com/admin/dns), activa MagicDNS y
   **HTTPS Certificates**. El nombre de la máquina y de tu tailnet quedará en los
   registros públicos de certificados.

2. En el VPS, mira que Tailscale no esté sirviendo ya otra cosa y anota el nombre completo:

   ```bash
   sudo tailscale serve status
   tailscale status --json | grep -m1 '"DNSName"'
   ```

3. Clona y configura (la dirección, sin el punto final):

   ```bash
   cd /home/ubuntu/apps/projects
   git clone https://github.com/vps-didac/llavero.git
   cd llavero
   cp secrets.env.example secrets.env && chmod 600 secrets.env
   nano secrets.env
   ```

4. Arranca con el registro abierto y publícalo solo dentro de Tailscale:

   ```bash
   VW_REGISTRO=true ./deploy.sh
   sudo tailscale serve --bg --https=443 http://127.0.0.1:8222
   ```

5. Abre tu dirección `https://…ts.net`, crea tu cuenta y **cierra el registro**:

   ```bash
   ./deploy.sh
   ```

   La contraseña maestra no se puede recuperar. Apúntala en papel.

6. En la cuenta, activa la verificación en dos pasos y guarda el código de recuperación
   fuera de Vaultwarden.

7. En las apps y extensiones de Bitwarden elige **servidor autoalojado** y pon tu dirección.
   Para sincronizar, el dispositivo tiene que tener Tailscale encendido.

## Antes de importar contraseñas

Espera a tener una copia **fuera del VPS** y haber probado a restaurarla. Cuando la haya:

- Exporta a CSV desde Chrome y desde Contraseñas de Apple.
- Impórtalos en la web de Vaultwarden (Herramientas → Importar datos).
- **Borra los CSV** (y vacía la papelera): llevan todas tus contraseñas sin cifrar.
- No guardes solo aquí las claves de Oracle y Tailscale.

## Datos y copias

Todo está en `/home/ubuntu/apps/datos/vaultwarden`. No copies `db.sqlite3` en caliente:

```bash
docker exec vaultwarden /vaultwarden backup     # crea db_FECHA.sqlite3, coherente
```

Una copia completa es ese archivo más `attachments/`, `sends/`, `rsa_key*` y `config.json`
si existen. Las `db_*.sqlite3` antiguas no se borran solas.

## Actualizar

Cambia la versión y el `sha256` de la imagen en `docker-compose.yml` con una PR. Conviene
estar al día: mira las [versiones](https://github.com/dani-garcia/vaultwarden/releases).
