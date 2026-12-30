# Installation

## Ce qu’il vous faut

- World of Warcraft **Retail**, mise à jour 12.0.5 ou plus récente (les numéros d’interface 120005 à 120107
  sont déclarés).
- En option : l’add-on **TomTom**. Avec lui, vous avez la flèche de TomTom vers le vendeur tant que vous êtes
  sur son continent et hors d’une instance. Sans lui, la navigation du jeu vous guide, quand elle connaît un
  itinéraire.

## Installer

1. Ouvrez la [dernière version](https://github.com/sorglos-it/decor-scout/releases/latest) et téléchargez le
   fichier dont le nom commence par `decor-scout-v`, pas **Source code**.
2. Faites un clic droit sur le fichier, choisissez **Extraire tout** et indiquez comme destination le dossier
   des add-ons du jeu, par exemple `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns`. Si
   votre jeu n’a pas encore de dossier `Interface\AddOns`, créez-le.
3. Vérifiez le résultat : le fichier `decor-scout.toc` doit se trouver dans
   `...\Interface\AddOns\decor-scout`. S’il se trouve un niveau plus bas, le jeu ne trouve pas l’add-on.
4. Lancez le jeu. S’il est déjà ouvert, quittez-le et relancez-le : `/reload` ne trouve pas un nouvel add-on.

Si l’add-on n’est pas actif, activez-le dans la liste des add-ons, sur l’écran de sélection des personnages.

## Mettre à jour

Supprimez le dossier `decor-scout` dans `AddOns`, puis installez la nouvelle version comme ci-dessus. Si le
jeu est ouvert, quittez-le et relancez-le : `/reload` ne trouve pas les fichiers qu’une nouvelle version
ajoute.

## Supprimer

Supprimez le dossier `...\Interface\AddOns\decor-scout` ; l’add-on n’enregistre aucun fichier ailleurs. Les
éléments de décoration qu’il suivait restent suivis par le jeu jusqu’à ce que vous arrêtiez le suivi : faites
Maj+clic dessus sous **Collections**, dans le suivi des objectifs.
