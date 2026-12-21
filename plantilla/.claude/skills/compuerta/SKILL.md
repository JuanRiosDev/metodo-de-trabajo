---
name: compuerta
description: Revisión y compuerta de una PR antes del merge a main, la haya hecho una sesión local, una en la nube o una persona. Usar cuando el usuario diga "pasa la compuerta", "revisa esta PR" o "¿se puede mergear?", y antes de cada merge de una ola.
metadata:
  origin: metodo-de-trabajo
  type: workflow
---

# Compuerta de una PR

Lo que separa una PR de `main`. Los scripts están junto a este archivo (`.claude/skills/compuerta/`) y
se corren con Git Bash desde el repo.

## Autorización

Mergear a `main` pide autorización escrita en la conversación (el modo automático no la toma de la
memoria). El texto de arranque de un goal la puede traer para toda PR que pase la compuerta. Siempre
con merge commit, sin push directo a `main`, sin force push y sin borrar ramas.

## Pasos

1. **Revisión**, con al menos un revisor que no haya escrito nada de la PR. Quién escribió lo dice el
   archivo de decisiones, en su encabezado y en el de cada ronda; sin ese archivo, los
   `Co-Authored-By` de los commits, y si no alcanza, el usuario.
   - Siempre `/code-review high --include-nits --include-pre-existing <pr>`, o `xhigh` si toca la
     invariante crítica de `CLAUDE.md`, auth o permisos. Sin esas opciones, los hallazgos menores y los
     bugs anteriores a la PR no salen, y no llegan a la tabla de deuda. Una lista larga puede venir
     cortada: el límite deja afuera primero a los menores.
   - Si Claude escribió algo, también la del primero de esta lista que no haya escrito nada: Fable
     (si el plan lo incluye sin gastar créditos de uso), Opus, Sonnet. Si no queda ninguno, la revisa
     una persona antes del merge.

   Ese segundo revisor es un subagente de solo lectura que trabaja sobre un clon de la rama y en
   segundo plano, con el foco en la invariante crítica si la PR la toca y en lo que la PR dice
   cerrar:
   `git clone -q --branch <rama> "$(git remote get-url origin)" <carpeta-en-el-scratchpad>`.
   Revisa `git diff origin/<base de la PR>...HEAD` y dice con qué modelo terminó: si un filtro lo pasó
   a uno que escribió la PR, la revisión se repite con el siguiente de la lista.

   Cada hallazgo, venga de quien venga, se verifica leyendo el código antes de actuar, y en ejecución
   si es de comportamiento en ejecución: una sospecha que no se reproduce no se arregla. Mirá también
   `git diff --stat`: tokens, reportes de cobertura y builds no van.
2. **Qué bloquea:** un Crítico, un Alto, o un Medio que rompe lo que la PR cierra. El resto va a la
   tabla de deuda de `ROADMAP.md`, con su motivo en el `*-decisiones.md` de la tarea.
3. **Rondas:** el arreglo de lo que bloquea va en una PR apilada (`<ID>.1`) sobre la rama de la PR,
   con su ficha de revisión (skill `escribir-ficha`), con **tope de dos rondas**. Lo que deja la
   segunda lo arregla quien coordina en una `<ID>.3`, sumando su modelo al archivo de decisiones, o va a
   la deuda.
4. **Combinación con `main`**, sin checkout ni worktree (los hooks de git del repo pueden correr al
   cambiar de rama, también dentro de un worktree):
   `bash .claude/skills/compuerta/combinacion.sh <rama> <carpeta-en-el-scratchpad>`. Imprime el
   árbol combinado: anotalo. La primera vez, instalá las dependencias en esa carpeta y copiá los
   `.env` del repo sin imprimirlos.
5. **Batería** sobre esa carpeta:
   `bash .claude/skills/compuerta/compuerta.sh <carpeta> <carpeta-de-logs>`, con los pasos de
   `compuerta.pasos` (los del CI, con la integración dos veces). Una sola batería a la vez.
6. **El sistema levantado** (como dice `CLAUDE.md`), si la PR toca el arranque o lo que ve el usuario.
7. **CI**, si el repo lo tiene: dos veces en verde con
   `bash .claude/skills/compuerta/ci-doble.sh <pr>`. Si `main` se movió, actualizá la rama de la PR y
   repetí desde el paso 4.
8. **Merge** con `gh pr merge <pr> --merge --match-head-commit <sha probado>`; en una ola, en su orden.
9. **Comprobación:** `git rev-parse origin/main^{tree}` es el árbol que se probó.

El resultado va como comentario de la PR: las rondas que entraron, cada chequeo con sus números, las
variables de entorno nuevas y lo que no se probó.

## Terminada cuando

Cada paso tiene su resultado en el comentario de la PR (o su motivo para no aplicar), y el árbol de
`main` después del merge es el que se probó. Después, `ROADMAP.md` y la memoria se ponen al día.

## Trampas que ya se pagaron

- La primera batería en una carpeta nueva compila sin caché y puede dar un **falso fallo por carga**:
  repetila antes de culpar al código.
- **Dos PR sanas pueden chocar al juntarse** (una firma cambiada, el mismo archivo creado por las
  dos): por eso se prueba la combinación entera. Dos PR que tocan el mismo archivo se juntan aparte,
  mergeando `main` en la rama de una, y se revisan los archivos resueltos.
- **Cortar una batería en segundo plano** con `TaskStop` mata solo el paso en curso y el script sigue:
  buscá el proceso del script y sus hijos (`ps -ef | grep compuerta`) y matalos por PID antes de
  relanzar.
