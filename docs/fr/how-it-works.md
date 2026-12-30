# Fonctionnement

Ce qui vous manque, qui le vend et à quel prix : tout cela vient du jeu pendant que vous jouez, dans votre
langue. Ce que le jeu ne dit pas à un add-on vient de trois listes fournies avec l’add-on, établies à partir
des données de la 12.1.7 : les lieux où une seule faction fait ses achats (voir 2.), l’emplacement des
vendeurs et ce qu’ils vendent en plus (voir 2. et 5.), et ce qu’ils demandent au-delà du texte de l’élément de
décoration (voir 4.). Dans le jeu, un joueur a vu en action la liste, les raisons qui bloquent un achat et le
chemin vers un vendeur, mais pas tous les vendeurs ni tous les cas, et aucun des vendeurs ajoutés par la
0.1.1.0 ; cette page décrit ce que fait le code.

## 1. Trouver les éléments de décoration qui vous manquent

Quand la fenêtre s’ouvre, l’add-on demande au catalogue d’éléments de décoration du jeu tous les éléments,
obtenus ou non, avec tous les filtres du catalogue activés. Un élément qui est en réserve, placé ou encore à
récupérer compte comme possédé, comme dans le catalogue du jeu : l’infobulle de son vendeur le cite seulement,
et un vendeur chez qui rien ne manque n’a pas de ligne, mais il est compté. Vous possédez peut-être des
éléments que vous n’avez jamais achetés : pour beaucoup de quêtes et de hauts faits, le jeu en met de lui-même
un exemplaire dans votre réserve, même s’ils datent d’il y a longtemps. Dans la 12.1.7, c’est le cas de 262
éléments, et des vendeurs en vendent 260. Un élément encore dans vos sacs compte comme manquant jusqu’à ce que
vous l’utilisiez et qu’il arrive dans votre coffre de maison.

La réponse est lue par portions de 100 entrées à chaque image affichée, pour que le jeu continue de tourner.
La première recherche d’une session se termine par une image qui dure plus longtemps, car l’add-on lit alors
la liste des hauts faits ; il en va de même pour la première vérification après l’obtention d’un haut fait que
la liste ne montrait pas, et pour la première après l’envoi par le jeu de la liste des hauts faits de votre
compte. Si le catalogue ne répond pas en 10 secondes, la recherche se termine par un message.

## 2. Trouver les vendeurs

Dans le catalogue, chaque élément de décoration a un texte qui dit comment l’obtenir. Une partie de ce texte
avec un prix correspond à un vendeur : la ligne au-dessus de la zone donne son nom. L’élément figure chez
chaque vendeur que son texte cite ainsi ; un élément que deux vendeurs vendent apparaît donc dans deux lignes.

La liste de vendeurs de l’add-on (`VendorSpots.lua`) ajoute ce que les textes omettent : 16 vendeurs qu’aucun
texte ne cite, par exemple ceux du Voile d’hiver à Orgrimmar et à Forgefer, et environ 200 éléments qu’un
vendeur vend bien que leur texte ne le cite pas. Elle écarte aussi des lieux qu’un texte cite alors que le
vendeur se trouve ailleurs.

Pour chaque élément, l’add-on interroge aussi le suivi des collections du jeu, le même système qui suit un
élément quand vous faites Maj+clic dessus dans le catalogue. Il cite un vendeur au plus, et aucun pour 227
éléments dont le texte en cite un. Sa réponse ne compte donc que si le texte ne cite aucun vendeur ; dans la
12.1.7, cela concerne 69 éléments. Une réponse sans zone ne compte que si le nom du vendeur figure dans le
texte, car les données du jeu donnent à certains éléments un vendeur de test qui ne se trouve nulle part. Un
élément manquant sans aucun vendeur compte comme venant « d’ailleurs », par exemple de quêtes, de hauts faits,
de butin ou de métiers, ou comme « encore en chargement » tant que le jeu n’a pas répondu.

Seuls les vendeurs qui servent votre faction apparaissent dans la liste ; un élément que seuls les vendeurs de
l’autre faction vendent compte comme venant d’ailleurs. Dans neuf lieux, une seule faction fait ses achats :

- **Horde :** Rivages de Tranchevent, Orgrimmar, Fer-de-Lance, Zuldazar
- **Alliance :** cap Fondateur, Hurlevent, Bouclier-des-Tempêtes, port de Boralus, Portes de Forgefer

Pour les vendeurs d’autres lieux qui ne servent qu’une faction, comme l’approvisionneuse Fray dans la rade de
Tiragarde, la liste de l’add-on l’indique. Tous les autres comptent comme ouverts aux deux.

Les éléments d’un même vendeur au même endroit forment une ligne.

## 3. Lire le prix et les conditions

Seule une partie du texte avec un prix peut être celle du vendeur : l’add-on prend la première partie de ce
type qui cite le vendeur ; si aucune ne le cite, la première qui cite la zone ; sinon, la toute première, à
condition que toutes demandent le même prix. Dans cette partie :

- **prix :** les monnaies et les objets, avec leur quantité. L’or est ignoré. Les séparateurs de milliers de
  toutes les langues sont compris (`1.500`, `1,500`, `1 500`).
- **réputation :** les lignes de la forme `faction - niveau` après la ligne du vendeur, par exemple
  `Conseil de Dornogal - Renom 10`. Le tiret demi-cadratin des textes français compte aussi, tout comme un
  tiret sans espace devant, tel que l’écrit un texte espagnol.
- **haut fait :** une ligne dont l’étiquette contient le mot du jeu pour haut fait ; la ligne en dessous donne
  la catégorie du haut fait.
- **quête, rang de renom :** une ligne de quête, et une ligne de rang de renom comme
  `rang 3 des sites rituels`. Aucune des deux ne donne de numéro, elles ne sont donc pas vérifiables. Elles ne
  comptent que pour les éléments absents de la liste de l’add-on (voir 4.).
- **non vérifiable :** une ligne de bâtiment de fief comme `Bâtiment : cabinet d’enchanteur`, une ligne de
  faction après la ligne du vendeur qui n’a pas la forme `faction - niveau`, comme une ligne de parangon, et
  une ligne en couleur sans valeur comme `Disponible à l’achat juste avant la Sanssaint` ou `Boutique`. Avec
  un prix d’évènement saisonnier, une telle ligne (`Disponible uniquement pendant la fête des Brasseurs`) est
  laissée au calendrier.
- **vendeur d’évènement saisonnier :** un prix en Flocons enchantés (Voile d’hiver), en Jetons de la fête des
  Brasseurs (fête des Brasseurs) ou en Bonbons farceurs (Sanssaint). Seuls les vendeurs d’évènements
  saisonniers les acceptent, et ils ne sont là que pendant leur évènement.
- **vendeur des Marcheurs du temps, marchand d’une initiative :** un prix en Insignes distordus dans le temps
  ou en Bons communautaires. Ces vendeurs ne sont là que pendant les Marcheurs du temps de leur extension ou
  pendant l’initiative de leur quartier, et le texte ne dit pas lesquels.

Les quêtes et les autres lignes comptent si elles viennent de la partie du vendeur ou des parties sans prix,
qui valent pour l’élément dans son ensemble. Un haut fait compte dans toutes les parties : il est lié à
l’élément, et souvent seul le premier de plusieurs vendeurs le cite. Les étiquettes sont reconnues grâce aux
mots du jeu lui-même pour haut fait, catégorie, quête, renom et faction ; elles se lisent donc de la même
façon dans toutes les langues. Aucun mot du jeu ne correspond à l’étiquette de bâtiment de fief dans toutes
les langues, c’est pourquoi elle figure dans les fichiers de langue de l’add-on ; dans une langue du jeu que
l’add-on ne traduit pas, une telle ligne n’est pas lue.

Si aucune partie ne convient, le prix reste illisible, et l’élément ne compte pas comme achetable.

## 4. Vérifier si vous pouvez l’acheter

| Condition | Comparée avec |
| --- | --- |
| monnaie | la quantité que possède ce personnage |
| objet | vos sacs, votre banque, votre banque de composants et votre banque de bataillon |
| renom (`Renom 10`) | votre renom auprès de cette faction |
| niveau de réputation (`Honoré`) | votre niveau auprès de cette faction |
| rang d’amitié | votre rang auprès de cette personne : par son numéro, ou par son nom si c’est votre rang actuel ou si vous avez le rang le plus haut |
| Alliance ou Horde | votre faction. Aucun texte des données du jeu (12.1.7) n’en cite une ; pour la faction que sert un vendeur, voir 2. |
| haut fait | les hauts faits de votre compte. Le haut fait est cherché par son nom, en comparant seulement les lettres et les chiffres, dans la catégorie que cite le texte ; à défaut, dans une catégorie dont le titre contient les mots de celle du texte, ou dont les mots se trouvent tous dans celle du texte. Si la fenêtre des hauts faits affiche la catégorie que cite le texte, mais que le haut fait ne se trouve ni dans celle-ci ni dans une telle catégorie semblable, il n’est pas vérifiable ; si la fenêtre n’affiche pas cette catégorie, ou si le texte n’en cite aucune, tous les hauts faits de ce nom comptent. Parmi ceux-ci, un haut fait écrit exactement ainsi passe en premier. Chaque étape d’une série compte |
| vendeur d’évènement saisonnier | le calendrier du jeu : l’évènement doit y figurer aujourd’hui, et l’heure actuelle doit être entre son début et sa fin. Si le filtre **Évènements saisonniers** du calendrier est désactivé, ce n’est pas vérifiable |
| quête, de la liste de l’add-on | les quêtes que ce personnage a faites. Si seul un autre de vos personnages l’a faite, la quête ne compte pas, et la raison le dit. Une seule quête fait exception : celle qui ouvre le lieu où se trouve Andu-falah-dor compte pour tous vos personnages |
| classe ou race, de la liste de l’add-on | celle de votre personnage. Tethalash, à Valdrakken, sert les Dracthyrs et toute personne Exaltée auprès des Serres-Noires (Horde) ou des Gardes d’obsidienne (Alliance) |
| haut fait, renom, rang d’amitié ou niveau de réputation, de la liste de l’add-on | les vôtres, trouvés par leur numéro. `Confrontation imminente` (3 éléments) s’obtient pour chaque personnage séparément : si seul un autre des vôtres l’a, il ne compte pas, et la raison le dit |
| exemplaires supplémentaires seulement, de la liste de l’add-on | jamais remplie : le vendeur les vend aux joueurs qui en possèdent déjà un, et l’add-on ne vérifie que les éléments que vous ne possédez pas |
| bâtiment de fief, ligne d’évènement saisonnier, ligne de boutique, vendeur des Marcheurs du temps, marchand d’une initiative, vendeur d’évènement saisonnier connu seulement par la liste de l’add-on, et ligne de quête ou de rang de renom d’un élément absent de cette liste | non vérifiable |

**Ce que les vendeurs demandent au-delà du texte.** Les vendeurs demandent souvent quelque chose que le texte
de l’élément ne dit pas : le marchand Caerel ne vend l’`Emblème de la bénédiction des Naaru` qu’après la quête
`Le dernier message du prophète`, et son texte ne le dit pas. Aucune réponse du jeu n’indique une telle
condition à un add-on. L’add-on en apporte donc une liste (`VendorNeeds.lua`), établie à partir des données de
la 12.1.7 : 716 éléments avec ce que demandent leurs vendeurs. Pour les éléments de cette liste, les lignes de
quête et de rang de renom du texte ne comptent plus. Par ailleurs, 99 autres éléments y figurent sans
condition : leur texte cite `Chasse au trésor : éléments de décoration`, et les vendeurs des deux zones de
logis les vendent sans elle. Trois éléments, par exemple la `Chaise à boulons`, demandent une quête chez un
vendeur et aucune chez un autre ; la quête ne compte alors que chez le premier. Un niveau de réputation venant
de la liste ou du texte compte aussi comme atteint si votre compte a déjà été Exalté auprès de cette faction,
pour les 19 factions dont les vendeurs acceptent ce haut fait à la place.

Un élément est achetable si rien de ce qui précède ne manque. Une condition que l’add-on ne peut pas comparer
(un nom de faction inconnu, une ligne de faction illisible, un rang d’amitié donné par un nom qui n’est pas
celui de votre rang actuel alors que vous êtes sous le rang le plus haut, un haut fait introuvable ou trouvé
plusieurs fois et accompli seulement en partie, ce que cite la dernière ligne du tableau ci-dessus, par
exemple un bâtiment de fief, ou un calendrier qui n’est pas chargé, qui est verrouillé ou qui masque les
évènements saisonniers) ou un prix illisible compte comme manquant : l’add-on ne dit jamais achetable ce qu’il
n’a pas pu vérifier. La ligne d’un vendeur est grise si aucun élément n’y a passé toutes les vérifications ;
elle donne alors la raison du premier élément de son infobulle.

Les noms de faction sont comparés sans tenir compte des majuscules, et une espace insécable est lue comme une
espace. Un nom que la liste ne connaît pas est essayé encore une fois sans son article de début, car certains
textes écrivent `The Golden Lotus` ou `Les Souffrenuit` là où la liste écrit `Golden Lotus` ou `Souffrenuit`.
Un nom qui désigne plusieurs factions dans la liste des réputations, comme `Cartel Baille-Fonds`, doit donner
la même réponse pour chacune ; sinon, il n’est pas vérifiable. Les hauts faits sont lus à la première
vérification, de nouveau après l’obtention d’un haut fait que la liste ne montrait pas, et encore une fois
quand le jeu envoie la liste des hauts faits de votre compte.

Quand vous cliquez sur un vendeur, la vérification est refaite avec vos monnaies, objets, quêtes, réputations,
hauts faits et évènements saisonniers du moment. Si rien n’y est alors achetable, la discussion donne la
première raison, et le clic vous guide quand même vers le vendeur.

## 5. Placer le point de passage

Les repères de carte et le suivi des objectifs de Blizzard ne demandent l’emplacement d’un vendeur que tant
que l’élément est suivi. Un clic suit donc un élément du vendeur, comme le fait Maj+clic dans le catalogue
d’éléments de décoration ; il apparaît alors dans le suivi des objectifs du jeu. Un élément du vendeur que
vous suivez déjà passe en premier : il ne prend pas de nouvelle place de suivi, et le jeu suit au plus 15
objets de collection à la fois. Sinon, c’est le premier de l’infobulle, donc un élément que vous pouvez
acheter passe avant un autre que vous ne pouvez pas acheter. Le clic dirige aussi la navigation du jeu vers
lui ; elle mène d’un continent à l’autre et à travers les portails, quand le jeu connaît un itinéraire ; quand
il n’en connaît pas, son suivi des objectifs le dit. Avec TomTom, l’add-on demande la carte du vendeur et
l’emplacement de cet élément sur celle-ci, et donne les deux à TomTom. Si la réponse n’est pas encore arrivée,
il redemande jusqu’à 6 fois, toutes les demi-secondes. Un emplacement situé en chemin, comme un portail, n’est
pas donné à TomTom. Un clic sur un autre vendeur arrête le suivi de l’élément que l’add-on suivait pour le
précédent, et retire son point de passage TomTom ; un clic qui mène au même élément le garde. Un clic qui ne
place aucun point de passage retire aussi les deux, et met fin à la navigation du jeu que l’add-on avait
activée ; une navigation que vous avez activée vous-même reste. Les éléments que vous suiviez vous-même
restent suivis. Une exception : l’add-on retient ce qu’il a activé au dernier clic, pas qui l’a activé en
dernier. Si vous arrêtez puis reprenez ce suivi ou cette navigation, le prochain clic dans l’add-on qui mène à
un autre élément, ou qui ne place aucun point de passage, y met fin.

Pour chaque élément, le jeu lui-même ne guide que vers un seul vendeur. Un clic utilise donc un élément pour
lequel le jeu cite le vendeur choisi. S’il n’y en a pas, ce qui concerne environ un vendeur sur trois,
l’add-on ne suit rien et donne l’emplacement du vendeur tiré de sa propre liste : à TomTom ou, sans TomTom,
sous forme de repère sur la carte du jeu, vers lequel la navigation du jeu guide ensuite. Si cette carte
n’accepte pas de repère, la discussion affiche l’emplacement, en pourcentage depuis la gauche et depuis le
haut, avec le nom de la carte : `Kil’rip (crête de Givrefeu): Mur-de-Givre 51.4, 61.0`. Le jeu ne garde qu’un
seul repère, celui de l’add-on remplace donc le vôtre. Le prochain clic dans l’add-on retire ce repère, sauf
si vous en avez placé un autre depuis.

Le suivi des objectifs ne peut pas afficher un tel vendeur : il cite celui vers lequel le jeu guide, ou ne
connaît pas du tout l’élément. L’add-on dessine donc sa propre entrée sous le suivi, avec l’aspect et les mots
que le suivi utilise pour les éléments suivis : le premier élément de l’infobulle, le vendeur et la zone.
Quand le suivi est vide, l’entrée prend sa place, et quand vous avez réduit le suivi, elle est masquée. Un
clic sur l’entrée équivaut à un clic sur son vendeur dans la fenêtre. Elle disparaît avec le prochain vendeur
sur lequel vous cliquez, quand son élément arrive dans votre coffre de maison, quand vous faites un clic droit
dessus et choisissez **Arrêter le suivi**, ainsi qu’avec `/reload` et à la déconnexion.

L’emplacement de la liste sert aussi quand le jeu ne donne pas d’emplacement à TomTom et, avec une telle
entrée, quand le jeu refuse de suivre l’élément.

## Lacunes connues

- La documentation du jeu ne dit pas quel numéro sa recherche de vendeur attend. L’add-on en essaie deux,
  celui que donne le suivi du jeu et celui de l’élément lui-même, et garde la réponse dont le nom de vendeur
  figure dans le texte de l’élément. Si le texte ne cite aucun des deux vendeurs, il garde la réponse du
  suivi, et `/decorscout debug` la compte comme non confirmée. Le numéro de l’élément seul n’est pas jugé
  fiable, car un autre objet de collection peut avoir le même : sans la réponse du suivi, un élément dont le
  texte ne cite aucun vendeur compte comme encore en chargement.
- Quêtes faites par un autre personnage : le jeu marque la plupart de ces quêtes comme faites pour tout le
  compte, et sa fenêtre de quête affiche alors `Terminé par le bataillon`. Des joueurs signalent des vendeurs
  qui refusent quand même de vendre, et des maîtres de jeu conseillent d’acheter avec le personnage qui a fait
  la quête. Seules les quêtes de ce personnage comptent donc. Certains vendeurs vous vendront peut-être sans
  elles ; l’add-on dit alors non, bien que vous puissiez acheter.
- Vendeurs des Marcheurs du temps et marchands des initiatives : l’add-on ne peut pas voir quels Marcheurs du
  temps ou quelle initiative de quartier sont en cours, leurs éléments ne comptent donc pas comme achetables.
  On ne sait pas si certains de ces marchands sont là toute l’année.
- Un élément avec une ligne `Boutique` (40) n’est vendu par un vendeur qu’une fois que vous l’avez acheté dans
  la boutique en jeu ou reçu par une promotion. L’add-on ne peut pas le voir, l’élément ne compte donc pas
  comme achetable. Par ailleurs, 65 autres éléments venaient avec des promotions, un jeu d’échecs et des
  peluches ; leurs vendeurs ne vendent que des exemplaires supplémentaires, ils ne comptent donc pas non plus.
- Les vendeurs d’évènements saisonniers des zones de logis, Holly Millebrille et Jolli Maxiboum, ont trois
  éléments dont le texte ne cite aucun évènement, par exemple le `Bock traditionnel de la fête des Brasseurs`.
  On ne sait pas quand ils sont vendus, ils ne comptent donc pas comme achetables. La
  `Sacoche à fermoir lunaire` de Célestine de la Moisson, qui se déplace avec la poussée onirique, non plus.
- Les vendeurs d’évènements saisonniers sont vérifiés avec le calendrier du jeu. Il se charge à l’ouverture de
  la fenêtre ; juste après la connexion, ils peuvent donc s’afficher comme `non vérifiable` jusqu’à ce que
  vous cliquiez sur **Rechercher à nouveau**. En donjon, raid, champ de bataille et arène, et pendant les
  combats de boss, le calendrier est verrouillé, et ils n’y sont pas vérifiables. Si le filtre **Évènements
  saisonniers** du calendrier est désactivé, le calendrier n’affiche aucun de ces évènements, ils ne sont donc
  pas vérifiables non plus : activez-le sous **Filtres** dans le calendrier. Une ligne comme
  `Disponible à l’achat juste avant la Sanssaint` n’est pas vérifiable : le calendrier ne dit pas combien de
  temps avant. Une nouvelle monnaie d’évènement saisonnier n’est pas connue.
- Seul le serveur du jeu sait si un vendeur est là en ce moment (phases, suites de quêtes, apparitions).
- La liste de ce que demandent les vendeurs est celle de la 12.1.7 ; elle vient de données sur le jeu, pas
  d’une visite à chaque vendeur. Les éléments apportés par une mise à jour plus récente sont lus d’après leur
  seul texte jusqu’à une nouvelle version de l’add-on ; il peut donc les dire achetables avant que vous
  puissiez les acheter. Si un vendeur vous refuse un tel élément, merci de le signaler. Quatre éléments
  demandent quelque chose qu’un add-on ne peut pas voir, par exemple l’`Effroyable tête du cavalier`, pour
  laquelle il faut avoir vaincu le Cavalier sans tête par la Recherche de groupe ; ils ne comptent pas comme
  achetables.
- Certains textes indiquent un prix plus élevé que celui du vendeur. Dans les données du jeu (12.1.7), il
  s’agit de l’Honneur chez Riica et Joruh, des Ressources de guerre chez Caspian et des Échos de Ny’alotha
  chez D.A.M.E. L’add-on dit alors que vous n’en avez pas assez, bien que vous puissiez y acheter.
- Les vendeurs et les emplacements de la liste de l’add-on sont ceux de la 12.1.7. Si une mise à jour déplace
  un tel vendeur, le point de passage mène à l’ancien emplacement. Un vendeur apporté par une mise à jour
  apparaît dès que le texte d’un élément le cite ; si le jeu n’y guide pas, la discussion affiche
  `Aucun point de passage.` avec le nom et la zone du vendeur. Merci de signaler les deux. Dans la 12.1.7,
  seul Cravitz Lorent (Allée du meurtre) n’a pas d’emplacement.
- Pour 20 éléments des zones de logis, le texte nomme le vendeur `Souvenir maudit` et affiche le prix sous
  forme d’image. C’est l’architecte ultime qui les vend, et ils figurent chez lui. Par ailleurs, 24 autres
  éléments ont un texte sans prix, par exemple ceux du soigne-feu Zab’ni. Le prix de ces 44 éléments reste
  illisible, ils ne comptent donc pas comme achetables.
- T.J. Tintinnabourse et Max Chipsou n’ont pas de nom traduit dans les données du jeu, Fay Rudemartel et
  Mousse Bonne-Descente n’en ont pas en espagnol ni en italien. L’add-on compose ces noms à partir de ceux que
  le jeu donne à leur famille ; le jeu les écrit donc peut-être autrement.
- En français, Cendvin et Cinnabar, sur l’île de Dorn, s’appellent tous les deux Cendvin. La liste les montre
  comme un seul vendeur, et le point de passage pour le `Pot de cendremiel décoratif` mène à Cinnabar.
- Val’zuun, dans les égouts de Dalaran, ne compte pas pour un voleur : des joueurs signalent qu’il n’est
  plus là pour les voleurs, probablement une fois leurs quêtes de classe assez avancées. À un voleur qui le
  voit encore, l’add-on dit non aussi.
- Un haut fait que l’add-on ne trouve pas par son nom n’est pas vérifiable. Dans les données du jeu (12.1.7),
  cela concerne 1 offre de vendeur avec haut fait sur 254 en anglais, 8 en allemand, 3 en français, 2 en
  espagnol et 1 en italien. La fenêtre des hauts faits omet ceux de l’autre faction et ceux qui restent cachés
  jusqu’à leur obtention ; pour un nouveau compte, cela fait jusqu’à 9 en anglais, 16 en allemand, 11 en
  français, 10 en espagnol et 9 en italien. Un haut fait trouvé plusieurs fois et accompli seulement en partie
  n’est pas vérifiable non plus, par exemple un nom que partage un haut fait de Remix.
- Un nom de faction que le texte écrit sous une autre forme que la liste des réputations n’est pas vérifiable,
  par exemple en allemand `Der Goldene Lotus` au lieu de `Goldener Lotus` (1 élément), où l’article change le
  mot qui le suit. Un article de début figurant dans la liste du fichier de langue et suivi d’une espace
  (`The`, `Les`, `Los`) est compris ; un article élidé comme le français `l'` ne l’est pas. Un niveau de
  réputation écrit sous forme d’expression ou avec un mauvais mot n’est pas vérifiable non plus, par exemple
  en français `relation honorée` pour `Honoré`, ou `Gilnéas - Région` pour `Révéré` (1 élément chacun).
- Une condition de bâtiment de fief n’est pas vérifiable : l’add-on ne regarde pas dans votre fief, un tel
  élément ne compte donc pas comme achetable, même si vous avez le bâtiment. Dans les données du jeu, cela
  concerne 13 éléments.
- L’élément suivi par l’add-on est oublié avec `/reload` et à la déconnexion, tout comme son repère sur la
  carte : l’élément reste dans le suivi des objectifs jusqu’à ce que vous arrêtiez de le suivre, le repère
  jusqu’à ce que vous le retiriez, et un clic qui ne place aucun point de passage ne met pas fin à la
  navigation du jeu vers eux. Acheter l’élément n’arrête pas non plus le suivi ; le jeu y met fin quand
  l’élément arrive dans votre coffre de maison.
- L’entrée de l’add-on se trouve sous la dernière ligne du suivi des objectifs. Si le suivi occupe toute la
  hauteur de l’écran, l’entrée n’est pas visible ; réduisez une partie du suivi pour la voir. Quand le suivi
  est vide, l’entrée peut recouvrir ce que le jeu affiche d’autre sous la minicarte : la silhouette de
  l’armure, les cadres de boss, les sièges d’un véhicule ou les affichages d’une zone. L’entrée a été vue dans
  le jeu ; son repère, et un clic qui mène au vendeur, n’y ont pas encore été essayés.
- Monnaies : seul compte ce que possède le personnage actuel, pas ce que d’autres personnages pourraient
  transférer.
- Les objets en banque comptent comme possédés. Vous devrez peut-être aller les chercher avant d’acheter.
- Que le jeu donne l’emplacement du vendeur une fois l’élément suivi, cela se déduit du code de Blizzard. Dans
  le jeu, un clic a bien mené au vendeur, mais on ne sait pas si c’est la flèche de TomTom ou la navigation du
  jeu qui guidait. Si TomTom ne reçoit jamais de point de passage et que la discussion affiche toujours
  `Le jeu vous guide vers ... s’il connaît le chemin.`, merci de le signaler. Personne n’a encore vérifié si
  le jeu guide vers un repère de l’add-on.
