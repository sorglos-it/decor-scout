# Desarrollo

## Carpetas

| Ruta | Contenido |
| --- | --- |
| `apps/desktop/decor-scout.toc` | lo que carga el juego, en este orden |
| `apps/desktop/VERSION` | el número de versión, el mismo que `## Version` en el TOC |
| `apps/desktop/Core.lua` | comando de chat, cuándo se busca |
| `apps/desktop/classes/Locale.lua` | búsqueda de textos; si falta uno, se usa el inglés |
| `apps/desktop/classes/SourceText.lua` | lee los vendedores, sus precios y sus requisitos del texto de procedencia del catálogo |
| `apps/desktop/classes/VendorNeeds.lua` | lo que piden los vendedores por un adorno además de su texto; solo datos, su cabecera los explica |
| `apps/desktop/classes/VendorSpots.lua` | dónde están los vendedores y lo que los textos no dicen de ellos; solo datos, su cabecera los explica |
| `apps/desktop/classes/Requirements.lua` | comprobación de moneda, objeto, misión, reputación, logro y clase, orden de la lista |
| `apps/desktop/classes/Scanner.lua` | búsqueda en el catálogo, los vendedores de cada adorno, los lugares donde compra una sola facción, agrupación por vendedor |
| `apps/desktop/classes/Waypoint.lua` | el camino hasta un vendedor: sigue un adorno y dirige hacia él la navegación del propio juego, o toma el lugar de `VendorSpots.lua`; además, un punto de ruta de TomTom si TomTom está instalado |
| `apps/desktop/views/VendorList.lua` | la ventana, las filas y la descripción |
| `apps/desktop/views/TrackerEntry.lua` | la entrada debajo del rastreador de objetivos del juego para un vendedor al que el juego no lleva |
| `apps/desktop/lang/` | textos en inglés, alemán, francés, italiano y español |
| `apps/desktop/tests/` | pruebas sin el juego y `mutate.py`, que introduce fallos; no se copia al juego |
| `tools/install.ps1` | copia el addon al juego |
| `tools/icons/logo.py` | dibuja `assets/logo.png`, la imagen de la página del proyecto (necesita `python -m pip install pillow`) |
| `docs/curseforge.md` | el texto de la página del proyecto en CurseForge, en inglés y alemán |
| `.github/workflows/release.yml` | sube una versión a CurseForge y GitHub cuando se hace push de su etiqueta |
| `.pkgmeta` | lo que va en el ZIP de esa subida |

## Pruebas

Se ejecutan sin el juego, con Lua 5.1 a través de Python. Una sola vez:

```powershell
python -m pip install lupa
```

Después, desde la carpeta del repositorio:

```powershell
python apps\desktop\tests\run.py
```

`run.py` comprueba primero los archivos:

- todos los archivos del TOC existen y todos los archivos del addon están en el TOC,
- ningún archivo empieza con una marca de orden de bytes,
- `## Version` en el TOC es igual a `VERSION` y empieza por la versión más reciente del juego bajo
  `## Interface`,
- los cinco archivos de idioma tienen las mismas claves y los mismos marcadores (`%d`, `%s`) en el mismo
  orden,
- todos los archivos de idioma menos el inglés no hacen nada en un cliente en inglés; el español también se
  carga con `esMX`,
- todos los textos que usa el código existen en inglés, y todos los textos ingleses se usan; el nombre de una
  misión oculta (`QUEST_<number>`) se usa si `VendorNeeds.lua` contiene su número, y el de un vendedor que
  ningún texto nombra (`VENDOR_<number>`), si lo contiene `VendorSpots.lua`,
- en cada idioma del cliente, la palabra para edificio del archivo de idioma convierte la línea de edificio de
  la ciudadela de ese idioma en un requisito que no se puede comprobar,
- en inglés, francés y español, los nombres de facción que los textos del juego escriben con un artículo que
  la lista de reputación no lleva se encuentran sin él,
- existe la función que el TOC nombra para el botón de addons junto al minimapa,
- el TOC nombra el addon en cada idioma del cliente igual que su ventana (`## Title`, `## Title-deDE`, etc.).

Después ejecuta todos los casos de `tests/test_*.lua`, cada uno en un estado de Lua nuevo con `wow-stub.lua`
(un pequeño sustituto del juego), los archivos del addon en el orden del TOC y el archivo de prueba; un
archivo de prueba que ni siquiera se carga cuenta como un fallo y se muestra con su error. Lua se ejecuta con
la configuración regional C, como en el juego: los bytes por encima de 127 no son letras, espacios ni signos
de puntuación (Windows los cambiaría en `lower()` y `%s`). De la ventana se prueba sin el juego lo que hace un
clic y lo que dice la descripción de una fila, no su aspecto; de la entrada debajo del rastreador de
objetivos, sus textos, a qué está anclada, qué hace un clic en ella y cuándo desaparece, no su aspecto.

Se introdujeron fallos en una copia del código, de uno en uno, y las pruebas los detectaron todos. Están en
`tests/mutate.py`. Ejecútalo desde una copia local de `apps/desktop`:
`python tests/mutate.py <esa copia> <carpeta de trabajo vacía>`. Primero ejecuta las pruebas en esa copia tal
como está y se detiene si fallan; después introduce cada fallo en una copia nueva dentro de la carpeta de
trabajo y ejecuta allí las pruebas.

## Los dos archivos de datos

`VendorSpots.lua` dice dónde están los vendedores y lo que los textos no dicen; `VendorNeeds.lua`, lo que
piden los vendedores. Un addon no puede leer ninguna de las dos cosas en el juego, así que los dos archivos
los hicieron scripts que están fuera de este repositorio, a partir de:

- las tablas del propio juego de la 12.1.7 (build 71401), tal como las muestra wago.tools: los adornos y sus
  textos en cinco idiomas, los vendedores que conoce el seguimiento y sus lugares (`CollectableSourceVendor`,
  `CollectableSourceVendorSparse`, convertidos a porcentaje del mapa con `UiMapAssignment`), y las condiciones
  (`PlayerCondition`, `ModifierTree`, las tablas de renombre y de amistad),
- Wowhead: las páginas de los vendedores con sus lugares, mercancías, condiciones, nombres y los comentarios
  de los jugadores, y la galería de adornos,
- los datos del addon AllTheThings, para comparar y para encontrar condiciones que faltan en las otras
  fuentes.

Un lugar es el del propio juego si su tabla tiene uno (180 de 288 lugares); si no, el de la página del
vendedor (65) o el de la galería (12); 31 están puestos a mano, la mayoría en lugares con varias plantas y
para vendedores que ningún texto nombra. Donde se puede comparar el lugar del juego con el de la página, 132
de 134 difieren como mucho en un 1 por ciento; de los otros dos vendedores, uno camina de un lado a otro. No
se visitó a ningún vendedor para ello.

Comprobado con un sustituto del juego, con los datos de la 12.1.7, en cinco idiomas y para las dos facciones:
las listas son iguales salvo por un vendedor en francés (mira Limitaciones conocidas en [Cómo
funciona](how-it-works.md)), no aparece nadie que esté en un lugar de la otra facción, todos los vendedores
menos uno tienen un camino, y 899 adornos están bloqueados para un personaje que no ha hecho nada y libres
para uno que lo ha hecho todo.

Vuelve a hacer los dos archivos cuando una versión del juego traiga adornos. Hasta entonces, el addon lee esos
adornos solo por su texto.

## Textos e idiomas

En el código no hay ningún texto escrito. Cada texto tiene una clave en `lang/enUS.lua` y la misma clave en
los otros cuatro archivos. Los términos del juego siguen las palabras del propio Blizzard en cada idioma (por
ejemplo Decor, Dekoration, Adorno, Decorazione, Élément de décoration), y también la forma en que un texto se
dirige al jugador: en alemán `Ihr`, en francés `vous`, en italiano `tu`, en español `tú`. Las pruebas se
detienen si falta una clave o si no coincide un marcador.

## Número de versión

Cuatro partes, por ejemplo `12.1.7.2`. Las tres primeras son la versión del juego para la que está hecho el
addon, la más nueva de `## Interface` en el TOC. Solo la última parte cuenta las versiones del addon; con una
versión nueva del juego vuelve a empezar en 0. `VERSION` y `## Version` en el TOC deben ser iguales. Las
pruebas comprueban las dos cosas. Hasta la 0.1.3.0, el addon tenía números propios.

## Publicar una versión

1. Sube en uno la última parte de la versión, anótala en `CHANGELOG.md` y ejecuta las pruebas.
2. Haz las páginas de `docs/` en alemán, español, francés e italiano a partir de las inglesas.
3. Haz commit y push, y después push de la etiqueta de la versión desde la carpeta del repositorio:

   ```powershell
   git tag "v$(Get-Content apps\desktop\VERSION)"
   git push origin "v$(Get-Content apps\desktop\VERSION)"
   ```

GitHub hace el resto, como dice `.github/workflows/release.yml`: ejecuta las pruebas, se detiene si la
etiqueta no nombra la versión de `VERSION`, crea el ZIP con el [empaquetador de
BigWigs](https://github.com/BigWigsMods/packager), lo sube a CurseForge y crea la versión en GitHub con el
mismo ZIP. CurseForge revisa cada archivo antes de que lo reciban los jugadores.

| Parte de la subida | Sale de |
| --- | --- |
| el ZIP: la carpeta `decor-scout` con el addon y la licencia | `.pkgmeta` |
| las novedades | `CHANGELOG.md` |
| versiones del juego | `## Interface` en el TOC |
| TomTom como dependencia opcional | `.pkgmeta` |

Para probarlo sin subir nada, elige **Actions**, **Release**, **Run workflow** en GitHub.

La subida necesita un entorno `curseforge` en los ajustes del repositorio en GitHub, con dos secretos:
`CF_API_TOKEN`, un [token de API](https://authors.curseforge.com/#/settings/api-tokens) del propietario del
proyecto en CurseForge, y `CF_PROJECT_ID`, el número del proyecto allí.

Lo que contiene la página del proyecto, rellenado a mano:

| Campo | Valor |
| --- | --- |
| Nombre | Decor Scout |
| Resumen | Shows which vendors still have housing decor for you, what you need before they sell it, and how to get there. |
| Descripción | todo `docs/curseforge.md`, como Markdown |
| Clase | Addons |
| Categoría principal, otra categoría | Housing, Map & Minimap |
| Licencia | MIT |
| Logotipo | `assets/logo.png` |

## Decisiones

| Decisión | Motivo |
| --- | --- |
| quién vende un adorno se lee de su texto en el juego; las listas del propio addon solo contienen lo que el juego no dice | los textos están ahí en todos los idiomas y siempre al día |
| lo que pide un vendedor además del texto del adorno sale de `VendorNeeds.lua` | aviso de un jugador: la lista mandaba a los jugadores al Comerciante Caerel por un emblema que solo vende después de una misión, y a Caydori Estrellaclara, a quien solo llegan los monjes; ninguno de los dos textos lo dice, y ninguna respuesta del juego nombra la condición de un vendedor. Lo que el propio texto del adorno nombra y el addon puede comparar no se pone. Contrapartida: los adornos que trae un parche posterior se leen solo por su texto hasta que se vuelve a hacer el archivo |
| una misión solo cuenta si la ha hecho este personaje | de las 172 condiciones de misión que contienen las tablas del juego para adornos, 147 están marcadas como válidas para toda la cuenta, y `IsQuestFlaggedCompletedOnAccount` dice entonces que sí. Sin embargo, de diciembre de 2025 a mayo de 2026 hay jugadores que cuentan que los vendedores se niegan, y los maestros de juego lo llaman un error; otros sí pudieron comprar. Ir para nada es justo de lo que se quejó el usuario, así que el motivo nombra al otro personaje. Contrapartida: donde el vendedor sí vendería, el addon dice que no. Una misión vale para toda la cuenta (`account` en `VendorNeeds.lua`): abre el lugar del vendedor, sin importar qué personaje la hizo |
| un vendedor oculto para una clase bloquea para esa clase | Val'zuun ya no aparece para los pícaros, según cuentan jugadores entre diciembre de 2025 y diciembre de 2026; uno de ellos todavía lo ve con uno de sus varios pícaros. `notclass` en `VendorNeeds.lua` |
| la lista se muestra una vez más 2 segundos después de una búsqueda | el juego solo envía el nombre de una misión después de que se le pida; hasta entonces, el motivo muestra el número de la misión |
| los vendedores que solo atienden a la otra facción no aparecen: nueve lugares por su identificador de área en `Scanner.lua`, vendedores sueltos en otros sitios por `side` en `VendorSpots.lua`; los adornos que solo venden ellos cuentan como «en otro sitio» | aviso de un jugador: la lista mezclaba a los vendedores de las Costas del Ventajo y del Punto de la Fundadora. El juego no puede decidirlo ahí: su tabla marca a casi todos los vendedores de las dos zonas para las dos facciones. Los nombres de los lugares salen del juego (`C_Map.GetAreaInfo`). `C_Housing.DoesFactionMatchNeighborhood` no ayuda: pregunta por un vecindario, no por un vendedor ni por una zona |
| un adorno está en todos los vendedores que nombra su texto; el seguimiento del juego solo cuenta cuando el texto no nombra a nadie | aviso de un jugador: faltaban vendedores. La lista tomaba el único vendedor que el seguimiento nombra para un adorno, y no nombra a ninguno en 227 adornos cuyo texto nombra a uno. Con los datos de la 12.1.7, un personaje sin ningún adorno ve ahora 242 vendedores en lugar de 170 con la Horda y 250 en lugar de 182 con la Alianza. El seguimiento también nombra a visitantes y vendedores de prueba, como T.J. Calderilla en las Puertas de Forjaz, y para un adorno a un niño que no vende nada. Aun así, se le pregunta por todos los adornos: el clic necesita saber adónde lleva el juego |
| los adornos que tiene el jugador siguen en sus vendedores por su nombre, y la línea de estado cuenta los vendedores en los que no falta nada | aviso de un jugador: faltaba en la lista un adorno que vende el Coleccionista Xorik. Lo más probable es que el jugador ya lo tuviera: el juego lo da por una misión, también por una de hace mucho. En la 12.1.7 eso pasa con 262 adornos, y los vendedores venden 260 de ellos; la lista los omitía sin decir nada. Para los nombres, la búsqueda pide el catálogo entero, y ya no solo lo que el filtro del juego llama no conseguido. Los vendedores en los que no falta nada no tienen fila, porque la lista es para comprar |
| el camino hasta un vendedor al que el juego no lleva sale de `VendorSpots.lua`, sin seguimiento | seguir un adorno lleva al único vendedor que el juego nombra para él. Una línea del archivo contiene adornos, no nombres: `decor, n` es el vendedor número n que nombra el texto de ese adorno, lo que vale en todos los idiomas. Contrapartida: un parche que mueve a uno de esos vendedores o trae uno nuevo necesita un archivo nuevo |
| un vendedor así tiene una entrada del propio addon debajo del rastreador de objetivos del juego | aviso de un jugador: un clic así ya no ponía nada debajo de las misiones. Seguir un adorno del vendedor no es una solución: con los datos de la 12.1.7, el rastreador nombraría a otro vendedor, otro lugar o ninguno con 26 vendedores para la Horda y 35 para la Alianza, y de 56 y 55 no conoce ningún adorno. La entrada no es un módulo del rastreador: el juego actualiza sus módulos en una sola pasada junto con las misiones, y el código de un addon en esa pasada puede bloquear en combate los botones de los objetos de misión. Por eso solo sigue al rastreador, por su fondo y con hooks en `OnShow`, `OnHide`, `SetCollapsed` y `UpdateSystem`. Mientras el rastreador está vacío, la entrada toma en su lugar el ancla de la columna derecha del juego: el juego solo coloca el rastreador cuando se llena, y una columna vacía no tiene anchura de la que colgar nada. Contrapartida: debajo de un rastreador que ocupa toda la altura de la pantalla, no se ve |
| un clic en esa entrada es un clic en su vendedor en la ventana | aviso de un jugador: no se podía hacer clic en la entrada. En la lista del propio juego, el nombre abre el mapa y la marca de al lado guía; aquí guían los dos, porque habría que explicar un segundo significado |
| sin TomTom, un lugar así se convierte en una marca en el mapa del juego; el chat solo lo da si el mapa no admite marcas | la navegación del propio juego lleva a su marca. Contrapartida: el juego solo admite una marca, así que la del addon sustituye a la del jugador; que el juego guíe hasta allí no está probado |
| los vendedores que ningún texto nombra tienen su nombre en los archivos de idioma (`VENDOR_<number>`) | ninguna respuesta del juego le da a un addon el nombre de una criatura que no ha encontrado |
| el addon se llama Decor Scout y se abre con `/decorscout`; su carpeta y este repositorio son `decor-scout` | CurseForge ya tiene un Housing Vendor, que se abre con `/hv`, y un Decor Vendor, que estaba entero dentro del nombre anterior a este, Missing Decor Vendors. CurseForge quiere nombres que se distingan, y con dos addons en un mismo comando el juego elige cualquiera de los dos. El nombre es el mismo en todos los idiomas, en la ventana y en la página del proyecto; hasta la 0.1.2.1, los otros cuatro tenían títulos propios. `/hv`, el primer comando, sigue funcionando, pero si otro addon lo tiene, se lo queda ese: `Core.lua` lo pone en la `hash_SlashCmdList` del juego, donde los demás lo sobrescriben. La carpeta sigue al nombre, porque los mensajes de error del juego muestran la carpeta; hasta la 0.1.2.0 era `housing-vendors` |
| el oro no se comprueba | deseo del usuario; el oro rara vez es el límite |
| un requisito o precio que no se puede comprobar cuenta como si faltara | en caso de duda, el lado más seguro: la lista dice que no, y el jugador puede ir a mirar de todos modos |
| un clic lleva a cualquier vendedor de la lista, también si no se puede comprar nada; el chat nombra entonces el primer motivo | deseo del usuario, que tampoco quería una frase que lo dijera; la fila y la descripción nombran lo que falta antes del clic |
| un clic vuelve a comprobar | las monedas, los objetos, la reputación, los logros y las festividades pueden cambiar después de la búsqueda |
| solo se busca mientras la ventana está abierta | ninguna carga para el juego cuando nadie mira |
| sin actualización en directo mientras la ventana está abierta, sin guardar la posición de la ventana | nadie lo ha pedido; abrir la ventana o **Buscar de nuevo** muestra el estado actual |
| los datos de vendedores que faltan se vuelven a pedir con un temporizador (2 segundos, 3 veces) | funciona sin saber qué evento del juego avisa de los datos; no probado en el juego |
| TomTom es opcional, la navegación del juego se activa con cada clic en un vendedor al que lleva el juego | la navegación del propio juego funciona sin TomTom y lleva a otros continentes, donde la flecha de TomTom no puede |
| un lugar con texto de punto de ruta no se le da a TomTom | es una parada en el camino, como un portal |
| las etiquetas se comparan con las palabras del propio juego, sin distinguir mayúsculas y minúsculas | lo mismo en todos los idiomas; también cuentan compuestos alemanes como `Weltquest` |
| los logros se buscan por su nombre en la categoría que nombra el texto y después en una categoría cuyo título contiene sus palabras o cuyas palabras están en ella; una categoría que la ventana muestra sin ese logro bloquea, y con una que no muestra cuentan todos los logros con ese nombre | el texto no da ningún número de logro. La ventana no muestra los logros de la otra facción ni los ocultos, así que no debe decidir uno del mismo nombre en otra categoría: el español `¡A la mar!` está en Battle for Azeroth para una facción y en la ciudadela para la otra. Algunos textos escriben una categoría a su manera (`The War Within` por `War Within`, `Dungeons von Legion`); palabras enteras, para que el alemán `Berufe` no contenga `Ruf`. Comprobado con los datos de la 12.1.7 en cinco idiomas, para las dos facciones: ninguna coincidencia equivocada entre los requisitos cuyo logro los datos nombran una sola vez en su categoría. Cinco requisitos de vendedores de la Horda en Zuldazar nombran un logro que la Alianza tiene con el mismo nombre en la misma categoría, y el addon no podría distinguirlos; a un personaje de la Alianza no le aparecen esos vendedores |
| los nombres de los logros se comparan solo por letras y cifras | los textos franceses escriben un guion donde la lista de logros escribe dos puntos. Solo con minúsculas no se encontraban 62 de 242 nombres franceses; con letras y cifras faltan de 1 a 8 de 254 ofertas por idioma |
| los logros se leen de las filas que muestra la ventana de logros, más todos los pasos de cada serie | la ventana muestra una serie como una fila, cualquier paso suyo puede ser un requisito, y el índice más allá de esas filas no está documentado |
| entre los logros que deja la categoría, va primero el que está escrito exactamente así; letras y cifras solo si no hay ninguno | el italiano tiene dos logros cuyos nombres solo se diferencian en las mayúsculas y minúsculas |
| los logros se vuelven a leer después de que consigas uno que no contienen, y una vez cuando llega la lista de logros de la cuenta | un clic justo después de conseguir uno oculto debe verlo. Leerlos cuesta un fotograma largo (de 80 a 130 ms de Lua con los datos de la 12.1.7, medido sin el juego), así que un logro que ya contienen no hace que se vuelvan a leer. La lista puede llegar después de la primera comprobación |
| los nombres de facción se comparan sin distinguir mayúsculas y minúsculas ni espacios de no separación; un nombre que la lista no conoce se prueba una vez más sin un artículo inicial de los archivos de idioma; un nombre que está dos veces en la lista de reputación debe dar la misma respuesta en las dos | los textos franceses escriben algunos nombres en minúscula (`concordat de Valdrakken`); los alemanes escriben un espacio de no separación donde la lista escribe un espacio (`Schwarzmeer AG`), y la lista francesa escribe algunos nombres con uno. Algunos textos ponen un artículo delante de un nombre que la lista escribe sin él (`The Golden Lotus`, `Les Souffrenuit`, `Los Defensores del Honor`): 15 ofertas en la 12.1.7. `Cártel Pantoque` está dos veces en la lista |
| un clic que no fija ningún punto de ruta, porque no se conoce ningún lugar, quita el último del addon | ninguna flecha debe llevar a un vendedor distinto del último en el que se hizo clic |
| el addon termina la navegación del juego que activó, también si llevaba a un adorno que sigues tú; recuerda lo que activó con el último clic, no quién lo activó por última vez | un clic puede llevar a un adorno que ya sigues; aun así, su flecha debe terminar con el siguiente clic que lleve a otro sitio. Para saber quién la activó por última vez harían falta los eventos de guía del juego, no probados en el juego, y un error ahí dejaría puesta la flecha del addon. Contrapartida: un seguimiento o una navegación que activó el addon y que tú quitas y vuelves a poner termina con su siguiente clic que lleve a otro adorno o no fije ningún punto de ruta |
| una línea de edificio de la ciudadela bloquea; su palabra está en los archivos de idioma | el vendedor solo está en ese edificio, y el addon no mira en la ciudadela; ningún texto del juego es la palabra de la etiqueta en todos los idiomas |
| con un precio de festividad, la línea de festividad del texto se deja al calendario | los textos de la Fiesta de la Cerveza dicen `Solo puede comprarse durante la Fiesta de la Cerveza`, justo lo que comprueba el calendario; la línea por sí sola bloquearía el adorno todo el año |
| un logro cuenta para todos los vendedores de su adorno | pertenece al adorno; en 10 textos solo lo nombra el primero de varios vendedores |
| las líneas de misión y de rango de renombre solo cuentan para los adornos que `VendorNeeds.lua` no contiene, y entonces bloquean | un addon no puede ver una misión por su nombre. Donde se conoce la condición del vendedor, la línea no añade nada: en 99 adornos nombra una caza del tesoro que los vendedores no piden. Contrapartida: un adorno de un parche posterior con una línea así no cuenta como comprable, tampoco si la misión es solo otra forma de conseguirlo |
| una entrada de `VendorNeeds.lua` vale para todos los vendedores de su adorno, menos para aquellos cuya línea en `VendorSpots.lua` lo tiene como `free` | se conocen tres adornos cuyos vendedores piden cosas distintas; no merece la pena poner por eso el nombre de un vendedor en cada entrada |
| las líneas de festividad y de la tienda, los vendedores del Paseo en el tiempo y los comerciantes de proyectos bloquean | un addon no puede ver cuánto es «justo antes» de una festividad, qué has comprado en la tienda ni qué Paseo en el tiempo o qué proyecto está en marcha; el lado más seguro |
| los vendedores de festividades se reconocen por su precio y se comprueban con el calendario | solo los vendedores de festividades aceptan Copos de nieve encantados, Fichas para la Fiesta de la Cerveza y Dulces de Halloween. La festividad se reconoce por su identificador y por sus iconos del calendario, que comparten sus copias regionales. Contrapartida: el calendario se carga cuando se le pide, así que la primera búsqueda después de entrar en el juego puede mostrarlos como no comprobables |
| los vendedores del Paseo en el tiempo se reconocen por el Distintivo del tiempo, los comerciantes de proyectos por el Cupón de la comunidad | solo ellos lo aceptan |
| un clic sigue un adorno del vendedor, primero uno que el jugador ya sigue | las marcas de mapa y el rastreador de objetivos del propio Blizzard solo piden el lugar de un vendedor para contenido que se sigue; no está probado si el juego responde con adornos que no se siguen. Un adorno que ya se sigue no ocupa otro de los 15 huecos que permite el juego |
| el chat dice que el juego guía «si conoce el camino» | el addon no pregunta al juego si conoce una ruta: `C_ContentTracking.IsNavigable` no está probado en el juego. Si no conoce ninguna, lo dice el rastreador de objetivos del juego |
| una respuesta del seguimiento sin zona solo cuenta si el texto contiene el nombre del vendedor | en la 12.1.7, los datos dan cinco vendedores sin zona para 83 adornos, y un vendedor de prueba (`Decor Z. Tauren`) como único para 19 de ellos; si aparecieran en la lista, llevarían a donde no hay nadie |
| una búsqueda lee 100 entradas del catálogo por fotograma; la lista de logros se lee en un solo fotograma | medido sin el juego con los datos de la 12.1.7, incluido el sustituto del juego: de 15 a 24 ms por fotograma durante unos 30 fotogramas, y una vez por sesión unos 20 ms más para la lista de vendedores y de 80 a 130 ms para la lista de logros. Repartir la lista entre varios fotogramas necesitaría un segundo recorrido junto al del catálogo; un fotograma largo conocido es el riesgo menor |
| la búsqueda de vendedores prueba dos números; si el texto del adorno no nombra a ninguno de los dos vendedores, solo cuenta la respuesta al número del seguimiento | el juego no documenta cuál espera; decide el texto del adorno. El número del propio adorno puede pertenecer a otro elemento de colección, cuyo vendedor mostraría la lista. Quita el otro cuando `/decorscout debug` muestre la respuesta en el juego |

## Probarlo en el juego

Ejecuta esto en PowerShell desde la carpeta del repositorio. Cambia la ruta si tu juego está instalado en otro
sitio.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

El script copia `apps\desktop` en `...\Interface\AddOns\decor-scout`, sin la carpeta `tests` ni el archivo
`VERSION`, y quita de esa carpeta los archivos que ya no pertenecen al addon. No se toca nada más en `AddOns`.
Se detiene con un mensaje si la carpeta `AddOns` no existe. Para archivos modificados basta con `/reload`; un
archivo nuevo o un TOC modificado necesitan reiniciar el juego.

`/decorscout debug` muestra los contadores de la última búsqueda; mira [Solución de
problemas](troubleshooting.md).
