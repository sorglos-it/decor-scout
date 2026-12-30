# Développement

## Dossiers

| Chemin | Contenu |
| --- | --- |
| `apps/desktop/decor-scout.toc` | ce que le jeu charge, dans cet ordre |
| `apps/desktop/VERSION` | le numéro de version, le même que `## Version` dans le TOC |
| `apps/desktop/Core.lua` | commande, moment de la recherche |
| `apps/desktop/classes/Locale.lua` | recherche des textes ; l’anglais sert de repli |
| `apps/desktop/classes/SourceText.lua` | lit les vendeurs, leurs prix et leurs conditions dans le texte source du catalogue |
| `apps/desktop/classes/VendorNeeds.lua` | ce que les vendeurs demandent pour un élément de décoration au-delà de son texte ; uniquement des données, son en-tête les explique |
| `apps/desktop/classes/VendorSpots.lua` | où se trouvent les vendeurs, et ce que les textes ne disent pas d’eux ; uniquement des données, son en-tête les explique |
| `apps/desktop/classes/Requirements.lua` | vérification des monnaies, objets, quêtes, réputations, hauts faits et classes, ordre de la liste |
| `apps/desktop/classes/Scanner.lua` | recherche dans le catalogue, vendeurs de chaque élément, lieux où une seule faction fait ses achats, regroupement par vendeur |
| `apps/desktop/classes/Waypoint.lua` | le chemin vers un vendeur : suit un élément et dirige la navigation du jeu vers lui, ou prend l’emplacement dans `VendorSpots.lua` ; plus un point de passage TomTom si TomTom est installé |
| `apps/desktop/views/VendorList.lua` | la fenêtre, les lignes et l’infobulle |
| `apps/desktop/views/TrackerEntry.lua` | l’entrée sous le suivi des objectifs du jeu pour un vendeur vers lequel le jeu ne guide pas |
| `apps/desktop/lang/` | textes en anglais, allemand, français, italien et espagnol |
| `apps/desktop/tests/` | tests hors ligne et `mutate.py`, qui introduit des erreurs ; non copiés dans le jeu |
| `tools/install.ps1` | copie l’add-on dans le jeu |
| `tools/icons/logo.py` | dessine `assets/logo.png`, l’image de la page du projet (nécessite `python -m pip install pillow`) |
| `docs/curseforge.md` | le texte de la page du projet sur CurseForge, en anglais et en allemand |
| `.github/workflows/release.yml` | envoie une version à CurseForge et à GitHub quand son tag est poussé |
| `.pkgmeta` | ce qui entre dans le ZIP de cet envoi |

## Tests

Ils tournent sans le jeu, avec Lua 5.1 à travers Python. Une seule fois :

```powershell
python -m pip install lupa
```

Ensuite, depuis le dossier du dépôt :

```powershell
python apps\desktop\tests\run.py
```

`run.py` vérifie d’abord les fichiers :

- chaque fichier du TOC existe et chaque fichier de l’add-on est dans le TOC,
- aucun fichier ne commence par une marque d’ordre des octets (BOM),
- `## Version` dans le TOC est égal à `VERSION` et commence par la version du jeu la plus récente sous
  `## Interface`,
- les cinq fichiers de langue ont les mêmes clés et les mêmes paramètres (`%d`, `%s`) dans le même ordre,
- chaque fichier de langue sauf l’anglais reste muet dans un client anglais ; l’espagnol se charge aussi pour
  `esMX`,
- chaque texte utilisé par le code existe en anglais, et chaque texte anglais est utilisé ; le nom d’une quête
  cachée (`QUEST_<number>`) est utilisé si `VendorNeeds.lua` contient son numéro, le nom d’un vendeur qu’aucun
  texte ne cite (`VENDOR_<number>`) si `VendorSpots.lua` le contient,
- dans chaque langue du client, le mot du fichier de langue pour bâtiment transforme la ligne de bâtiment de
  fief de cette langue en une condition non vérifiable,
- en anglais, en français et en espagnol, les noms de faction que les textes du jeu écrivent avec un article
  absent de la liste des réputations sont trouvés sans lui,
- la fonction que le TOC indique pour le bouton de l’add-on à côté de la minicarte existe,
- le TOC nomme l’add-on dans chaque langue du client comme le fait sa fenêtre (`## Title`, `## Title-deDE` et
  ainsi de suite).

Il exécute ensuite chaque cas de `tests/test_*.lua`, chacun dans un état Lua neuf avec `wow-stub.lua` (un
petit remplaçant du jeu), les fichiers de l’add-on dans l’ordre du TOC et le fichier de test ; un fichier de
test qui ne se charge même pas compte comme un échec et s’affiche avec son erreur. Lua tourne avec la locale
C, comme dans le jeu : les octets au-delà de 127 ne sont ni des lettres, ni des espaces, ni de la ponctuation
(Windows les modifierait dans `lower()` et `%s`). Pour la fenêtre, ce que fait un clic et ce que dit
l’infobulle d’une ligne sont testés hors ligne, pas son apparence ; pour l’entrée sous le suivi des objectifs,
ses textes, ce à quoi elle est ancrée, ce que fait un clic dessus et quand elle disparaît, pas son apparence.

Des erreurs ont été introduites dans une copie du code, une à la fois, et les tests les ont toutes détectées.
`tests/mutate.py` les contient. Lancez-le depuis une copie locale de `apps/desktop` :
`python tests/mutate.py <that copy> <empty work folder>`. Il exécute d’abord les tests sur cette copie telle
quelle et s’arrête s’ils sont rouges ; puis il introduit chaque erreur dans une copie neuve sous le dossier de
travail et y exécute les tests.

## Les deux fichiers de données

`VendorSpots.lua` dit où se trouvent les vendeurs et ce que les textes omettent, `VendorNeeds.lua` ce que les
vendeurs demandent. Un add-on ne peut lire ni l’un ni l’autre dans le jeu ; des scripts extérieurs à ce dépôt
ont donc produit les deux, à partir :

- des tables du jeu lui-même de la 12.1.7 (build 71401), telles que wago.tools les montre : les éléments de
  décoration et leurs textes en cinq langues, les vendeurs que connaît le suivi et leurs emplacements
  (`CollectableSourceVendor`, `CollectableSourceVendorSparse`, convertis en pourcentages de carte avec
  `UiMapAssignment`), et les conditions (`PlayerCondition`, `ModifierTree`, les tables de renom et d’amitié),
- de Wowhead : les pages des vendeurs avec leurs emplacements, marchandises, conditions, noms et les
  commentaires des joueurs, et la galerie des éléments de décoration,
- des données de l’add-on AllTheThings, pour comparer et pour trouver des conditions que les autres omettent.

Un emplacement est celui du jeu quand sa table en a un (180 emplacements sur 288), sinon celui de la page du
vendeur (65) ou de la galerie (12) ; 31 sont saisis à la main, la plupart dans des lieux à plusieurs étages et
pour des vendeurs qu’aucun texte ne cite. Là où l’emplacement du jeu peut être comparé à celui de la page, 132
sur 134 concordent à 1 % près ; des deux autres vendeurs, l’un fait les cent pas. Aucun vendeur n’a été visité
pour cela.

Vérifié avec un remplaçant du jeu, sur les données de la 12.1.7, en cinq langues et pour les deux factions :
les listes sont identiques, à un vendeur près en français (voir Lacunes connues dans
[Fonctionnement](how-it-works.md)), personne n’est listé dans un lieu de l’autre faction, chaque vendeur sauf
un a un chemin, et 899 éléments sont bloqués pour un personnage qui n’a rien fait et débloqués pour un
personnage qui a tout fait.

Produisez de nouveau les deux fichiers quand une version du jeu apporte des éléments de décoration. D’ici là,
l’add-on lit ces éléments d’après leur seul texte.

## Textes et langues

Aucun texte n’est écrit dans le code. Chaque texte a une clé dans `lang/enUS.lua` et la même clé dans les
quatre autres fichiers. Les termes du jeu suivent les mots de Blizzard dans chaque langue (par exemple Decor,
Dekoration, Adorno, Decorazione, Élément de décoration), tout comme la façon dont un texte s’adresse au
joueur : `Ihr` en allemand, `vous` en français, `tu` en italien, `tú` en espagnol. Les tests s’arrêtent si une
clé manque ou si les paramètres ne correspondent pas.

## Numéro de version

Quatre parties, par exemple `12.1.7.2`. Les trois premières sont la version du jeu pour laquelle l’add-on est
fait, la plus récente sous `## Interface` dans le TOC. Seule la dernière partie compte les versions de
l’add-on ; pour une nouvelle version du jeu, elle repart de 0. `VERSION` et `## Version` dans le TOC doivent
être égaux. Les tests vérifient ces deux règles. Jusqu’à la 0.1.3.0, l’add-on avait ses propres numéros.

## Release

1. Augmentez la dernière partie de la version, inscrivez la version dans `CHANGELOG.md` et lancez les tests.
2. Produisez les pages allemandes, espagnoles, françaises et italiennes de `docs/` à partir des pages
   anglaises.
3. Faites un commit et un push, puis poussez le tag de la version depuis le dossier du dépôt :

   ```powershell
   git tag "v$(Get-Content apps\desktop\VERSION)"
   git push origin "v$(Get-Content apps\desktop\VERSION)"
   ```

GitHub fait le reste, comme l’indique `.github/workflows/release.yml` : il lance les tests, s’arrête si le tag
ne correspond pas à la version de `VERSION`, crée le ZIP avec le [packager de
BigWigs](https://github.com/BigWigsMods/packager), l’envoie à CurseForge et crée la release GitHub avec le
même ZIP. CurseForge vérifie chaque fichier avant que les joueurs le reçoivent.

| Partie de l’envoi | Vient de |
| --- | --- |
| le ZIP : le dossier `decor-scout` avec l’add-on et la licence | `.pkgmeta` |
| les nouveautés | `CHANGELOG.md` |
| les versions du jeu | `## Interface` dans le TOC |
| TomTom comme dépendance facultative | `.pkgmeta` |

Pour essayer sans rien envoyer, choisissez **Actions**, **Release**, **Run workflow** sur GitHub.

L’envoi a besoin d’un environnement `curseforge` dans les réglages du dépôt sur GitHub, avec deux secrets :
`CF_API_TOKEN`, un [jeton d’API](https://authors.curseforge.com/#/settings/api-tokens) du propriétaire du
projet sur CurseForge, et `CF_PROJECT_ID`, le numéro du projet sur ce site.

Ce que contient la page du projet, rempli à la main :

| Champ | Valeur |
| --- | --- |
| Nom | Decor Scout |
| Résumé | Shows which vendors still have housing decor for you, what you need before they sell it, and how to get there. |
| Description | tout `docs/curseforge.md`, en Markdown |
| Classe | Addons |
| Catégorie principale, autre catégorie | Housing, Map & Minimap |
| Licence | MIT |
| Logo | `assets/logo.png` |

## Décisions

| Décision | Raison |
| --- | --- |
| le vendeur d’un élément de décoration est lu dans le texte de l’élément dans le jeu ; les listes de l’add-on ne contiennent que ce que le jeu ne dit pas | les textes existent dans toutes les langues et sont toujours à jour |
| ce qu’un vendeur demande au-delà du texte de l’élément vient de `VendorNeeds.lua` | signalé par un joueur : la liste envoyait les joueurs chez le marchand Caerel pour un emblème qu’il ne vend qu’après une quête, et chez Caydori Brillétoile, que seuls les moines peuvent atteindre ; aucun des deux textes ne le dit, et aucune réponse du jeu n’indique la condition d’un vendeur. Ce que le texte de l’élément cite lui-même et que l’add-on peut comparer n’y figure pas. Inconvénient : les éléments apportés par une mise à jour plus récente sont lus d’après leur seul texte jusqu’à ce que le fichier soit refait |
| une quête ne compte que si ce personnage l’a faite | sur les 172 conditions de quête que les tables du jeu contiennent pour les éléments de décoration, 147 sont marquées comme valables pour tout le compte, et `IsQuestFlaggedCompletedOnAccount` dit alors oui. Pourtant, des joueurs signalent, de décembre 2025 à mai 2026, que des vendeurs refusent, et des maîtres de jeu parlent d’un bug ; d’autres ont pu acheter. L’utilisateur s’était plaint justement d’être envoyé pour rien, la raison cite donc plutôt l’autre personnage. Inconvénient : là où le vendeur vendrait, l’add-on dit non. Une seule quête vaut pour tout le compte (`account` dans `VendorNeeds.lua`) : elle ouvre le lieu du vendeur, quel que soit le personnage qui l’a faite |
| un vendeur caché à une classe bloque pour cette classe | Val’zuun n’est plus là pour les voleurs, comme des joueurs le signalent de décembre 2025 à décembre 2026 ; l’un d’eux le voit encore avec un voleur sur plusieurs. `notclass` dans `VendorNeeds.lua` |
| la liste est affichée encore une fois 2 secondes après une recherche | le jeu n’envoie le nom d’une quête qu’après qu’on l’a demandé ; jusque-là, la raison affiche le numéro de la quête |
| les vendeurs réservés à l’autre faction sont écartés : neuf lieux par leur identifiant de zone dans `Scanner.lua`, des vendeurs isolés ailleurs par `side` dans `VendorSpots.lua` ; un élément qu’eux seuls vendent compte comme venant d’ailleurs | signalé par un joueur : la liste mélangeait les vendeurs des Rivages de Tranchevent et du cap Fondateur. Le jeu ne peut pas trancher ici : sa table marque presque tous les vendeurs des deux zones pour les deux factions. Les noms des lieux viennent du jeu (`C_Map.GetAreaInfo`). `C_Housing.DoesFactionMatchNeighborhood` n’aide pas : cette fonction porte sur un quartier, pas sur un vendeur ou une zone |
| un élément figure chez chaque vendeur que son texte cite ; le suivi du jeu ne compte que si le texte ne cite personne | signalé par un joueur : il manquait des vendeurs. La liste prenait le seul vendeur que le suivi cite pour un élément, et il n’en cite aucun pour 227 éléments dont le texte en cite un. Sur les données de la 12.1.7, un personnage sans aucun élément voit maintenant 242 vendeurs au lieu de 170 côté Horde, et 250 au lieu de 182 côté Alliance. Le suivi cite aussi des visiteurs et des vendeurs de test, comme T.J. Tintinnabourse aux Portes de Forgefer, et pour un élément un enfant qui ne vend rien. Il est quand même interrogé pour chaque élément : le clic doit savoir où le jeu guide |
| les éléments que le joueur possède restent cités par leur nom chez leurs vendeurs, et la ligne d’état compte les vendeurs chez qui rien ne manque | signalé par un joueur : un élément que vend le collectionneur Xorik manquait dans la liste. Le joueur le possédait très probablement : le jeu le donne pour une quête, même faite il y a longtemps. Dans la 12.1.7, c’est le cas de 262 éléments, et des vendeurs en vendent 260 ; la liste les omettait sans un mot. Pour les noms, la recherche demande tout le catalogue, et non plus seulement ce que le filtre du jeu appelle non obtenu. Les vendeurs chez qui rien ne manque n’ont pas de ligne, car la liste sert à faire ses achats |
| le chemin vers un vendeur vers lequel le jeu ne guide pas vient de `VendorSpots.lua`, sans suivi | suivre un élément mène au seul vendeur que le jeu cite pour lui. Une ligne du fichier contient des éléments, pas des noms : `decor, n` est le n-ième vendeur que cite le texte de cet élément, ce qui vaut dans toutes les langues. Inconvénient : une mise à jour qui déplace un tel vendeur ou en apporte un nouveau exige un nouveau fichier |
| un tel vendeur reçoit une entrée propre à l’add-on sous le suivi des objectifs du jeu | signalé par un joueur : un tel clic n’affichait plus rien sous les quêtes. Suivre un élément du vendeur n’est pas une solution : sur les données de la 12.1.7, le suivi citerait un autre vendeur, un autre lieu ou aucun pour 26 vendeurs côté Horde et 35 côté Alliance, et il ne connaît aucun élément de 56 et 55 vendeurs. L’entrée n’est pas un module du suivi : le jeu met à jour ses modules en un seul passage avec les quêtes, et le code d’un add-on dans ce passage peut bloquer les boutons des objets de quête en combat. Elle ne fait donc qu’accompagner le suivi des objectifs, par son arrière-plan et par des hooks sur `OnShow`, `OnHide`, `SetCollapsed` et `UpdateSystem`. Quand le suivi est vide, l’entrée prend à la place l’ancre de la colonne de droite du jeu : le jeu ne place le suivi que lorsqu’il se remplit, et une colonne vide n’a pas de largeur à laquelle s’accrocher. Inconvénient : sous un suivi qui occupe toute la hauteur de l’écran, elle n’est pas visible |
| un clic sur cette entrée est un clic sur son vendeur dans la fenêtre | signalé par un joueur : l’entrée n’était pas cliquable. Dans la liste du jeu, le nom ouvre la carte et le repère à côté guide ; ici, les deux guident, car il faudrait expliquer un second sens |
| sans TomTom, un tel emplacement devient un repère sur la carte du jeu ; la discussion ne le donne que si la carte n’accepte pas de repère | la navigation du jeu guide vers son repère. Inconvénient : le jeu ne garde qu’un repère, celui de l’add-on remplace donc celui du joueur ; que le jeu y guide n’est pas testé |
| les vendeurs qu’aucun texte ne cite ont leur nom dans les fichiers de langue (`VENDOR_<number>`) | aucune réponse du jeu ne donne à un add-on le nom d’une créature qu’il n’a pas rencontrée |
| l’add-on s’appelle Decor Scout et s’ouvre avec `/decorscout` ; son dossier et ce dépôt s’appellent `decor-scout` | CurseForge a déjà un Housing Vendor, qui s’ouvre avec `/hv`, et un Decor Vendor, nom que le précédent nom de cet add-on, Missing Decor Vendors, contenait en entier. CurseForge veut des noms qui se distinguent, et avec deux add-ons sur une même commande, le jeu choisit l’un ou l’autre. Le nom est le même dans toutes les langues, dans la fenêtre comme sur la page du projet ; jusqu’à la 0.1.2.1, les quatre autres langues avaient leurs propres titres. `/hv`, la première commande, marche encore, mais tout autre add-on qui l’utilise la reçoit : `Core.lua` l’inscrit dans `hash_SlashCmdList` du jeu, où les autres l’écrasent. Le dossier suit le nom, car les messages d’erreur du jeu affichent le dossier ; jusqu’à la 0.1.2.0, c’était `housing-vendors` |
| l’or n’est pas vérifié | souhait de l’utilisateur ; l’or est rarement la limite |
| une condition ou un prix non vérifiable compte comme manquant | dans le doute, le choix le plus sûr : la liste dit non, et le joueur peut quand même aller voir |
| un clic guide vers chaque vendeur de la liste, même là où rien n’est achetable ; la discussion donne alors la première raison | souhait de l’utilisateur, qui ne voulait pas non plus d’une phrase qui le dise ; la ligne et l’infobulle indiquent ce qui manque avant le clic |
| un clic vérifie de nouveau | les monnaies, objets, réputations, hauts faits et évènements saisonniers peuvent changer après la recherche |
| recherche seulement quand la fenêtre est ouverte | aucune charge pour le jeu quand personne ne regarde |
| pas de mise à jour en direct quand la fenêtre est ouverte, pas de position enregistrée | pas demandé ; ouvrir la fenêtre ou cliquer sur **Rechercher à nouveau** montre l’état actuel |
| les données de vendeur manquantes sont redemandées après un délai (2 secondes, 3 fois) | marche sans savoir quel évènement du jeu annonce les données ; non testé dans le jeu |
| TomTom facultatif, navigation du jeu activée à chaque clic sur un vendeur vers lequel le jeu guide | la navigation du jeu marche sans TomTom et mène d’un continent à l’autre, ce que la flèche de TomTom ne peut pas faire |
| un emplacement avec un texte de point de passage n’est pas donné à TomTom | c’est une étape en chemin, comme un portail |
| les étiquettes sont comparées aux mots du jeu lui-même, sans tenir compte des majuscules | pareil dans toutes les langues ; les mots composés allemands comme `Weltquest` comptent aussi |
| les hauts faits sont trouvés par leur nom dans la catégorie que cite le texte, puis dans une catégorie dont le titre contient ses mots ou dont elle contient les mots ; une catégorie que la fenêtre affiche sans un tel haut fait bloque, une catégorie qu’elle n’affiche pas laisse compter chaque haut fait de ce nom | le texte ne donne pas de numéro de haut fait. La fenêtre omet les hauts faits de l’autre faction et ceux qui sont cachés, un homonyme dans une autre catégorie ne doit donc pas décider : en espagnol, `¡A la mar!` se trouve dans Battle for Azeroth pour une faction et dans le fief pour l’autre. Certains textes écrivent une catégorie à leur façon (`The War Within` pour `War Within`, `Dungeons von Legion`) ; des mots entiers, pour que l’allemand `Berufe` ne contienne pas `Ruf`. Vérifié avec les données de la 12.1.7 en cinq langues, pour les deux factions : aucune fausse correspondance parmi les conditions dont les données ne citent le haut fait qu’une fois dans sa catégorie. Cinq conditions chez des vendeurs de la Horde à Zuldazar citent un haut fait que l’Alliance a sous le même nom dans la même catégorie, ce que l’add-on ne pourrait pas distinguer ; un personnage de l’Alliance ne voit pas ces vendeurs dans la liste |
| les noms de hauts faits sont comparés seulement par lettres et chiffres | les textes français écrivent un tiret là où la liste des hauts faits écrit un deux-points. Passer seulement en minuscules laissait échapper 62 noms français sur 242 ; comparer par lettres et chiffres laisse échapper de 1 à 8 offres sur 254 par langue |
| les hauts faits sont lus dans les lignes que montre la fenêtre des hauts faits, plus chaque étape de chaque série | la fenêtre montre une série sur une seule ligne, n’importe laquelle de ses étapes peut être une condition, et l’index au-delà de ces lignes n’est pas documenté |
| parmi les hauts faits que laisse la catégorie, un haut fait écrit exactement ainsi passe en premier ; les lettres et chiffres seulement s’il n’y en a pas | l’italien a deux hauts faits dont les noms ne diffèrent que par les majuscules |
| les hauts faits sont relus après l’obtention d’un haut fait absent de la liste déjà lue, et une fois quand la liste des hauts faits du compte arrive | un clic juste après l’obtention d’un haut fait caché doit le voir. Les lire coûte une longue image (80 à 130 ms de Lua sur les données de la 12.1.7, mesuré hors ligne), un haut fait déjà présent dans cette liste ne provoque donc pas de relecture. La liste peut arriver après la première vérification |
| les noms de faction sont comparés sans tenir compte des majuscules ni des espaces insécables ; un nom que la liste ne connaît pas est essayé encore une fois sans un article de début tiré des fichiers de langue ; un nom que la liste des réputations contient deux fois doit donner la même réponse pour les deux | les textes français écrivent certains noms en minuscules (`concordat de Valdrakken`) ; les textes allemands écrivent une espace insécable là où la liste écrit une espace (`Schwarzmeer AG`), et la liste française écrit certains noms avec une espace insécable. Certains textes mettent un article devant un nom que la liste écrit sans (`The Golden Lotus`, `Les Souffrenuit`, `Los Defensores del Honor`) : 15 offres dans la 12.1.7. `Cartel Baille-Fonds` figure deux fois dans la liste |
| un clic qui ne place aucun point de passage, faute d’emplacement connu, retire le dernier de l’add-on | aucune flèche ne doit mener à un autre vendeur que celui du dernier clic |
| l’add-on met fin à la navigation du jeu qu’il a activée, même si elle menait à un élément que vous suivez ; il retient ce qu’il a activé au dernier clic, pas qui l’a activé en dernier | un clic peut mener à un élément que vous suivez déjà ; sa flèche doit quand même disparaître au prochain clic qui mène ailleurs. Savoir qui l’a activée en dernier exigerait les évènements de guidage du jeu, non testés dans le jeu, et une erreur à cet endroit laisserait la flèche de l’add-on active. Inconvénient : un suivi ou une navigation activés par l’add-on, que vous arrêtez puis reprenez, prennent fin au prochain clic dans l’add-on qui mène à un autre élément ou ne place aucun point de passage |
| une ligne de bâtiment de fief bloque ; son mot est dans les fichiers de langue | le vendeur ne se trouve que dans ce bâtiment, et l’add-on ne regarde pas dans le fief ; aucune chaîne du jeu ne correspond au mot de l’étiquette dans toutes les langues |
| avec un prix d’évènement saisonnier, la ligne du texte sur l’évènement est laissée au calendrier | les textes de la fête des Brasseurs disent `Disponible uniquement pendant la fête des Brasseurs`, exactement ce que vérifie le calendrier ; la ligne seule bloquerait l’élément toute l’année |
| un haut fait compte pour chaque vendeur de son élément | il est lié à l’élément ; dans 10 textes, seul le premier de plusieurs vendeurs le cite |
| les lignes de quête et de rang de renom ne comptent que pour les éléments que `VendorNeeds.lua` ne contient pas, et alors elles bloquent | un add-on ne peut pas voir une quête par son nom. Là où la condition du vendeur est connue, la ligne n’apporte rien : pour 99 éléments, elle cite une chasse au trésor que les vendeurs ne demandent pas. Inconvénient : un élément d’une mise à jour plus récente avec une telle ligne ne compte pas comme achetable, même si la quête n’est qu’une autre source |
| une entrée de `VendorNeeds.lua` vaut pour chaque vendeur de son élément, sauf ceux dont la ligne dans `VendorSpots.lua` l’indique comme `free` | on connaît trois éléments dont les vendeurs demandent des choses différentes ; cela ne justifie pas un nom de vendeur dans chaque entrée |
| les lignes d’évènement saisonnier et de boutique, les vendeurs des Marcheurs du temps et les marchands des initiatives bloquent | un add-on ne peut pas voir combien de temps dure « juste avant » un évènement, ce que vous avez acheté dans la boutique, ni quels Marcheurs du temps ou quelle initiative sont en cours ; c’est le choix le plus sûr |
| les vendeurs d’évènements saisonniers sont reconnus à leur prix et vérifiés avec le calendrier | seuls les vendeurs d’évènements saisonniers acceptent les Flocons enchantés, les Jetons de la fête des Brasseurs et les Bonbons farceurs. L’évènement est reconnu par son identifiant et ses icônes de calendrier, que partagent ses copies régionales. Inconvénient : le calendrier se charge sur demande, la première recherche après la connexion peut donc les afficher comme non vérifiables |
| les vendeurs des Marcheurs du temps sont reconnus à l’Insigne distordu dans le temps, les marchands des initiatives au Bon communautaire | eux seuls l’acceptent |
| un clic suit un élément du vendeur, en premier un élément que le joueur suit déjà | les repères de carte et le suivi des objectifs de Blizzard ne demandent l’emplacement d’un vendeur que pour un contenu suivi ; on n’a pas testé si le jeu répond pour un élément non suivi. Un élément déjà suivi ne prend pas de nouvelle place parmi les 15 que le jeu permet |
| la discussion dit que le jeu guide « s’il connaît le chemin » | l’add-on ne demande pas au jeu s’il connaît un itinéraire : `C_ContentTracking.IsNavigable` n’est pas testé dans le jeu. Là où il n’en connaît pas, le suivi des objectifs du jeu le dit |
| une réponse du suivi sans zone ne compte que si le texte contient le nom du vendeur | dans la 12.1.7, les données citent cinq vendeurs sans zone pour 83 éléments, dont un vendeur de test (`Decor Z. Tauren`) comme seul vendeur pour 19 d’entre eux ; dans la liste, ils mèneraient là où il n’y a personne |
| une recherche lit 100 entrées du catalogue par image ; la liste des hauts faits est lue en une seule image | mesuré hors ligne sur les données de la 12.1.7, remplaçant du jeu compris : 15 à 24 ms par image pendant environ 30 images, et une fois par session environ 20 ms de plus pour la liste des vendeurs et 80 à 130 ms pour celle des hauts faits. Répartir la liste sur plusieurs images exigerait un second parcours à côté de celui du catalogue ; une seule longue image connue est le moindre risque |
| la recherche de vendeur essaie deux numéros ; si le texte de l’élément ne cite aucun des deux vendeurs, seule compte la réponse au numéro du suivi | le jeu ne documente pas lequel il attend ; le texte de l’élément décide. Le numéro de l’élément peut appartenir à un autre objet de collection, dont la liste montrerait le vendeur. Supprimer l’autre une fois que `/decorscout debug` montre la réponse dans le jeu |

## L’essayer dans le jeu

Lancez ceci dans PowerShell depuis le dossier du dépôt. Changez le chemin si votre jeu est installé ailleurs.

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
```

Le script copie `apps\desktop` vers `...\Interface\AddOns\decor-scout`, sans le dossier `tests` ni le fichier
`VERSION`, et supprime de ce dossier les fichiers qui n’appartiennent plus à l’add-on. Rien d’autre dans
`AddOns` n’est touché. Il s’arrête avec un message si le dossier `AddOns` n’existe pas. Pour des fichiers
modifiés, `/reload` suffit ; un nouveau fichier ou un TOC modifié exige un redémarrage du jeu.

`/decorscout debug` affiche les compteurs de la dernière recherche ; voir [Dépannage](troubleshooting.md).
