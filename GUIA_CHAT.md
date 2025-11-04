# 💬 Mini Chat en Tiempo Real - Guía Completa

## ✅ ¿Qué hemos construido?

Un **chat en tiempo real** usando **Phoenix LiveView** con las siguientes características:

### Funcionalidades Implementadas:

1. ✅ **Mensajes en tiempo real** - Los mensajes aparecen instantáneamente sin recargar
2. ✅ **Múltiples salas** - Puedes crear/unirte a diferentes salas (rooms)
3. ✅ **Persistencia** - Todos los mensajes se guardan en PostgreSQL
4. ✅ **Autenticación simple** - Nombre de usuario temporal (sin registro)
5. ✅ **Interfaz moderna** - UI con Tailwind CSS
6. ✅ **Auto-scroll** - Los mensajes nuevos aparecen automáticamente al final

---

## 🗂️ Archivos Creados/Modificados

### 1. **Base de Datos**

#### **Migración: `priv/repo/migrations/20251104180139_create_messages.exs`**
```elixir
create table(:messages) do
  add :username, :string, null: false
  add :content, :text, null: false
  add :room, :string, default: "lobby", null: false
  timestamps(type: :utc_datetime)
end

create index(:messages, [:room])
create index(:messages, [:inserted_at])
```

**¿Qué hace?**
- Crea la tabla `messages` con 3 campos principales
- Índices para búsquedas rápidas por sala y fecha

#### **Schema: `lib/mini_chat/chat/message.ex`**
```elixir
schema "messages" do
  field :username, :string
  field :content, :string
  field :room, :string, default: "lobby"
  timestamps(type: :utc_datetime)
end
```

**¿Qué hace?**
- Define la estructura del mensaje en Elixir
- Validaciones: username (2-20 chars), content (1-500 chars)

---

### 2. **Lógica de Negocio**

#### **Contexto: `lib/mini_chat/chat.ex`**

Funciones principales:

```elixir
# Obtener mensajes de una sala
Chat.get_recent_messages("lobby", 50)

# Crear un mensaje
Chat.create_message(%{
  username: "Juan",
  content: "Hola!",
  room: "lobby"
})

# Suscribirse a una sala (PubSub)
Chat.subscribe("lobby")

# Broadcast un mensaje a todos
Chat.broadcast_message({:ok, message}, :new_message)
```

**¿Qué hace?**
- Encapsula toda la lógica de mensajes
- Maneja consultas a la BD
- Gestiona PubSub para tiempo real

---

### 3. **Interfaz Web**

#### **LiveView: `lib/mini_chat_web/live/chat_live.ex`**

**Ciclo de vida:**

1. **`mount/3`** - Se ejecuta al cargar la página
   - Suscribe al PubSub de la sala
   - Carga mensajes recientes
   - Inicializa el formulario

2. **`handle_event/3`** - Cuando el usuario envía un mensaje
   - Valida y guarda en BD
   - Hace broadcast a todos en la sala
   - Limpia el formulario

3. **`handle_info/2`** - Cuando llega un mensaje nuevo vía PubSub
   - Actualiza la lista de mensajes automáticamente

4. **`render/1`** - Renderiza el HTML del chat

**Componentes del template:**
- Header con nombre de sala y usuario
- Área de mensajes con scroll automático
- Formulario de envío

#### **Página de Inicio: `lib/mini_chat_web/controllers/page_html/home.html.heex`**

Un formulario simple para:
- Ingresar nombre de usuario
- Elegir sala (o ir al lobby)
- Botones de acceso rápido a salas populares

#### **JavaScript Hook: `assets/js/app.js`**

```javascript
Hooks.ScrollToBottom = {
  mounted() {
    this.scrollToBottom()
  },
  updated() {
    this.scrollToBottom()
  },
  scrollToBottom() {
    const container = document.getElementById("messages-container")
    if (container) {
      container.scrollIntoView({ behavior: "smooth", block: "end" })
    }
  }
}
```

**¿Qué hace?**
- Auto-scroll al final cuando llegan mensajes nuevos

---

### 4. **Rutas: `lib/mini_chat_web/router.ex`**

```elixir
scope "/", MiniChatWeb do
  pipe_through :browser

  get "/", PageController, :home
  live "/chat", ChatLive              # Redirige a /chat/lobby
  live "/chat/:room", ChatLive        # Chat con sala específica
end
```

---

## 🚀 Cómo Usar el Chat

### 1. **Acceder a la página principal**

Abre tu navegador en: [http://localhost:4000](http://localhost:4000)

### 2. **Ingresar tu nombre y entrar**

- Ingresa tu nombre de usuario (2-20 caracteres)
- Opcionalmente elige una sala
- Click en "Entrar al chat"

### 3. **URLs de acceso directo**

```
http://localhost:4000/chat/lobby      # Sala lobby
http://localhost:4000/chat/general    # Sala general
http://localhost:4000/chat/tech       # Sala tech
http://localhost:4000/chat/cualquier  # Cualquier sala
```

### 4. **Enviar mensajes**

- Escribe en el input
- Presiona Enter o click en "Enviar"
- ¡El mensaje aparece instantáneamente para todos!

### 5. **Probar tiempo real**

Abre **dos ventanas/pestañas** con diferentes usuarios:
```
Ventana 1: http://localhost:4000/chat/lobby?username=Juan
Ventana 2: http://localhost:4000/chat/lobby?username=Maria
```

Cuando Juan envía un mensaje, ¡Maria lo ve al instante! 🎉

---

## 🔧 Comandos Útiles

### Ver logs del servidor
```bash
docker logs mini_chat_app -f
```

### Ejecutar consola de Elixir
```bash
docker exec -it mini_chat_app iex -S mix
```

Dentro de la consola:
```elixir
# Crear un mensaje
alias MiniChat.Chat
Chat.create_message(%{username: "Bot", content: "Hola desde la consola!", room: "lobby"})

# Ver todos los mensajes
Chat.list_messages()

# Ver mensajes de una sala
Chat.get_recent_messages("lobby", 10)

# Ver salas activas
Chat.list_active_rooms()
```

### Acceder a la base de datos
```bash
docker exec -it mini_chat_app sh -c 'PGPASSWORD=postgres psql -U postgres -h db -d mini_chat_dev'
```

Queries útiles:
```sql
-- Ver todos los mensajes
SELECT * FROM messages ORDER BY inserted_at DESC;

-- Contar mensajes por sala
SELECT room, COUNT(*) FROM messages GROUP BY room;

-- Ver últimos 10 mensajes
SELECT username, content, room, inserted_at FROM messages ORDER BY inserted_at DESC LIMIT 10;

-- Eliminar todos los mensajes
TRUNCATE messages;
```

### Reiniciar el servidor
```bash
docker compose restart app
```

### Ver rutas disponibles
```bash
docker exec mini_chat_app mix phx.routes
```

---

## 🎯 Cómo Funciona el Tiempo Real

### Phoenix PubSub (Publish/Subscribe)

1. **Cuando un usuario entra a una sala:**
   ```elixir
   Chat.subscribe("lobby")  # Se suscribe al topic "room:lobby"
   ```

2. **Cuando alguien envía un mensaje:**
   ```elixir
   # Se guarda en BD
   {:ok, message} = Chat.create_message(attrs)

   # Se hace broadcast a TODOS los suscritos
   Chat.broadcast_message({:ok, message}, :new_message)
   ```

3. **Todos los usuarios reciben el evento:**
   ```elixir
   def handle_info({:new_message, message}, socket) do
     # Actualiza la lista de mensajes
     {:noreply, update(socket, :messages, fn msgs -> msgs ++ [message] end)}
   end
   ```

4. **LiveView actualiza el DOM automáticamente**
   - Solo envía el "diff" (diferencia) al navegador
   - No recarga la página completa
   - Súper eficiente 🚀

---

## 🎨 Personalización

### Cambiar el límite de mensajes mostrados

En `lib/mini_chat_web/live/chat_live.ex` línea 17:
```elixir
messages = Chat.get_recent_messages(room, 50)  # Cambia 50 por otro número
```

### Agregar nuevas salas por defecto

En `lib/mini_chat_web/controllers/page_html/home.html.heex`:
```html
<a href="/chat/tusala" class="px-4 py-2 ...">
  🎮 Tu Sala
</a>
```

### Cambiar la sala por defecto

En `lib/mini_chat/chat/message.ex` línea 7:
```elixir
field :room, :string, default: "tusala"  # Cambia "lobby" por "tusala"
```

### Modificar validaciones

En `lib/mini_chat/chat/message.ex`:
```elixir
def changeset(message, attrs) do
  message
  |> cast(attrs, [:username, :content, :room])
  |> validate_required([:username, :content])
  |> validate_length(:username, min: 2, max: 20)      # Ajusta aquí
  |> validate_length(:content, min: 1, max: 500)      # Ajusta aquí
  |> put_default_room()
end
```

---

## 🐛 Solución de Problemas

### El chat no actualiza en tiempo real

1. Verifica que PubSub esté corriendo:
   ```bash
   docker logs mini_chat_app | grep PubSub
   ```

2. Abre la consola del navegador (F12) y busca errores

3. Verifica la conexión WebSocket en Network > WS

### Los mensajes no se guardan

1. Verifica la conexión a la BD:
   ```bash
   docker exec mini_chat_app sh -c 'PGPASSWORD=postgres psql -U postgres -h db -d mini_chat_dev -c "SELECT COUNT(*) FROM messages;"'
   ```

2. Revisa los logs:
   ```bash
   docker logs mini_chat_app -f
   ```

### Errores de compilación

```bash
# Recompilar desde cero
docker compose down
docker compose up -d
docker logs mini_chat_app -f
```

---

## 📚 Próximas Mejoras

Ideas para extender tu chat:

### Nivel Básico:
- [ ] Agregar emojis picker
- [ ] Mostrar "usuario está escribiendo..."
- [ ] Timestamp completo (fecha + hora)
- [ ] Lista de usuarios online en la sala

### Nivel Intermedio:
- [ ] Autenticación con registro/login real
- [ ] Avatar para usuarios
- [ ] Editar/eliminar mensajes propios
- [ ] Reacciones a mensajes (👍, ❤️, etc.)
- [ ] Buscar mensajes

### Nivel Avanzado:
- [ ] Mensajes privados (DMs)
- [ ] Subir imágenes/archivos
- [ ] Notificaciones push
- [ ] Encriptación end-to-end
- [ ] Video/audio llamadas

---

## 🎓 Conceptos Aprendidos

### Phoenix Concepts:
- ✅ **Contexts**: Organización de lógica de negocio
- ✅ **Schemas**: Modelos de datos con Ecto
- ✅ **Migrations**: Cambios en la BD versionados
- ✅ **LiveView**: Páginas reactivas sin JavaScript
- ✅ **PubSub**: Sistema publish/subscribe para tiempo real
- ✅ **Changesets**: Validación de datos

### Elixir Patterns:
- ✅ **Pattern Matching**: `{:ok, message}` vs `{:error, changeset}`
- ✅ **Pipe Operator**: `data |> transform() |> save()`
- ✅ **Modules**: Organización de código
- ✅ **Functions**: `def`, `defp` (privadas)

### Web Development:
- ✅ **WebSockets**: Comunicación bidireccional
- ✅ **Real-time**: Actualización instantánea sin polling
- ✅ **Routing**: Mapeo de URLs a código
- ✅ **Templates**: Renderizado de HTML dinámico

---

## 🌟 Recursos Adicionales

### Documentación:
- [Phoenix Guides](https://hexdocs.pm/phoenix/overview.html)
- [LiveView Docs](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html)
- [Ecto Query](https://hexdocs.pm/ecto/Ecto.Query.html)

### Tutoriales:
- [Phoenix Chat Tutorial](https://hexdocs.pm/phoenix/channels.html)
- [LiveView Tutorial](https://fly.io/phoenix-files/liveview-tutorial/)

### Comunidad:
- [Elixir Forum](https://elixirforum.com/)
- [Phoenix Discord](https://discord.gg/elixir)

---

¡Felicidades! Has construido un chat funcional en tiempo real con Phoenix 🎉
