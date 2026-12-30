# Solución de problemas

En el juego aún no se ha visitado a todos los vendedores. Si algo no funciona o falta un vendedor, escribe
`/decorscout debug` y envía las líneas que muestra, junto con una descripción, como
[issue](https://github.com/sorglos-it/decor-scout/issues).

## Un adorno o un vendedor no está en la lista

Mira primero si ya tienes el adorno. Basta con una unidad, aunque nunca lo hayas comprado: el juego te da uno
por muchas misiones y logros, incluso por los que hiciste hace mucho.

- Pasa el ratón por encima del vendedor: `Ya tienes: ...` nombra los adornos, hasta 12; el resto solo se
  cuenta.
- El vendedor no tiene ninguna fila: puede que ya tengas todo lo suyo. La línea de estado cuenta esos
  vendedores, por ejemplo `Vendedores de los que ya lo tienes todo: 9.`
- En el catálogo de adornos del propio juego, pasa el ratón por encima del adorno: si pone
  `Total en propiedad: 1 (colocados: 0, en almacenamiento: 1)` o un número mayor, ya lo tienes.

## Mensajes de la línea de estado

| Mensaje | Significado | Qué hacer |
| --- | --- | --- |
| `Buscando en el catálogo... 40%` | la búsqueda está en marcha | espera |
| `Vendedores: 12, adornos que te faltan: 154.` | la búsqueda ha terminado | nada |
| `..., aún cargando: 30.` | el texto de 30 adornos no nombra a ningún vendedor, y el juego aún no ha dicho de dónde salen; el addon vuelve a buscar por sí solo, hasta 3 veces | espera o pulsa **Buscar de nuevo**. Si el número no baja, mira lo que se dice de la búsqueda de vendedores en [Cómo funciona](how-it-works.md), Limitaciones conocidas |
| `Vendedores de los que ya lo tienes todo: 9.` | 9 vendedores no tienen fila porque ya tienes todos los adornos suyos que conoce el addon | nada |
| `Entradas del catálogo ilegibles: 2.` | 2 entradas del catálogo han dado un error y se han saltado. Como pueden faltar en cualquier vendedor, la línea no dice entonces de cuáles lo tienes todo | `/decorscout debug` muestra el primer error; por favor, avísanos |
| `Los hogares no están disponibles en esta versión del juego.` | al juego le falta el catálogo de adornos o el seguimiento de colecciones | usa World of Warcraft Retail, parche 12.0.5 o posterior |
| `El catálogo de adornos no ha respondido. Inténtalo de nuevo en un momento.` | no ha habido respuesta en 10 segundos | pulsa **Buscar de nuevo** |

## El mensaje de una lista vacía

| Mensaje | Significado | Qué hacer |
| --- | --- | --- |
| `Aquí aparecen los vendedores de adornos que te faltan.` | no se ha encontrado ningún vendedor | puede que tengas todos los adornos que venden los vendedores, o que los datos aún se estén cargando: pulsa **Buscar de nuevo** |

## Mensajes del chat

Cada línea empieza por `Decor Scout:` en azul; en la tabla no se pone.

| Mensaje | Significado | Qué hacer |
| --- | --- | --- |
| `Punto de ruta fijado: Jorid (Dornogal).` | TomTom tiene el punto de ruta o, sin TomTom, el mapa del juego tiene una marca. También te guía la navegación del propio juego, si conoce una ruta, salvo si tienes TomTom y el juego no conoce ningún camino hasta el vendedor: entonces solo guía TomTom. Si no conoce ninguna ruta, su rastreador de objetivos dice `Ruta no disponible`. La flecha de TomTom se ve mientras estás en el continente del vendedor y fuera de estancias | sigue la flecha de TomTom, y la del juego si muestra una |
| `El juego te guía hasta Jorid (Dornogal) si conoce el camino.` | TomTom no está instalado o el juego no le ha dado un lugar a TomTom; la navegación del propio juego te guía si conoce una ruta. Si no conoce ninguna, su rastreador de objetivos dice `Ubicación no disponible` o `Ruta no disponible` | sigue la flecha del juego. Si TomTom está instalado y esto sale con todos los vendedores, avísanos, por favor |
| `Saja'raja (Cresta Fuego Glacial): Muro de Hielo 51.4, 61.0` | TomTom no está instalado, el camino del propio juego no lleva a este vendedor y el juego no admite marcas en ese mapa. Por eso el chat te da el lugar: el nombre del mapa y después el porcentaje desde la izquierda y desde arriba | abre ese mapa y ve a ese lugar, o instala TomTom y haz clic otra vez |
| `Requiere Consejo de Dornogal: Renombre 10` u otro motivo de la tabla siguiente | hasta donde puede saber el addon, no puedes comprar nada al vendedor en el que has hecho clic. El camino hasta allí sale igualmente, en una línea aparte | mira la tabla siguiente |
| `Sin punto de ruta. Cravitz Lorent (El Frontal de la Muerte)` | el camino del propio juego no lleva a este vendedor, y el addon no sabe dónde está | busca al vendedor en esa zona y, por favor, avísanos |
| `Sin punto de ruta. Se ha alcanzado el límite de seguimiento` | ya sigues 15 elementos de colección (apariencias y adornos); las misiones y los logros no cuentan. Solo sale con vendedores cuyo lugar no conoce el propio addon | deja de seguir uno en el apartado **Colecciones** del rastreador de objetivos (Mayús + clic) y haz clic otra vez |
| `Sin punto de ruta. Este objeto no se puede rastrear` | el juego no quiere seguir este adorno | busca tú al vendedor |
| `/decorscout abre la lista. /decorscout debug muestra lo que ha encontrado el addon.` | has escrito un comando desconocido | usa `/decorscout` o `/decorscout debug` |

## Por qué no puedes comprar

El primer motivo sale en rojo en la fila del vendedor y, después de un clic, en el chat.

| Motivo | Significado | Qué hacer |
| --- | --- | --- |
| `Cantidad insuficiente de Cristales de resonancia: 300 de 750` | no tienes suficiente de esa moneda o de ese objeto. Los textos de unos pocos adornos nombran un precio más alto que el que pide el vendedor (mira Limitaciones conocidas en [Cómo funciona](how-it-works.md)) | consigue más o mira el precio en el vendedor |
| `Requiere Consejo de Dornogal: Renombre 10` | tu reputación es demasiado baja | súbela primero |
| `Requiere Granjero Fung: Amistoso (no comprobable)` | el addon no puede comparar este requisito de reputación | míralo en tu ventana de reputación |
| `Requiere el logro: La guerra en las venas` | tu cuenta no tiene este logro | consíguelo primero |
| `Requiere el logro: La guerra en las venas (no comprobable)` | el addon no ha encontrado este logro por su nombre en la categoría que nombra el texto, por ejemplo porque la ventana de logros no muestra los de la otra facción, o lo ha encontrado varias veces y solo algunos están hechos | búscalo en la ventana de logros |
| `Requiere la misión: El último mensaje del profeta` | el vendedor solo vende este adorno después de esta misión, y el personaje con el que juegas no la ha hecho | haz primero la misión |
| `Requiere la misión: El último mensaje del profeta (otro de tus personajes lo ha hecho)` | otro de tus personajes ha hecho la misión, y este no. Hay jugadores que cuentan que entonces los vendedores a menudo se niegan a vender, aunque el juego dé la misión por hecha en toda la cuenta | entra con el personaje que hizo la misión y compra con él |
| `Requiere el logro: Preparativos para la hora de la verdad (otro de tus personajes lo ha hecho)` | cada personaje consigue este logro por su cuenta, y este no lo tiene | entra con el personaje que lo tiene o consíguelo con este |
| `Requiere el tesoro: Caja fuerte con triple cierre` o `Requiere un acta de mecenazgo` | el vendedor solo vende este adorno después de que el personaje con el que juegas haya encontrado este tesoro o usado un acta de ese tipo | encuentra primero el tesoro o consigue el acta |
| `Solo para: Monje` | solo un personaje de esta clase o raza llega hasta el vendedor o puede comprar allí, por ejemplo en una sede de clase | entra con un personaje así. Para `Dracthyr` también vale ser Exaltado con las Garfas Oscuras (Horda) o las Depositarias Obsidiana (Alianza) |
| `Solo para jugadores que ya tienen uno` | este adorno venía con una promoción, y el vendedor solo vende más copias | nada: sin el primero no puedes comprarlo |
| `No para: Pícaro` | hay jugadores que cuentan que este vendedor ya no aparece para los personajes de esta clase | entra con un personaje de otra clase |
| `El vendedor pide algo más (no comprobable)` | el vendedor tiene una condición que un addon no puede ver, por ejemplo haber completado una actividad con el buscador de grupos | mira el adorno en el vendedor, su descripción nombra la condición |
| `Misión: ... (no comprobable)` | este adorno llegó con un parche posterior al 12.1.7. Su texto nombra una misión o un rango de renombre (`Renombre: ...`), y el addon no sabe si el vendedor lo pide | mira el adorno en el vendedor |
| `Tienda (no comprobable)` | un vendedor solo vende este adorno después de que lo hayas conseguido en la tienda del juego o en una promoción | si ya lo tienes de ahí, cómpralo en el vendedor |
| `Requiere el edificio: Puesto comercial (no comprobable)` o `Edificio: Estudio de Encantamiento (no comprobable)` | el vendedor está en un edificio de la ciudadela, y el addon no mira en tu ciudadela | si tienes ese edificio, ve allí |
| `Puede comprarse justo antes de Halloween (no comprobable)` | según el texto del juego, este adorno se vende poco antes de una festividad; el calendario no dice cuánto antes | ve allí poco antes de la festividad |
| `Vendedor presente solo durante su evento` | un vendedor de festividad, y según el calendario del juego su festividad no está en marcha ahora | ve allí mientras dure la festividad |
| `Vendedor presente solo durante su evento (no comprobable)` | un vendedor del Paseo en el tiempo (Distintivos del tiempo), un comerciante de un proyecto del vecindario (Cupones de la comunidad), uno de los tres adornos de los vendedores de festividades de las zonas de hogares cuyo texto no nombra ninguna festividad, el vendedor que se mueve con el Pico Onírico, o un vendedor de festividad mientras el calendario no se ha cargado, está bloqueado (en una mazmorra, banda, campo de batalla o arena, o durante un combate contra un jefe) o tiene desactivado el filtro **Festividades** | Paseo en el tiempo, proyecto: ve allí mientras esté en marcha. Festividad: activa **Festividades** en **Filtros** en el calendario del juego y haz clic después en **Buscar de nuevo** fuera de una estancia |
| `No se pudo leer el precio.` | el addon no ha encontrado el precio, así que no puede comprobarlo | mira el precio en el catálogo |

## Marcas de la descripción

| Marca | Significado |
| --- | --- |
| `No se pudo leer el precio.` | el addon no ha encontrado en el texto del adorno el precio de este vendedor, así que el adorno no cuenta como comprable |
| `(no comprobable)` | un requisito que el addon no puede comparar (reputación, un logro que no encuentra o que encuentra varias veces, una misión o un rango de renombre que solo nombra el texto, un edificio de la ciudadela, una línea de festividad o de la tienda, un vendedor del Paseo en el tiempo o de un proyecto, un calendario que no puede leer o que oculta las festividades), así que el adorno no cuenta como comprable |
| `(otro de tus personajes lo ha hecho)` | este personaje no ha hecho la misión o no ha conseguido el logro, y puede que el vendedor no quiera venderle |
| `300/750` en rojo | tienes 300 de los 750 que hacen falta |
| `Objeto 12345`, `Moneda 3008` o `Requiere la misión: 37322` en lugar de un nombre | el juego aún no ha enviado el nombre. Vuelve a pasar el ratón por encima de la fila; el motivo en rojo de la lista se actualiza después de **Buscar de nuevo** |

## Qué muestra `/decorscout debug`

Dos líneas, y una tercera si ha habido un error, cada una después de `Decor Scout:`, como todas las líneas del
addon en el chat. Los números de abajo son inventados; solo muestran el formato.

1. `Catálogo 2088, faltan 920, en vendedores 640, en otro sitio 250, cargando 30, ilegibles 0. Vendedores 85, precio ilegible 4, requisitos sin comprobar 2. Seguimiento sí, TomTom sí.`
   Cuántas entradas del catálogo han llegado, cuántas te faltan, cuántas de esas venden los vendedores,
   cuántas salen de otro sitio o aún se están cargando, cuántas entradas han fallado, el número de vendedores,
   cuántos precios y requisitos no se han podido comprobar, si el seguimiento de colecciones del juego está
   activo y si TomTom está cargado.
2. `Búsqueda de vendedores: 320 por objetivo, 320 por adorno, 0 sin confirmar.` Para cuántos de los adornos
   que te faltan el seguimiento del juego ha nombrado a un vendedor, y qué forma de preguntar ha funcionado.
   Sin confirmar: el texto del adorno no nombra a ese vendedor. Por favor, envíanos estos números: deciden qué
   forma conserva la próxima versión.
3. Solo si ha habido un error: `Primer error: ...` con el texto del primer error.
