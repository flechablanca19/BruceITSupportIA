# Automatización N8N - Primer Contacto

Workflow importable que automatiza todo el proceso de primer contacto con un cliente nuevo mediante correo Gmail, con pago obligatorio y Google Meet.

## Descripción

Este workflow cubre el flujo completo:

1. **Trigger Gmail** - Vigila correos no leídos entrantes (`is:unread -from:me`)
2. **Extraer Datos Email** - Extrae problema, contexto y urgencia del cuerpo del correo
3. **Crear Reunión Tentativa** - Google Calendar con Google Meet (conferenceData), sin asistente cliente aún, `sendUpdates: none`
4. **Enviar Solicitud Pago** - Correo al cliente con detalle de solicitud e instrucciones de pago
5. **Esperar Aprobación Pago** - `gmail sendAndWait` con aprobación humana (`approval`/`double`)
6. **Actualizar Reunión con Cliente** - Si aprueba: agrega asistente y `sendUpdates: all`
7. **Enviar Link Reunión** - Correo con link Google Meet al cliente
8. **Notificar Rechazo** - Si no aprueba: aviso al equipo, no se envía link

## Requisitos previos

### Credenciales OAuth en n8n

Este workflow usa credenciales OAuth2 para:

- **Gmail**: nodo `Gmail Trigger` y nodos `send` / `sendAndWait`
- **Google Calendar** - nodo `googleCalendar` con recurso `event` operación `create`/`update`

Para configurar:

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Crea credenciales OAuth 2.0 para escritorio
3. En n8n, añade credencial `googleApi` (usará la misma configuración para Gmail y Calendar)
4. Opcional: crea credenciales separadas si lo prefieres

### Variables de entorno `.env`

Agrega las siguientes variables a tu `.env` local (nunca commitear valores reales):

```bash
# Copiar desde .env.example y completar:
cp .env.example .env

# Configuración N8N / OAuth (opcional, solo si usas credenciales locales)
# GMAIL_OAUTH2_CLIENT_ID=tu-client-id
# GMAIL_OAUTH2_CLIENT_SECRET=tu-client-secret
# GMAIL_OAUTH2_REFRESH_TOKEN=tu-refresh-token
# GOOGLE_CALENDAR_OAUTH2_CLIENT_ID=tu-client-id
# GOOGLE_CALENDAR_OAUTH2_CLIENT_SECRET=tu-client-secret

# Configuración de timezone
N8N_TIMEZONE=America/Argentina/Buenos_Aires
```

## Importar el workflow

### Método 1: Desde la UI de n8n

1. Descarga `automation/n8n/primer-contacto-n8n.json`
2. En n8n, ve a **Workflows → Import**
3. Carga el archivo JSON
4. Configura las credenciales `googleApi` para cada nodo correspondiente
5. Activa el workflow

### Método 2: Desde CLI n8n

```bash
n8n import:workflow --input=automation/n8n/primer-contacto-n8n.json
```

### Método 3: Desde Docker n8n

```bash
docker run --rm -v $(pwd):/data docker.n8n.io/n8nio/n8n:latest \
  n8n import:workflow --input=/data/automation/n8n/primer-contacto-n8n.json
```

## Flujo del workflow

```mermaid
flowchart TD
    A[Gmail Trigger] --> B[Extraer Datos Email]
    B --> C[Crear Reunión Tentativa]
    C --> D[Enviar Solicitud Pago]
    D --> E[Esperar Aprobación Pago]
    E -->|Aprobado| F[Actualizar Reunión con Cliente]
    E -->|Rechazado| G[Notificar Rechazo]
    F --> H[Enviar Link Reunión]
    G --> I[Fin - No proceder]
    H --> J[Fin - Reunión agendada]
    
    style A fill:#e1f5fe,stroke:#01579b
    style B fill:#e1f5fe,stroke:#01579b
    style C fill:#e1f5fe,stroke:#01579b
    style D fill:#e1f5fe,stroke:#01579b
    style E fill:#e1f5fe,stroke:#01579b
    style F fill:#e1f5fe,stroke:#01579b
    style G fill:#ffe7e7,stroke:#b71c1c
    style H fill:#e1f5fe,stroke:#01579b
```

## Configuración de nodos clave

### Gmail Trigger

- **Event**: `messageReceived`
- **Simple**: `false` (para obtener el cuerpo del email)
- **Filters**: `readStatus: unread`, `q: is:unread -from:me`
- **Max Emails per Poll**: `1`

### Google Calendar - Crear evento

- **Resource**: `event`
- **Operation**: `create`
- **Calendar**: `primary` (o ID de calendario específico)
- **Start/End**: Fechas ISO con luxon (`$now` + días)
- **Additional Fields → Conference Data**: `conferenceSolution: hangoutsMeet`
- **Send Updates**: `none` (importante: no notificar al cliente todavía)
- **Summary**: Incluye problema, contexto, urgencia
- **Description**: Datos completos de la solicitud

### Gmail - sendAndWait (aprobación humana)

- **Resource**: `message`
- **Operation**: `sendAndWait`
- **Response Type**: `approval`
- **Approval Options → Type**: `double` (aprobar y rechazar)
- **Append Attribution**: `true` (incluye firma automática)
- **Send To**: `equipo@bruceitsupportia.com` (o aprobador designado)

### Google Calendar - Actualizar evento

- **Operation**: `update`
- **Event ID**: `={{ $node["Crear Reunión Tentativa"].json.id }}`
- **Update Fields → attendeesUi**: agregar asistente cliente
- **Send Updates**: `all` (notifica a todos los asistentes incluyendo al cliente)

## Validación

Antes de commitear o subir, ejecuta:

```bash
python3 scripts/check-repo.py          # JSON, SVG, enlaces, secretos
python3 scripts/check-site.py         # docs/ HTML y anclas
python3 scripts/check-web.py          # web/ paquete
python3 scripts/check-web.py --smoke  # smoke HTTP local
bash -n scripts/*.sh                  # sintaxis de scripts
py_compile scripts/*.py               # compilación Python
```

El workflow `primer-contacto-n8n.json` pasa todas las validaciones above.

## Personalización

- **Precios**: El mensaje de solicitud de pago referencia `https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose` para que el cliente solicite/proponga precios
- **Duración de reunión**: Por defecto 30 minutos, configurable en los nodos de Calendar
- **Zona horaria**: Configurable mediante `N8N_TIMEZONE` o en los nodos de Calendar
- **Email aprobador**: Cambiar `sendTo` en el nodo `sendAndWait` para designar quién aprueba
- **Etiquetas Gmail**: El workflow marca los correos como leídos tras procesar (configurable en el trigger)

## Licencia

El workflow y documentación bajo Licencia MIT. Las credenciales OAuth y secretos nunca deben commitearse.