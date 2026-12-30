# Cómo funciona

Lo que te falta, quién lo vende y a qué precio: todo eso sale del juego mientras juegas, en tu idioma. Lo que
el juego no le dice a un addon sale de tres listas que trae el addon, hechas con los datos de la versión
12.1.7: los lugares donde compra una sola facción (mira 2.), dónde están los vendedores y qué más venden
(mira 2. y 5.), y qué piden además de lo que dice el texto del adorno (mira 4.). En el juego, un jugador ha
visto funcionar la lista, los motivos que impiden comprar y el camino hasta un vendedor, pero no con todos los
vendedores ni en todos los casos, ni con ninguno de los vendedores que añadió la 0.1.1.0; esta página describe
lo que hace el código.

## 1. Encontrar los adornos que te faltan

Cuando se abre la ventana, el addon pide al catálogo de adornos del juego todos los adornos, conseguidos o no,
con todos los filtros del catálogo activados. Los adornos que están en tu almacenamiento, que están colocados
o que aún se pueden canjear cuentan como tuyos, igual que en el catálogo del propio juego: la descripción de
su vendedor solo los nombra, y un vendedor del que ya lo tienes todo no tiene fila, pero se cuenta. Puedes
tener adornos que nunca compraste: por muchas misiones y logros, el juego mete uno en tu almacenamiento por sí
solo, también por los de hace mucho. En la 12.1.7 eso pasa con 262 adornos, y los vendedores venden 260 de
ellos. Un adorno que sigue en tus bolsas cuenta como si te faltara hasta que lo usas y llega a tu cofre de la
casa.

La respuesta se lee en partes de 100 entradas por fotograma, para que el juego siga funcionando. La primera
búsqueda de una sesión termina con un fotograma más largo, porque el addon lee entonces la lista de logros; lo
mismo pasa con la primera comprobación después de que consigas un logro que la lista no mostraba y con la
primera después de que el juego envíe la lista de logros de tu cuenta. Si el catálogo no responde en 10
segundos, la búsqueda termina con un mensaje.

## 2. Encontrar a los vendedores

Cada adorno tiene en el catálogo un texto que dice cómo conseguirlo. Una parte de ese texto que tiene precio
corresponde a un vendedor: la línea que está encima de la zona nombra al vendedor. El adorno aparece en todos
los vendedores que su texto nombra así, de modo que un adorno que venden dos vendedores está en dos filas.

La lista de vendedores del propio addon (`VendorSpots.lua`) añade lo que los textos no dicen: 16 vendedores
que ningún texto nombra, por ejemplo los del Festival de Invierno en Orgrimmar y Forjaz, y unos 200 adornos
que vende un vendedor aunque su texto no lo nombre. También deja fuera los lugares que un texto nombra aunque
el vendedor esté en otra parte.

Para cada adorno, el addon pregunta también al seguimiento de colecciones del juego, el mismo sistema que
sigue un adorno cuando haces Mayús + clic en él en el catálogo. Nombra como mucho a un vendedor, y a ninguno
en 227 adornos cuyo texto sí nombra a uno. Por eso su respuesta solo cuenta cuando el texto no nombra a ningún
vendedor; en la 12.1.7 son 69 adornos. Una respuesta sin zona solo cuenta si el nombre del vendedor está en el
texto, porque los datos del juego dan para algunos adornos un vendedor de prueba que no está en ningún sitio.
Los adornos que te faltan y no tienen ningún vendedor cuentan como «en otro sitio», por ejemplo de misiones,
logros, botín o profesiones, o como «aún cargando» mientras el juego no haya respondido.

Solo aparecen los vendedores que atienden a tu facción; los adornos que solo venden los vendedores de la otra
facción cuentan como «en otro sitio». En nueve lugares compra una sola facción:

- **Horda:** Costas del Ventajo, Orgrimmar, Lanza de Guerra, Zuldazar
- **Alianza:** Punto de la Fundadora, Ciudad de Ventormenta, Escudo de Tormenta, Puerto de Boralus, Puertas de
  Forjaz

De los vendedores de otros lugares que atienden a una sola facción, como la Proveedora Fray en el Estrecho de
Tiragarde, lo dice la lista del propio addon. Todos los demás cuentan como abiertos para las dos.

Los adornos del mismo vendedor en el mismo lugar forman una fila.

## 3. Leer el precio y los requisitos

Solo una parte del texto del adorno que tenga precio puede ser la del vendedor: el addon toma la primera de
esas partes que nombra al vendedor; si ninguna lo nombra, la primera que nombra la zona; si tampoco la hay, la
primera de todas, siempre que todas pidan el mismo precio. Dentro de esa parte:

- **precio:** monedas y objetos con su cantidad. El oro se salta. Se entienden los separadores de miles de
  todos los idiomas (`1.500`, `1,500`, `1 500`).
- **reputación:** líneas con la forma `facción - nivel` después de la línea del vendedor, por ejemplo
  `Consejo de Dornogal - Renombre 10`. También vale la semirraya de los textos franceses, y un guion sin
  espacio delante, como lo escribe un texto español.
- **logro:** una línea cuya etiqueta contiene la palabra del juego para logro; la línea de debajo nombra la
  categoría del logro.
- **misión, rango de renombre:** una línea de misión y una línea de rango de renombre como
  `Rango 3 en los lugares de ritual`. Ninguna de las dos da un número, así que no se pueden comprobar. Solo
  cuentan para los adornos que no están en la lista del propio addon (mira 4.).
- **no comprobable:** una línea de edificio de la ciudadela como `Edificio: Estudio de Encantamiento`, una
  línea de facción después de la línea del vendedor que no tiene la forma `facción - nivel`, como una línea de
  dechado, y una línea de color sin valor como `Puede comprarse justo antes de Halloween` o `Tienda`. Si el
  precio es de festividad, una línea así (`Solo puede comprarse durante la Fiesta de la Cerveza`) se deja al
  calendario.
- **vendedor de festividad:** un precio en Copos de nieve encantados (Festival de Invierno), Fichas para la
  Fiesta de la Cerveza (Fiesta de la Cerveza) o Dulces de Halloween (Halloween). Solo los vendedores de
  festividades los aceptan, y solo están ahí mientras dura su festividad.
- **vendedor del Paseo en el tiempo, comerciante de un proyecto:** un precio en Distintivos del tiempo o
  Cupones de la comunidad. Estos vendedores solo están ahí mientras está en marcha el Paseo en el tiempo de su
  expansión o el proyecto de su vecindario, y el texto no dice cuál.

Las misiones y las demás líneas cuentan si están en la parte del vendedor o en las partes sin precio, que
hablan del adorno en general. Un logro cuenta desde cualquier parte: pertenece al adorno, y a menudo solo lo
nombra el primero de varios vendedores. Las etiquetas se reconocen por las palabras del propio juego para
logro, categoría, misión, renombre y facción, así que se leen igual en todos los idiomas. Ninguna palabra del
juego coincide en todos los idiomas con la etiqueta de los edificios de la ciudadela, por eso está en los
archivos de idioma del addon; en un idioma del juego al que el addon no está traducido, esa línea no se lee.

Si ninguna parte encaja, el precio queda sin leer y el adorno no cuenta como comprable.

## 4. Comprobar si puedes comprarlo

| Requisito | Se compara con |
| --- | --- |
| moneda | la cantidad que tiene este personaje |
| objeto | tus bolsas, tu banco, tu banco de componentes y tu banco de la banda guerrera |
| renombre (`Renombre 10`) | tu renombre con esa facción |
| nivel de reputación (`Honorable`) | tu nivel con esa facción |
| rango de amistad | tu rango con esa persona: por número, o por nombre si es tu rango actual o tienes el rango más alto |
| Alianza u Horda | tu facción. Ningún texto de los datos del juego (12.1.7) nombra una; para la facción a la que atiende un vendedor, mira 2. |
| logro | los logros de tu cuenta: se busca por su nombre, comparando solo letras y cifras, en la categoría que nombra el texto; si no está ahí, en una categoría cuyo título contiene las palabras de la del texto, o cuyas palabras están en la del texto. Si la ventana de logros muestra la categoría que nombra el texto, pero el logro no está ni en ella ni en una de esas categorías parecidas, no se puede comprobar; si la ventana no muestra esa categoría o el texto no nombra ninguna, cuentan todos los logros con ese nombre. Entre ellos va primero el que está escrito exactamente así. Cuentan todos los pasos de una serie |
| vendedor de festividad | el calendario del juego: la festividad debe aparecer en el día de hoy, y la hora actual debe estar entre su inicio y su final. Si el filtro **Festividades** del calendario está desactivado, no se puede comprobar |
| misión, de la lista del addon | las misiones que ha hecho este personaje. Si solo la ha hecho otro de tus personajes, la misión no cuenta, y el motivo lo dice. Hay una excepción: la misión que abre el lugar donde está Andu-falah-dor cuenta para todos tus personajes |
| clase o raza, de la lista del addon | las de tu personaje. Tethalash, en Valdrakken, atiende a los dracthyr y a quien sea Exaltado con las Garfas Oscuras (Horda) o las Depositarias Obsidiana (Alianza) |
| logro, renombre, rango de amistad o nivel de reputación, de la lista del addon | los tuyos, buscados por su número. `Preparativos para la hora de la verdad` (3 adornos) lo consigue cada personaje por su cuenta: si solo lo tiene otro de los tuyos, no cuenta, y el motivo lo dice |
| solo más copias, de la lista del addon | nunca se cumple: el vendedor las vende a jugadores que ya tienen uno, y el addon solo comprueba adornos que no tienes |
| edificio de la ciudadela, línea de festividad, línea de la tienda, vendedor del Paseo en el tiempo, comerciante de un proyecto, un vendedor de festividad que solo se conoce por la lista del addon, y una línea de misión o de rango de renombre de un adorno que no está en esa lista | no se puede comprobar |

**Qué piden los vendedores además del texto.** Los vendedores piden a menudo algo que el texto del adorno no
dice: el Comerciante Caerel solo vende el `Emblema de la bendición del naaru` después de la misión
`El último mensaje del profeta`, y su texto no lo dice. Ninguna respuesta del juego le nombra a un addon una
condición así. Por eso el addon trae una lista de ellas (`VendorNeeds.lua`), hecha con los datos de la 12.1.7:
716 adornos con lo que piden sus vendedores. Para los adornos de esta lista ya no cuentan las líneas de misión
y de rango de renombre del texto. Otros 99 adornos están en ella sin requisito: su texto nombra
`Caza del tesoro de adornos`, y los vendedores de las dos zonas de hogares los venden sin ella. Tres adornos,
por ejemplo la `Silla de tornillos`, necesitan una misión con un vendedor y ninguna con otro; la misión cuenta
entonces solo con el primero. Un nivel de reputación de la lista o del texto también cuenta como cumplido si
tu cuenta ya ha alcanzado Exaltado con esa facción, en el caso de las 19 facciones cuyos vendedores aceptan
ese logro en su lugar.

Un adorno se puede comprar cuando no falta nada de lo anterior. Un requisito que el addon no puede comparar
(un nombre de facción desconocido, una línea de facción que no puede leer, un rango de amistad dado por su
nombre que no es tu rango actual mientras estás por debajo del más alto, un logro que no encuentra o que
encuentra varias veces con solo algunos hechos, lo que recoge la última fila de la tabla de arriba, como un
edificio de la ciudadela, o un calendario que no se ha cargado, está bloqueado u oculta las festividades) o un
precio que no puede leer cuentan como si faltaran: el addon no llama comprable a nada que no haya podido
comprobar. La fila de un vendedor sale en gris cuando ninguno de sus adornos ha superado todas las
comprobaciones; entonces nombra el motivo del primer adorno de su descripción.

Los nombres de las facciones se comparan sin distinguir mayúsculas y minúsculas, y un espacio de no separación
se lee como un espacio. Un nombre que la lista no conoce se prueba una vez más sin el artículo inicial, porque
algunos textos escriben `The Golden Lotus` o `Les Souffrenuit` donde la lista escribe `Golden Lotus` o
`Souffrenuit`. Un nombre que en la lista de reputación corresponde a varias facciones, como `Cártel Pantoque`,
debe dar la misma respuesta para cada una; si no, no se puede comprobar. Los logros se leen en la primera
comprobación, otra vez después de que consigas uno que la lista no mostraba, y una vez más cuando el juego
envía la lista de logros de tu cuenta.

Cuando haces clic en un vendedor, la comprobación se repite con tus monedas, objetos, misiones, reputación,
logros y festividades de ese momento. Si entonces no se puede comprar nada allí, el chat nombra el primer
motivo, y el clic te lleva igualmente hasta el vendedor.

## 5. Fijar el punto de ruta

Las marcas de mapa y el rastreador de objetivos de Blizzard solo piden el lugar de un vendedor mientras se
sigue el adorno. Por eso un clic empieza a seguir un adorno del vendedor, igual que Mayús + clic en el
catálogo de adornos; después aparece en el rastreador de objetivos del juego. Un adorno del vendedor que ya
sigues tiene preferencia: no ocupa otro hueco de seguimiento, y el juego sigue como mucho 15 elementos de
colección a la vez. Si no hay ninguno, es el primero de la descripción, así que uno que puedes comprar va
antes que uno que no. El clic también dirige hacia él la navegación del propio juego, que lleva a otros
continentes y por portales si el juego conoce una ruta; si no conoce ninguna, lo dice su rastreador de
objetivos. Con TomTom, el addon pide el mapa del vendedor y el lugar de ese adorno en él, y le da las dos
cosas a TomTom. Si la respuesta aún no ha llegado, vuelve a preguntar hasta 6 veces, cada medio segundo. Un
lugar de paso, como un portal, no se le da a TomTom. Con un clic en otro vendedor, el addon deja de seguir
el adorno que seguía para el anterior y quita también su punto de ruta de TomTom; un clic que lleva al mismo
adorno lo mantiene. Un clic que no fija ningún punto de ruta también acaba con los dos, y además con la
navegación del juego que activó el addon; la navegación que activaste tú se queda. Los adornos que seguías
tú se siguen igual que antes. Hay una excepción: el addon recuerda lo que activó con tu último clic, no
quién lo activó por última vez. Si quitas ese seguimiento o esa navegación y lo vuelves a poner, tu próximo
clic en el addon que lleve a otro adorno, o que no fije ningún punto de ruta, lo termina.

El camino del propio juego lleva a un solo vendedor de cada adorno. Por eso un clic usa un adorno para el que
el juego nombra al vendedor en el que has hecho clic. Si no hay ninguno, más o menos con uno de cada tres
vendedores, el addon no sigue nada y da el lugar del vendedor de su propia lista: a TomTom o, sin TomTom, como
marca en el mapa del juego, hacia la que guía entonces la navegación del juego. Si ese mapa no admite marcas,
el chat muestra el lugar, en porcentaje desde la izquierda y desde arriba, con el nombre del mapa:
`Saja'raja (Cresta Fuego Glacial): Muro de Hielo 51.4, 61.0`. El juego solo admite una marca, así que la del
addon sustituye a la tuya. Tu próximo clic en el addon quita esa marca, a no ser que hayas puesto otra desde
entonces.

El rastreador de objetivos no puede mostrar a un vendedor así: nombra al vendedor al que lleva el juego, o no
conoce el adorno en absoluto. Por eso el addon dibuja una entrada propia debajo del rastreador, con el aspecto
y las palabras que usa el rastreador para los adornos que se siguen: el primer adorno de la descripción, el
vendedor y la zona. Mientras el rastreador está vacío, la entrada ocupa su sitio, y mientras lo tienes
minimizado, está oculta. Un clic en la entrada es lo mismo que un clic en su vendedor en la ventana.
Desaparece con el siguiente vendedor en el que haces clic, cuando su adorno llega a tu cofre de la casa,
cuando haces clic derecho en ella y eliges **No seguim.**, y con `/reload` y al desconectarte.

El lugar de la lista también se usa cuando el juego no le da ninguno a TomTom y, junto con una entrada de ese
tipo, cuando el juego no quiere seguir el adorno.

## Limitaciones conocidas

- El juego no documenta qué número espera su búsqueda de vendedores. El addon prueba dos, el número que da el
  seguimiento del juego y el del propio adorno, y se queda con la respuesta cuyo nombre de vendedor aparece en
  el texto del adorno. Si el texto no nombra a ninguno de los dos vendedores, se queda con la respuesta del
  seguimiento, y `/decorscout debug` la cuenta como sin confirmar. Del número del propio adorno por sí solo no
  se fía, porque otro elemento de colección puede tener el mismo número: sin la respuesta del seguimiento, los
  adornos cuyo texto no nombra a ningún vendedor cuentan como «aún cargando».
- Misiones hechas por otro personaje: el juego marca la mayoría de estas misiones como hechas para toda la
  cuenta, y su ventana de misiones dice entonces `Banda guerrera completa`. Aun así, hay jugadores que hablan
  de vendedores que se niegan a vender, y los maestros de juego aconsejan comprar con el personaje que hizo la
  misión. Por eso solo cuentan las misiones de este personaje. Puede que algunos vendedores te vendan sin
  ellas; el addon dice entonces que no, aunque podrías comprar.
- Vendedores del Paseo en el tiempo y comerciantes de proyectos: el addon no puede ver qué Paseo en el tiempo
  o qué proyecto del vecindario está en marcha, así que sus adornos no cuentan como comprables. No se sabe si
  algunos de los comerciantes están ahí todo el año.
- Un adorno con una línea `Tienda` (40) solo lo vende un vendedor después de que lo hayas comprado en la
  tienda del juego o conseguido en una promoción. El addon no puede verlo, así que no cuenta como comprable.
  Otros 65 adornos venían con promociones, un juego de ajedrez y peluches; sus vendedores solo venden más
  copias, así que tampoco cuentan.
- Los vendedores de festividades de las zonas de hogares, Holly Titilabrillo y Jolli Maxibum, tienen tres
  adornos cuyo texto no nombra ninguna festividad, por ejemplo la
  `Jarra tradicional de la Fiesta de la Cerveza`. No se sabe cuándo se venden, así que no cuentan como
  comprables. Tampoco la `Bolsa con broche lunar` de Celestina de la Cosecha, que se mueve con el Pico
  Onírico.
- Los vendedores de festividades se comprueban con el calendario del juego. Se carga cuando se abre la
  ventana, así que justo después de entrar en el juego pueden salir como `no comprobable` hasta que haces clic
  en **Buscar de nuevo**. En mazmorras, bandas, campos de batalla y arenas, y durante los combates contra
  jefes, el calendario está bloqueado, y ahí no se pueden comprobar. Si el filtro **Festividades** del
  calendario está desactivado, el calendario no muestra ninguna festividad, así que tampoco se pueden
  comprobar: actívalo en **Filtros** en el calendario. Una línea como
  `Puede comprarse justo antes de Halloween` no se puede comprobar: el calendario no dice cuánto antes. Si
  aparece una moneda de festividad nueva, el addon no la conoce.
- Si un vendedor está ahí en este momento (fases, cadenas de misiones, apariciones) solo lo sabe el servidor
  del juego.
- La lista del addon con lo que piden los vendedores es la de la 12.1.7; sale de datos sobre el juego, no de
  una visita a cada vendedor. Los adornos que trae un parche posterior se leen solo por su texto hasta que
  haya una versión nueva del addon, así que puede llamar comprable a un adorno antes de que puedas comprarlo.
  Si un vendedor no te quiere vender un adorno así, avísanos, por favor. Cuatro adornos piden algo que un
  addon no puede ver, por ejemplo la `Cabeza del Jinete decapitado horrorosa`, para la que hay que haber
  derrotado al Jinete decapitado con el buscador de grupos; no cuentan como comprables.
- Algunos textos nombran un precio más alto que el que pide el vendedor. En los datos del juego (12.1.7) pasa
  con el Honor en Riica y Joruh, con los Recursos de guerra en Caspio y con los Ecos de Ny'alotha en MADRE. El
  addon dice entonces que no tienes suficiente, aunque podrías comprar allí.
- Los vendedores y lugares de la lista del propio addon son los de la 12.1.7. Si un parche mueve a uno de esos
  vendedores, el punto de ruta lleva al lugar antiguo. Un vendedor que llega con un parche aparece en cuanto
  el texto de un adorno lo nombra; si el juego no lleva hasta allí, el chat dice `Sin punto de ruta.` con el
  nombre y la zona del vendedor. Por favor, avísanos de las dos cosas. En la 12.1.7 solo falta el lugar de
  Cravitz Lorent (El Frontal de la Muerte).
- En 20 adornos de las zonas de hogares, el texto llama al vendedor `Recuerdo maldito` y muestra el precio
  como imagen. Los vende El Último Arquitecto, y ahí aparecen en la lista. Otros 24 adornos tienen un texto
  sin precio, por ejemplo los de Cuidafuegos Zab'ni. El precio de los 44 queda sin leer, así que no cuentan
  como comprables.
- T.J. Calderilla y Max Cobrellizco no tienen nombre traducido en los datos del juego, y Fay Martillotenaz y
  Dizzy Alechux no lo tienen en español ni en italiano. El addon compone estos nombres a partir de los que da
  el juego a sus parientes, así que puede que el juego los escriba de otra manera.
- En francés, Cendvin y Cinnabar, en la Isla de Dorn, se llaman los dos Cendvin. La lista los muestra como un
  solo vendedor, y el punto de ruta del `Tarro de miel de ceniza decorativa` lleva a Cinnabar.
- Val'zuun, en las Cloacas de Dalaran, no cuenta para un pícaro: hay jugadores que cuentan que ya no
  aparece para los pícaros, probablemente cuando sus misiones de clase han avanzado lo suficiente. A un pícaro
  que todavía lo ve, el addon también le dice que no.
- Un logro que el addon no encuentra por su nombre no se puede comprobar. En los datos del juego (12.1.7) esto
  afecta a 1 de las 254 ofertas de vendedores con logro en inglés, a 8 en alemán, 3 en francés, 2 en español y
  1 en italiano. La ventana de logros no muestra los de la otra facción ni los que están ocultos hasta que se
  consiguen; con una cuenta nueva, eso supone hasta 9 en inglés, 16 en alemán, 11 en francés, 10 en español y
  9 en italiano. Un logro que se encuentra varias veces, con solo algunos hechos, tampoco se puede comprobar,
  por ejemplo un nombre que comparte un logro de Remix.
- Un nombre de facción que el texto escribe de otra forma que la lista de reputación no se puede comprobar,
  por ejemplo en alemán `Der Goldene Lotus` frente a `Goldener Lotus` (1 adorno), donde el artículo cambia la
  palabra que le sigue. Un artículo inicial de la lista del archivo de idioma, seguido de un espacio (`The`,
  `Les`, `Los`), se entiende; uno abreviado como el francés `l'`, no. Un nivel de reputación escrito como
  frase o con una palabra equivocada tampoco se puede comprobar, por ejemplo en francés `relation honorée` por
  `Honoré`, o `Gilnéas - Région` por `Révéré` (1 adorno cada uno).
- Un requisito de edificio de la ciudadela no se puede comprobar: el addon no mira en tu ciudadela, así que
  esos adornos no cuentan como comprables aunque tengas el edificio. En los datos del juego son 13 adornos.
- Con `/reload` y al desconectarte, el addon olvida qué adorno seguía, y también su marca en el mapa: el
  adorno se queda en el rastreador de objetivos hasta que dejas de seguirlo, la marca hasta que la quitas, y
  un clic que no fija ningún punto de ruta no termina la navegación del juego hacia ellos. Comprar el adorno
  tampoco termina el seguimiento; lo termina el juego cuando el adorno llega a tu cofre de la casa.
- La entrada del addon está debajo de la última línea del rastreador de objetivos. Cuando el rastreador ocupa
  toda la altura de la pantalla, la entrada no se ve; minimiza una parte del rastreador para verla. Mientras
  el rastreador está vacío, la entrada puede tapar otras cosas que el juego muestra debajo del minimapa: la
  figura de la armadura, los marcos de jefe, los asientos de un vehículo o los indicadores de una zona. La
  entrada se ha visto en el juego; su marca y un clic que lleve hasta el vendedor aún no se han probado allí.
- Monedas: solo cuenta lo que tiene el personaje actual, no lo que podrían transferir otros personajes.
- Los objetos del banco cuentan como tuyos. Puede que tengas que ir a buscarlos antes de comprar.
- Que el juego da el lugar del vendedor en cuanto se sigue el adorno se deduce del código del propio Blizzard.
  En el juego, un clic sí llevó hasta el vendedor, pero no se sabe si guio la flecha de TomTom o la navegación
  del propio juego. Si TomTom nunca recibe un punto de ruta y el chat siempre dice
  `El juego te guía hasta ... si conoce el camino.`, avísanos, por favor. Nadie ha probado aún si el juego
  guía hasta una marca del addon.
