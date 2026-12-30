# Instalación

## Qué necesitas

- World of Warcraft **Retail**, parche 12.0.5 o posterior (están declarados los números de interfaz del 120005
  al 120107).
- Opcional: el addon **TomTom**. Con él ves además la flecha de TomTom hacia el vendedor mientras estás en su
  continente y fuera de estancias. Sin él te guía la navegación del propio juego, cuando conoce una ruta.

## Instalar

1. Abre la [última versión](https://github.com/sorglos-it/decor-scout/releases/latest) y descarga el archivo
   cuyo nombre empieza por `decor-scout-v`, no **Source code**.
2. Haz clic derecho en el archivo, elige **Extraer todo** e indica como destino la carpeta de addons del
   juego, por ejemplo `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns`. Si tu juego aún no
   tiene la carpeta `Interface\AddOns`, créala.
3. Comprueba el resultado: el archivo `decor-scout.toc` debe estar en `...\Interface\AddOns\decor-scout`. Si
   está una carpeta más adentro, el juego no encuentra el addon.
4. Inicia el juego. Si ya está abierto, ciérralo y vuelve a abrirlo: `/reload` no encuentra un addon nuevo.

Si el addon no está activo, actívalo en la lista de addons de la pantalla de selección de personaje.

## Actualizar

Borra la carpeta `decor-scout` de `AddOns` e instala la versión nueva como se explica arriba. Si el juego está
abierto, ciérralo y vuelve a abrirlo: `/reload` no encuentra los archivos que añade una versión nueva.

## Quitar

Borra la carpeta `...\Interface\AddOns\decor-scout`; el addon no guarda archivos en ningún otro sitio. El
juego mantiene el seguimiento de los adornos que seguía el addon hasta que tú lo quites: haz Mayús + clic en
ellos en el apartado **Colecciones** del rastreador de objetivos.
