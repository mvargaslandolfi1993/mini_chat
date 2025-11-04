# Guía de Estructura de Phoenix para Mini Chat

## 📂 Estructura del Proyecto

```
mini_chat/
├── assets/              # Frontend (CSS, JS)
│   ├── css/
│   │   └── app.css     # Estilos (Tailwind CSS)
│   └── js/
│       └── app.js      # JavaScript principal
│
├── config/              # Configuración
│   ├── config.exs      # Config compartida
│   ├── dev.exs         # Config desarrollo
│   ├── test.exs        # Config tests
│   ├── prod.exs        # Config producción
│   └── runtime.exs     # Config runtime (env vars)
│
├── lib/
│   ├── mini_chat/                    # LÓGICA DE NEGOCIO
│   │   ├── application.ex            # Arranque de la app
│   │   ├── repo.ex                   # Interfaz BD (Ecto)
│   │   ├── mailer.ex                 # Emails
│   │   │
│   │   # Aquí crearás tus contextos:
│   │   ├── accounts/                 # Contexto usuarios
│   │   │   ├── user.ex              # Schema Usuario
│   │   │   └── user_token.ex
│   │   ├── accounts.ex              # API pública Accounts
│   │   │
│   │   ├── chat/                    # Contexto chat
│   │   │   ├── room.ex              # Schema Sala
│   │   │   └── message.ex           # Schema Mensaje
│   │   └── chat.ex                  # API pública Chat
│   │
│   └── mini_chat_web/               # CAPA WEB
│       ├── router.ex                # RUTAS (como Express)
│       ├── endpoint.ex              # Punto entrada HTTP
│       ├── gettext.ex               # i18n
│       ├── telemetry.ex             # Métricas
│       │
│       ├── controllers/             # Controllers tradicionales
│       │   ├── page_controller.ex
│       │   └── page_html/
│       │       └── home.html.heex
│       │
│       ├── live/                    # LiveViews (tiempo real)
│       │   # Aquí irán tus LiveViews de chat
│       │
│       └── components/              # Componentes reutilizables
│           ├── core_components.ex   # Componentes base
│           └── layouts/             # Layouts
│
├── priv/
│   ├── repo/
│   │   ├── migrations/             # Migraciones BD
│   │   └── seeds.exs               # Datos iniciales
│   ├── static/                     # Assets compilados
│   └── gettext/                    # Traducciones
│
├── test/                           # Tests
│   ├── mini_chat/                  # Tests lógica negocio
│   ├── mini_chat_web/              # Tests controllers/views
│   └── support/                    # Helpers para tests
│
├── deps/                           # Dependencias (como node_modules)
├── _build/                         # Código compilado
│
├── mix.exs                         # Configuración proyecto (package.json)
├── mix.lock                        # Lock de versiones
├── Dockerfile                      # Docker
└── docker-compose.yml              # Docker Compose
```

## 🔑 Archivos Clave

### 1. **mix.exs** - Configuración del Proyecto
- Define dependencias (Phoenix, Ecto, Tailwind, etc.)
- Define comandos personalizados (aliases)
- Similar a `package.json` de Node.js

### 2. **lib/mini_chat_web/router.ex** - Definición de Rutas
```elixir
scope "/", MiniChatWeb do
  pipe_through :browser

  get "/", PageController, :home          # Ruta tradicional
  live "/chat", ChatLive.Index            # LiveView
end
```

### 3. **lib/mini_chat_web/endpoint.ex** - Punto de Entrada HTTP
- Configura el servidor web
- Define plugs (middleware)
- Maneja WebSockets para LiveView

### 4. **lib/mini_chat/repo.ex** - Acceso a Base de Datos
```elixir
# Queries a la BD:
Repo.all(User)              # SELECT * FROM users
Repo.get(User, 1)           # SELECT * WHERE id = 1
Repo.insert(%User{...})     # INSERT
Repo.update(changeset)      # UPDATE
Repo.delete(user)           # DELETE
```

## 🎯 Conceptos Clave de Phoenix

### **Contextos** (Contexts)
Agrupan funcionalidad relacionada. Son la API pública de tu lógica de negocio.

**Ejemplo:**
```elixir
# lib/mini_chat/accounts.ex
defmodule MiniChat.Accounts do
  def list_users(), do: Repo.all(User)
  def get_user!(id), do: Repo.get!(User, id)
  def create_user(attrs), do: ...
  def update_user(user, attrs), do: ...
  def delete_user(user), do: ...
end

# Uso desde controller:
users = Accounts.list_users()
```

### **Schemas** (Modelos)
Definen la estructura de datos y mapean a tablas de BD.

**Ejemplo:**
```elixir
# lib/mini_chat/accounts/user.ex
defmodule MiniChat.Accounts.User do
  use Ecto.Schema

  schema "users" do
    field :email, :string
    field :name, :string
    field :password_hash, :string

    has_many :messages, MiniChat.Chat.Message

    timestamps()
  end
end
```

### **Controllers**
Manejan requests HTTP tradicionales.

**Ejemplo:**
```elixir
defmodule MiniChatWeb.UserController do
  use MiniChatWeb, :controller

  def index(conn, _params) do
    users = Accounts.list_users()
    render(conn, :index, users: users)
  end
end
```

### **LiveView** (La magia de Phoenix 🪄)
Páginas interactivas en tiempo real SIN escribir JavaScript.
¡Perfecto para tu chat!

**Ejemplo básico:**
```elixir
defmodule MiniChatWeb.ChatLive do
  use MiniChatWeb, :live_view

  def mount(_params, _session, socket) do
    # Se ejecuta al cargar la página
    {:ok, assign(socket, messages: [])}
  end

  def handle_event("send_message", %{"text" => text}, socket) do
    # Se ejecuta cuando el usuario envía un mensaje
    Chat.create_message(%{text: text})
    {:noreply, socket}
  end
end
```

## 🚀 Comandos Útiles

### Dentro del container Docker:
```bash
docker exec -it mini_chat_app sh
```

### Comandos Mix:
```bash
mix deps.get                    # Instalar dependencias
mix ecto.create                 # Crear BD
mix ecto.migrate                # Correr migraciones
mix ecto.rollback               # Revertir última migración
mix phx.server                  # Iniciar servidor
mix test                        # Correr tests
mix format                      # Formatear código

# Generadores (scaffolding):
mix phx.gen.schema Chat.Message messages user_id:references:users text:text
mix phx.gen.context Chat Message messages user_id:references:users text:text
mix phx.gen.html Chat Message messages user_id:references:users text:text
mix phx.gen.live Chat Message messages user_id:references:users text:text

# Otros:
mix ecto.reset                  # Drop + Create + Migrate + Seed
mix phx.routes                  # Ver todas las rutas
iex -S mix phx.server          # Servidor con consola interactiva
```

## 📊 Flujo de una Request HTTP

```
1. Request llega → endpoint.ex
2. Router → router.ex determina qué hacer
3. Pipeline → aplica plugs (auth, csrf, etc.)
4. Controller → ejecuta acción
5. Context → lógica de negocio
6. Repo → consulta BD
7. View → renderiza template
8. Response → envía HTML
```

## 🔄 Flujo de LiveView (WebSocket)

```
1. Cliente → Evento (click, submit, etc.)
2. WebSocket → envía evento al servidor
3. LiveView → handle_event()
4. Context → lógica de negocio
5. Repo → actualiza BD
6. LiveView → actualiza assigns
7. Template → se re-renderiza automáticamente
8. WebSocket → envía diff HTML al cliente
9. Cliente → actualiza DOM (solo lo que cambió)
```

## 🎓 Recursos de Aprendizaje

1. **Documentación oficial:**
   - [Phoenix Guides](https://hexdocs.pm/phoenix/overview.html)
   - [Ecto Guides](https://hexdocs.pm/ecto/Ecto.html)
   - [LiveView Docs](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html)

2. **Tutoriales:**
   - [Phoenix Up & Running](https://hexdocs.pm/phoenix/up_and_running.html)
   - [LiveView Tutorial](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html#module-life-cycle)

3. **Ejemplos de Chat con Phoenix:**
   - Buscar "Phoenix LiveView Chat" en GitHub
   - [Phoenix Chat Example](https://github.com/dwyl/phoenix-chat-example)

## 💡 Próximos Pasos para tu Mini Chat

1. ✅ Proyecto inicializado
2. 🔜 Crear contexto `Accounts` (usuarios)
3. 🔜 Generar autenticación
4. 🔜 Crear contexto `Chat` (salas, mensajes)
5. 🔜 Implementar LiveView para chat en tiempo real
6. 🔜 Agregar PubSub para broadcast de mensajes

## 🛠️ Estructura Recomendada para Chat

```elixir
# Contextos:
Accounts        → Usuarios, Auth
Chat            → Salas, Mensajes
Presence        → Quién está online

# LiveViews:
ChatLive.Index  → Lista de salas
ChatLive.Room   → Sala de chat individual
ChatLive.Users  → Lista de usuarios online

# Channels (alternativa a LiveView):
UserSocket      → WebSocket connection
RoomChannel     → Canal de sala de chat
```

## 📌 Convenciones de Phoenix

- **Nombres de módulos:** PascalCase (`MiniChat.Accounts.User`)
- **Nombres de archivos:** snake_case (`user.ex`, `page_controller.ex`)
- **Nombres de funciones:** snake_case (`create_user`, `list_messages`)
- **Schemas:** Singular (`User`, `Message`)
- **Tablas BD:** Plural (`users`, `messages`)
- **Contextos:** Plural (`Accounts`, `Chat`)

---

¡Listo para empezar a construir tu chat! 🚀
