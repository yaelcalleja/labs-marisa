# Etapa 1: guía para quien da la capacitación

Este paquete es solo para ti: trae respuestas. Lo único que se comparte es `conjunto/repositorio-practica`.

| Qué | Dónde |
| --- | --- |
| Repositorio de práctica, con el servidor en contenedor | `conjunto/repositorio-practica` |
| Crear una VM por persona | `infra/` |
| Revisar el taller y la prueba | `en-servidor.sh` |
| Solución del laboratorio de código | `codigo/solucion` |
| Prueba de la etapa | `prueba/` |

## Antes de la sesión 1

Crea un repositorio privado y vacío, y sube el contenido de `conjunto/repositorio-practica`:

```bash
cd conjunto/repositorio-practica
git init -b main
git add .
git commit -m "Repositorio de práctica"
git remote add origin URL-DEL-REPO
git push -u origin main
```

Si ya lo habías subido con la versión anterior, copia encima `README.md`, `.gitattributes`, `taller/` y `pruebas/`, y haz un commit.

Protege `main` para que solo se cambie por merge request aprobado. Da acceso a los dos y comprueba con cada uno que `git clone` funciona desde su equipo.

## Antes de la sesión 2: un servidor de práctica por persona

Nunca uses el servidor de producción. Hay dos formas:

**Contenedor.** La más sencilla para practicar en casa, también en Windows o Mac. Cada quien sigue `taller/LEEME.md` en su copia del repositorio. Necesita Docker; Docker Desktop puede requerir licencia de pago en empresas grandes, así que revísalo si van a usar equipo de la empresa.

**VM.** En un Linux con KVM, con los mismos requisitos que el examen diagnóstico:

```bash
cd infra
./crear-vm.sh xavier
./crear-vm.sh infra
```

Cada una muestra su IP y su contraseña. `./borrar-vm.sh xavier` y otra vez `./crear-vm.sh xavier` la dejan como nueva. Si todavía existe la VM del examen diagnóstico, se llama `lab-infra`: bórrala antes de crear otra con el nombre `infra`.

Las VM solo son accesibles desde el equipo donde corren. Desde otro equipo de la misma red: `ssh -J usuario@tu-equipo lab@IP-de-la-VM`.

## Respuestas del taller

| Paso | Respuesta |
| --- | --- |
| 2 | 7 errores; el último a las 11:53 |
| 3 | `brujula`, en `archivo/2025/junio/copias/` |
| 4 | `chmod 600` en la nota |
| 5 | `chmod 755`; la palabra es `martillo` |
| 6 | `sudo chgrp taller /srv/taller/compartido/reporte.txt`; la palabra es `escalera` |

Para revisar una VM desde aquí: `./en-servidor.sh xavier taller`.

## Laboratorio de código

Usa el repositorio `practica-firmas` del examen diagnóstico. Si Xavier todavía no lo tiene, dale acceso ahora.

- Paso 1: al README le falta `python manage.py migrate`, antes de `crear_demo`.
- Pasos 4 y 5: la solución está en `codigo/solucion/documentos`. Con la vista original, sus dos pruebas nuevas fallan; con la corregida, pasan las cuatro.
- La solución también suma las descargas dentro de la base de datos. Es una mejora extra; no la exijas.

## La prueba, al iniciar la sesión 3

El enunciado es el documento "Prueba de la etapa 1". Compártelo ese día, no antes. Los dos la hacen al mismo tiempo: calcula una hora.

### Preparar la de infraestructura

Antes de que la persona entre:

```bash
./en-servidor.sh infra preparar-prueba
```

Si practica con el contenedor en su propio equipo, copia ahí `prueba/infra/preparar.sh` en ese momento y ejecútalo tú con `docker exec -i taller bash -s < preparar.sh`. Bórralo al terminar.

Los datos salen al azar cada vez. Para repetir la prueba basta volver a prepararla.

### Preparar la de código

Sobre una copia limpia de `practica-firmas`, en `main`:

```bash
./prueba/codigo/preparar.sh a /ruta/practica-firmas
cd /ruta/practica-firmas
git add .
git commit -m "Agrega una función nueva"
git push
```

La variante `a` permite renombrar un documento ajeno. La `b` permite ver y borrar uno ajeno: úsala si hay que repetir.

### Calificar

| Parte | Cómo se revisa | Pasa si |
| --- | --- | --- |
| Git | El merge request | Clonó, creó su rama, subió y revisó el del otro sin ayuda |
| Pregunta 1 | Leerla | Descarta servidor, VM y nodo, porque las demás apps funcionan; empieza por la app y sus logs, y sigue con su base de datos |
| Pregunta 2 | Leerla | Primero cambia la contraseña. Después revisa si alguien la usó, la saca del código y limpia el historial |
| Pregunta 3 | Leerla | `root` lee, cambia y ejecuta; el grupo `web` lee y ejecuta; los demás, nada |
| Infraestructura | `./en-servidor.sh infra revisar-prueba` | Los 7 puntos |
| Código | `./prueba/codigo/revisar.sh /ruta/practica-firmas su-rama` | Las 5 comprobaciones en `ok` y al menos una prueba suya que falla con la vista original |
| Explicación | 5 minutos cada quien | Dice por qué lo hizo así, no solo qué escribió |

En la pregunta 1 acepta otra respuesta si la razona. Si la app real no comparte base de datos o corre aparte, ajústala a tu entorno.

`revisar.sh` ejecuta el código de la rama en tu equipo y descarga sus dependencias. Lee antes los cambios del merge request.

Lo que no salga se practica y se repite solo esa parte. Se avanza al pasarla, no por fecha.
