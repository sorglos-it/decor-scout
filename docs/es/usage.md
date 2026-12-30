# Uso

## Abrir y cerrar

- Escribe `/decorscout` en el chat o haz clic en **Decor Scout** en el menú de addons que hay junto al
  minimapa.
- Para cerrar la ventana, pulsa `Esc`, haz clic en la X de la esquina o escribe otra vez `/decorscout`.
- Para mover la ventana, arrástrala por el marco. Se queda ahí hasta que te desconectas o escribes `/reload`;
  después vuelve a abrirse en el centro.

## La ventana

**Línea de estado** (arriba): durante la búsqueda muestra `Buscando en el catálogo... 40%`. Después muestra
cuántos vendedores se han encontrado y cuántos de sus adornos te faltan, por ejemplo
`Vendedores: 12, adornos que te faltan: 154.` Si el juego aún no ha dicho de dónde salen algunos adornos,
añade `aún cargando: 30`. `Vendedores de los que ya lo tienes todo: 9.` cuenta los vendedores que no tienen
fila porque allí no te falta nada.

**Lista:** una fila por cada vendedor de adornos que aún no tienes. Un adorno que venden varios vendedores
aparece en la fila de cada uno; la línea de estado lo cuenta una sola vez. Los vendedores que solo atienden a
la otra facción no aparecen: de las dos zonas de hogares, la Horda ve a los vendedores de las Costas del
Ventajo y la Alianza, a los del Punto de la Fundadora.

Un adorno ya es tuyo en cuanto tienes una unidad, aunque nunca lo hayas comprado: el juego te da uno por
muchas misiones y logros, incluso por los que hiciste hace mucho. Un adorno que sigue en tus bolsas cuenta
como si no lo tuvieras hasta que lo usas.

- Izquierda: la imagen de un adorno que vende ese vendedor.
- Primera línea: el nombre del vendedor. Sale en gris si ningún adorno de allí ha superado todas las
  comprobaciones.
- Segunda línea: la zona. Si ningún adorno ha superado las comprobaciones, en su lugar sale el motivo en rojo:
  el del primer adorno de la descripción, por ejemplo
  `Cantidad insuficiente de Cristales de resonancia: 300 de 750`.
- Derecha: cuántos de esos adornos puedes comprar ahora, por ejemplo `3 de 5 comprables`.

Primero salen los vendedores a los que más puedes comprar. Los vendedores en los que ningún adorno ha superado
las comprobaciones salen al final.

**Buscar de nuevo** (abajo a la derecha): inicia una búsqueda nueva.

## Qué muestra la descripción

Pasa el ratón por encima de una fila para ver:

- el vendedor y su zona,
- los adornos que te faltan de ese vendedor (hasta 12; el resto se cuenta, como en `y 8 más`), primero los que
  puedes comprar,
- junto a cada adorno, su precio: `750` y el icono de la moneda. En rojo y como `300/750` si no tienes
  suficiente,
- debajo de cada adorno, sus requisitos: misiones, logros, reputación y clase, en verde si los cumples, en
  rojo si no, y en gris con `(no comprobable)` si el addon no puede compararlos; esos adornos no cuentan como
  comprables. Ejemplos: `Requiere la misión: El último mensaje del profeta`, `Solo para: Monje`,
  `Requiere Consejo de Dornogal: Renombre 10 (tú: Renombre 7)`, `Requiere el logro: La guerra en las venas`.
  Si una misión solo la ha hecho otro de tus personajes, la línea añade `(otro de tus personajes lo ha hecho)`
  y sigue en rojo: puede que el vendedor no quiera venderle a este. Siempre sale en rojo
  `Solo para jugadores que ya tienen uno`: el vendedor solo vende más copias. Siempre salen en gris las líneas
  de edificio de la ciudadela, de festividad y de la tienda, los vendedores del Paseo en el tiempo y de los
  proyectos del vecindario, y las misiones o rangos de renombre que solo nombra el texto del adorno. Un
  vendedor de festividad sale en verde mientras dura su festividad, en rojo cuando no la hay y en gris cuando
  el calendario no puede saberlo (mira [Solución de problemas](troubleshooting.md)),
- `No se pudo leer el precio.` en gris, si el addon no ha encontrado el precio. Esos adornos no cuentan como
  comprables,
- en gris, los adornos de ese vendedor que ya tienes, por ejemplo
  `Ya tienes: Cuadro de mando protector maldraxxi` (hasta 12; el resto se cuenta),
- abajo del todo, `Haz clic para fijar un punto de ruta.`

El oro nunca se comprueba ni se muestra.

## Fijar un punto de ruta

Haz clic en una fila. En ese momento el addon vuelve a comprobar tus monedas, objetos, misiones, reputación,
logros y festividades, y te lleva hasta el vendedor, puedas comprar allí o no.

- La navegación del propio juego te lleva hasta el vendedor, también a otros continentes, si el juego conoce
  una ruta. Con TomTom ves además su flecha mientras estás en el continente del vendedor y fuera de estancias
  (`Punto de ruta fijado: Jorid (Dornogal).`); sin TomTom, el chat dice
  `El juego te guía hasta Jorid (Dornogal) si conoce el camino.` Cada punto de ruta nuevo de este addon
  sustituye al anterior.
- Si no puedes comprar nada allí, el chat dice primero qué te lo impide, por ejemplo
  `Requiere Consejo de Dornogal: Renombre 10`. Los adornos cuyo precio o cuyos requisitos no puede comprobar
  el addon no cuentan como comprables (mira [Solución de problemas](troubleshooting.md)).
- El camino del propio juego lleva a un solo vendedor de cada adorno. Para cualquier otro vendedor, más o
  menos uno de cada tres de la lista, el addon pone él mismo el lugar y no sigue nada: lo recibe TomTom y, sin
  TomTom, aparece una marca en el mapa del juego, que sustituye a la tuya si tenías una. Si ese mapa no admite
  marcas, el chat te da el lugar, por ejemplo `Saja'raja (Cresta Fuego Glacial): Muro de Hielo 51.4, 61.0`: en
  el mapa de Muro de Hielo, a un 51,4 por ciento desde la izquierda y a un 61,0 por ciento desde arriba.
- Para la navegación del juego, el addon sigue un adorno del vendedor, igual que cuando haces Mayús + clic en
  el catálogo de adornos: si ya sigues alguno, usa ese, porque así no ocupa otro hueco de seguimiento; si no,
  uno que puedas comprar antes que uno que no. Lo ves en el rastreador de objetivos del juego. Si haces clic
  en otro vendedor, deja de seguirlo; si el clic lleva al mismo adorno, lo mantiene. Los adornos que ya
  seguías tú antes del clic se siguen igual que antes. Un adorno que empezó a seguir el addon sigue siendo
  cosa suya, aunque quites ese seguimiento y lo vuelvas a poner: el próximo clic que lleve a otro adorno acaba
  con él (mira [Cómo funciona](how-it-works.md)).
- Si el juego no lleva hasta un vendedor, debajo del rastreador de objetivos aparece una entrada del propio
  addon con el título **Decor Scout**: el primer adorno de la descripción, el vendedor y la zona. Haz clic en
  ella o en la marca que tiene al lado, y el addon te vuelve a llevar hasta allí, igual que si haces clic en
  el vendedor en la ventana. Deja su sitio al siguiente vendedor en el que hagas clic y desaparece cuando ese
  adorno llega a tu cofre de la casa. Para quitarla tú, haz clic derecho en ella y elige **No seguim.**; su
  punto de ruta también desaparece.
- Si el juego no quiere seguir el adorno y el addon tampoco sabe dónde está el vendedor, no recibes ningún
  punto de ruta, y el addon quita el suyo anterior. El chat dice por qué, por ejemplo
  `Sin punto de ruta. Se ha alcanzado el límite de seguimiento`.

## Cuándo se busca

- cada vez que abres la ventana,
- cuando pulsas **Buscar de nuevo**,
- por sí solo mientras la línea de estado muestra `aún cargando`: a los 2 segundos, como mucho 3 veces después
  de cada apertura o de cada **Buscar de nuevo**.

Dos segundos después de la última búsqueda, la lista se dibuja una vez más, sin buscar: para entonces el juego
ya ha enviado los nombres de las misiones.

La lista no sigue los cambios mientras está abierta. Después de comprar adornos o de ganar monedas o
reputación, vuelve a abrir la ventana o pulsa **Buscar de nuevo**. Con la ventana cerrada, el addon no busca
nada.

## Comandos

| Comando | Qué hace |
| --- | --- |
| `/decorscout` | abre o cierra la ventana |
| `/hv` | lo mismo, salvo que lo use otro addon, como Housing Vendor |
| `/decorscout debug` | muestra lo que ha encontrado el addon, para informar de errores (mira [Solución de problemas](troubleshooting.md)) |
| `/decorscout` con cualquier otra cosa | muestra una ayuda breve |
