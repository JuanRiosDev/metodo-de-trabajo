# <ID> — decisiones

> Sesión de <Claude Code en la nube | Claude Code local | Codex>, modelo <modelo exacto; si cambió,
> cada uno y desde qué commit>, esfuerzo <nivel>, <AAAA-MM-DD>:
> <enlace a la sesión>. Rama `<rama>`, desde `<base>` (`<sha corto>`).
> Ficha: `.docs/tareas/<ID>-<tema>.md`.

Cada punto trae lo que se eligió y por qué. La sección final tiene lo verificado.

## 1. <Título del punto de la ficha> (D-NN)

- Lo que se hizo, con los archivos nuevos o cambiados.
- Por qué esa opción y no otra, cuando la ficha dejaba elegir.
- **Lo que queda, y por qué se acepta**, si el arreglo no cierra todo.
- Tests: <archivos de test> y qué demuestran. Si el test falla sin el arreglo, decilo: "con el código
  anterior este test falla".

## Verificado en esta sesión

- <Comando>: <resultado con números>.
- Contra el sistema levantado: <flujo>: <respuesta>.

## Sin probar

- <Lo que no se corrió o no se pudo comprobar, y por qué>.

<!-- Cada ronda de revisión suma al final:
## <ID>.<n> — <título de la ronda>
> Sesión …, cada modelo que escribió, fecha, enlace, rama y base.
(los mismos bloques: un punto por hallazgo, "verificado en esta sesión" y "sin probar") -->
