# 🚀 Prueba Rápida del Mini Chat

## ⚡ Prueba en 30 segundos

### Opción 1: Desde el navegador

1. Abre: [http://localhost:4000](http://localhost:4000)
2. Ingresa tu nombre
3. Click en "Entrar al chat"
4. Escribe algo y envía
5. Abre otra ventana/incógnito con otro nombre
6. ¡Verás los mensajes en tiempo real! 🎉

### Opción 2: URLs directas

Abre 2 pestañas con diferentes usuarios:

```
Pestaña 1: http://localhost:4000/chat/lobby?username=Juan
Pestaña 2: http://localhost:4000/chat/lobby?username=Maria
```

Cuando uno escribe, ¡el otro lo ve al instante!

---

## 🧪 Pruebas Desde la Terminal

### Ver mensajes en la base de datos
```bash
docker exec mini_chat_app sh -c 'PGPASSWORD=postgres psql -U postgres -h db -d mini_chat_dev -c "SELECT username, content, room, inserted_at FROM messages ORDER BY inserted_at DESC LIMIT 10;"'
```

### Crear mensajes de prueba
```bash
docker exec mini_chat_app sh -c 'PGPASSWORD=postgres psql -U postgres -h db -d mini_chat_dev -c "INSERT INTO messages (username, content, room, inserted_at, updated_at) VALUES ('\''Bot'\'', '\''¡Hola desde la terminal! 🤖'\'', '\''lobby'\'', NOW(), NOW());"'
```

### Ver logs en vivo
```bash
docker logs mini_chat_app -f
```

---

## 🎯 Qué Probar

### Funcionalidad Básica:
- ✅ Enviar mensajes
- ✅ Ver mensajes de otros usuarios en tiempo real
- ✅ Cambiar de sala (probar /chat/general, /chat/tech)
- ✅ Mensajes se guardan (recargar página y siguen ahí)

### Funcionalidad Avanzada:
- ✅ Abrir 3+ pestañas - todos ven los mismos mensajes
- ✅ Enviar desde una pestaña - aparece en todas
- ✅ Distintas salas no se mezclan (probar lobby vs general)
- ✅ Validaciones (nombre muy corto, mensaje vacío)

### UI/UX:
- ✅ Auto-scroll al final cuando llegan mensajes
- ✅ Tus mensajes aparecen a la derecha (azul)
- ✅ Mensajes de otros a la izquierda (blanco)
- ✅ Hora del mensaje visible

---

## 🔧 Comandos Útiles

### Reiniciar servidor
```bash
docker compose restart app
```

### Ver todas las rutas
```bash
docker exec mini_chat_app mix phx.routes
```

### Abrir consola interactiva de Elixir
```bash
docker exec -it mini_chat_app iex -S mix
```

Dentro de iex:
```elixir
# Ver todos los mensajes
MiniChat.Chat.list_messages()

# Crear mensaje
MiniChat.Chat.create_message(%{username: "Test", content: "Desde consola!", room: "lobby"})

# Ver salas activas
MiniChat.Chat.list_active_rooms()
```

### Limpiar todos los mensajes
```bash
docker exec mini_chat_app sh -c 'PGPASSWORD=postgres psql -U postgres -h db -d mini_chat_dev -c "TRUNCATE messages;"'
```

---

## ✨ ¡Listo!

Tu chat está funcionando perfectamente. Ahora puedes:

1. **Explorar el código** - Todos los archivos están documentados
2. **Personalizar** - Cambia colores, salas, validaciones
3. **Extender** - Agrega nuevas features (ver GUIA_CHAT.md)
4. **Aprender más** - Lee ESTRUCTURA_PHOENIX.md para entender la arquitectura

---

## 📞 Salas de Ejemplo para Probar

```bash
http://localhost:4000/chat/lobby       # Sala principal
http://localhost:4000/chat/general     # General
http://localhost:4000/chat/tech        # Tecnología
http://localhost:4000/chat/random      # Random
http://localhost:4000/chat/secreto     # Crea tu propia sala!
```

**Tip**: Puedes crear cualquier sala solo escribiéndola en la URL 🎯

---

¿Todo funciona? ¡Genial! 🎉

¿Problemas? Revisa: GUIA_CHAT.md > Sección "Solución de Problemas"
