# Servidor de práctica

Un Linux pequeño para el taller. Puedes romperlo: se vuelve a crear en minutos.

Necesitas Docker con Compose (en Windows y Mac, Docker Desktop). No hace falta saber usarlo todavía; los contenedores se ven en la etapa 3.

## Encenderlo

En una terminal, dentro de esta carpeta:

```bash
docker compose up -d --build
docker compose logs
```

El último comando muestra tu usuario y tu contraseña. Entra con:

```bash
ssh -p 2222 lab@localhost
```

La primera vez pregunta si confías en el equipo: escribe `yes`. Al teclear la contraseña no se ve nada; es normal.

La página web del servidor se abre en http://localhost:8080.

## Usarlo

| Qué quieres | Comando, desde esta carpeta en tu equipo |
| --- | --- |
| Revisar tu taller | `docker compose exec taller /opt/taller/revisar.sh` |
| Apagarlo sin perder nada | `docker compose stop` |
| Volver a encenderlo | `docker compose start` |
| Empezar de cero | `docker compose down` y luego `docker compose up -d` |

Cuando empiezas de cero cambia la contraseña, y `ssh` avisa que el equipo ya no es el mismo (`REMOTE HOST IDENTIFICATION HAS CHANGED`). Aquí es lo esperado, porque acabas de crear otro. Bórralo de la lista de conocidos y entra otra vez:

```bash
ssh-keygen -R "[localhost]:2222"
```

En un servidor real ese aviso no se ignora: primero averigua por qué cambió.

`preparar.sh` contiene las respuestas. Si lo abres antes de terminar, el que pierde la práctica eres tú.
