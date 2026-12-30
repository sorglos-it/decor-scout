# Utilisation

## Ouvrir et fermer

- Tapez `/decorscout` dans la discussion, ou cliquez sur **Decor Scout** dans le menu des add-ons, à côté de
  la minicarte.
- Pour fermer la fenêtre : `Échap`, la croix dans le coin, ou encore une fois `/decorscout`.
- Pour déplacer la fenêtre, faites-la glisser par son cadre. Elle reste à cet endroit jusqu’à ce que vous vous
  déconnectiez ou tapiez `/reload` ; ensuite, elle s’ouvre de nouveau au milieu.

## La fenêtre

**Ligne d’état** (en haut) : pendant la recherche, elle affiche `Recherche dans le catalogue... 40 %`.
Ensuite, elle indique combien de vendeurs ont été trouvés et combien d’éléments de décoration vous manquent
chez eux, par exemple `Vendeurs : 12, éléments de décoration manquants : 154.` Si le jeu n’a pas encore dit
d’où viennent certains éléments, elle ajoute `encore en chargement : 30`.
`Vendeurs chez qui vous avez déjà tout : 9.` compte les vendeurs qui n’ont pas de ligne, puisqu’il ne vous y
manque rien.

**Liste :** une ligne par vendeur qui propose des éléments de décoration que vous n’avez pas encore. Un
élément vendu par plusieurs vendeurs figure dans la ligne de chacun ; la ligne d’état ne le compte qu’une
fois. Les vendeurs réservés à l’autre faction n’apparaissent pas : pour les deux zones de logis, la Horde voit
les vendeurs des Rivages de Tranchevent, l’Alliance ceux du cap Fondateur.

Vous possédez un élément de décoration dès que vous en avez un exemplaire, même si vous ne l’avez jamais
acheté : le jeu en offre un pour beaucoup de quêtes et de hauts faits, même accomplis il y a longtemps. Un
élément encore dans vos sacs compte comme non possédé tant que vous ne l’avez pas utilisé.

- À gauche : l’image d’un élément que ce vendeur propose.
- Première ligne : le nom du vendeur. En gris si aucun élément n’y a passé toutes les vérifications.
- Deuxième ligne : la zone. Si aucun élément n’a passé les vérifications, c’est la raison qui s’affiche à la
  place, en rouge : celle du premier élément de l’infobulle, par exemple
  `Pas assez de Cristaux de résonance : 300 sur 750`.
- À droite : combien d’éléments vous pouvez acheter maintenant, par exemple `3 sur 5 achetables`.

Les vendeurs chez qui vous pouvez acheter le plus viennent en premier. Ceux chez qui aucun élément n’a passé
les vérifications viennent en dernier.

**Rechercher à nouveau** (en bas à droite) : lance une nouvelle recherche.

## Ce que montre l’infobulle

Survolez une ligne pour voir :

- le vendeur et sa zone,
- les éléments de décoration qui vous manquent chez lui (12 au plus ; le reste est compté : `et 8 de plus`),
  d’abord ceux que vous pouvez acheter,
- à côté de chaque élément, son prix : `750` et l’icône de la monnaie. En rouge, sous la forme `300/750`, si
  vous n’en avez pas assez,
- sous un élément, ses conditions : quêtes, hauts faits, réputation et classe, en vert si vous les remplissez,
  en rouge sinon, en gris avec `(non vérifiable)` si l’add-on ne peut pas les comparer ; un tel élément ne
  compte pas comme achetable. Exemples : `Requiert la quête : Le dernier message du prophète`,
  `Seulement pour : Moine`, `Requiert Conseil de Dornogal : Renom 10 (vous : Renom 7)`,
  `Requiert le haut fait : Prêt à la guerre`. Si seul un autre de vos personnages a fait une quête, la ligne
  ajoute `(c’est fait avec un autre de vos personnages)` et reste rouge : le vendeur peut refuser de vendre au
  personnage que vous jouez. Toujours en rouge : `Seulement pour les joueurs qui en possèdent déjà un` ; le
  vendeur ne vend que des exemplaires supplémentaires. Toujours en gris : les lignes de bâtiment de fief,
  d’évènement saisonnier et de boutique, les vendeurs des Marcheurs du temps et des initiatives de quartier,
  et une quête ou un rang de renom que seul le texte de l’élément mentionne. Un vendeur d’évènement saisonnier
  est en vert pendant son évènement, en rouge en dehors, et en gris si le calendrier ne permet pas de le
  savoir (voir [Dépannage](troubleshooting.md)),
- `Prix illisible.` en gris si l’add-on n’a pas trouvé le prix. Un tel élément ne compte pas comme achetable,
- en gris, les éléments de ce vendeur que vous possédez déjà, par exemple
  `Vous avez déjà : Réseau de protection maldraxxi` (12 au plus ; le reste est compté),
- tout en bas, `Cliquez pour placer un point de passage.`

L’or n’est jamais vérifié et jamais affiché.

## Placer un point de passage

Cliquez sur une ligne. À ce moment-là, l’add-on vérifie encore une fois vos monnaies, vos objets, vos quêtes,
vos réputations, vos hauts faits et les évènements saisonniers, puis vous guide vers le vendeur, que vous
puissiez y acheter ou non.

- La navigation du jeu vous mène au vendeur, même d’un continent à l’autre, quand le jeu connaît un
  itinéraire. Avec TomTom, vous avez aussi sa flèche tant que vous êtes sur le continent du vendeur et hors
  d’une instance (`Point de passage placé : Jorid (Dornogal).`) ; sans TomTom, la discussion affiche
  `Le jeu vous guide vers Jorid (Dornogal) s’il connaît le chemin.` Chaque nouveau point de passage de
  l’add-on remplace son point de passage précédent.
- Si vous ne pouvez rien y acheter, la discussion indique d’abord ce qui bloque, par exemple
  `Requiert Conseil de Dornogal : Renom 10`. Un élément dont l’add-on ne peut pas vérifier le prix ou une
  condition ne compte pas comme achetable (voir [Dépannage](troubleshooting.md)).
- Pour chaque élément de décoration, le jeu lui-même ne guide que vers un seul vendeur. Pour tous les autres
  vendeurs, environ un sur trois dans la liste, l’add-on fournit lui-même l’emplacement et ne suit rien :
  TomTom le reçoit, et sans TomTom la carte du jeu reçoit un repère, qui remplace le vôtre si vous en aviez
  un. Si cette carte n’accepte pas de repère, la discussion donne l’emplacement, par exemple
  `Kil’rip (crête de Givrefeu): Mur-de-Givre 51.4, 61.0` : sur la carte de Mur-de-Givre, à 51,4 % depuis la
  gauche et à 61,0 % depuis le haut.
- Pour la navigation du jeu, l’add-on suit un élément de décoration du vendeur, comme le fait Maj+clic dans le
  catalogue d’éléments de décoration : de préférence un élément que vous suivez déjà, car il ne prend pas de
  nouvelle place de suivi ; sinon, un élément que vous pouvez acheter passe avant un autre que vous ne pouvez
  pas acheter. Vous le voyez dans le suivi des objectifs du jeu. Un clic sur un autre vendeur arrête ce suivi,
  un clic qui mène au même élément le garde ; les éléments que vous suiviez vous-même avant le clic restent
  suivis. Un élément suivi par l’add-on reste le sien, même si vous arrêtez ce suivi puis le reprenez : le
  prochain clic qui mène à un autre élément y met fin (voir [Fonctionnement](how-it-works.md)).
- Pour un vendeur vers lequel le jeu ne guide pas, l’add-on affiche sa propre entrée sous le suivi des
  objectifs, avec le titre **Decor Scout** : le premier élément de l’infobulle, le vendeur et la zone. Cliquez
  dessus, ou sur le repère à côté, et l’add-on vous y guide encore une fois, comme avec un clic sur le vendeur
  dans la fenêtre. Elle laisse la place au prochain vendeur sur lequel vous cliquez, et disparaît quand
  l’élément arrive dans votre coffre de maison. Pour la retirer vous-même, faites un clic droit dessus et
  choisissez **Arrêter le suivi** ; son point de passage disparaît aussi.
- Si le jeu refuse de suivre l’élément et que l’add-on ne connaît pas non plus l’emplacement du vendeur, vous
  n’avez pas de point de passage, et l’add-on retire celui qu’il avait placé avant. La discussion dit
  pourquoi, par exemple `Aucun point de passage. La limite de suivi a été atteinte.`

## Quand la recherche se lance

- chaque fois que vous ouvrez la fenêtre,
- quand vous cliquez sur **Rechercher à nouveau**,
- toute seule, tant que la ligne d’état affiche `encore en chargement` : après 2 secondes, 3 fois au plus
  après chaque ouverture ou clic sur **Rechercher à nouveau**.

Deux secondes après la dernière recherche, la liste est affichée encore une fois, sans recherche : le jeu a
alors envoyé les noms des quêtes.

La liste ne se met pas à jour pendant qu’elle est ouverte. Après avoir acheté un élément de décoration ou
gagné de la monnaie ou de la réputation, rouvrez la fenêtre ou cliquez sur **Rechercher à nouveau**. Tant que
la fenêtre est fermée, l’add-on ne cherche rien.

## Commandes

| Commande | Ce qu’elle fait |
| --- | --- |
| `/decorscout` | ouvre ou ferme la fenêtre |
| `/hv` | la même chose, sauf si un autre add-on l’utilise, comme Housing Vendor |
| `/decorscout debug` | affiche ce que l’add-on a trouvé, pour signaler une erreur (voir [Dépannage](troubleshooting.md)) |
| `/decorscout` suivi d’autre chose | affiche une aide courte |
