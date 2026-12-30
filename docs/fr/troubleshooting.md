# Dépannage

Dans le jeu, tous les vendeurs n’ont pas encore été visités. Si quelque chose ne marche pas ou s’il manque un
vendeur, tapez `/decorscout debug` et envoyez les lignes affichées avec une description en ouvrant une
[issue](https://github.com/sorglos-it/decor-scout/issues).

## Un élément de décoration ou un vendeur n’est pas dans la liste

Regardez d’abord si vous possédez déjà l’élément. Un seul exemplaire suffit, même si vous ne l’avez jamais
acheté : le jeu en offre un pour beaucoup de quêtes et de hauts faits, même accomplis il y a longtemps.

- Survolez le vendeur : `Vous avez déjà : ...` cite les éléments, 12 au plus ; le reste est seulement compté.
- Le vendeur n’a pas de ligne du tout : vous avez peut-être déjà tout chez lui. La ligne d’état compte ces
  vendeurs, par exemple `Vendeurs chez qui vous avez déjà tout : 9.`
- Dans le catalogue d’éléments de décoration du jeu, survolez l’élément : si vous lisez
  `Total possédé : 1 (éléments placés : 0 ; en réserve : 1)`, ou un nombre plus élevé, vous le possédez.

## Messages de la ligne d’état

| Message | Signification | Que faire |
| --- | --- | --- |
| `Recherche dans le catalogue... 40 %` | la recherche est en cours | attendre |
| `Vendeurs : 12, éléments de décoration manquants : 154.` | la recherche est terminée | rien |
| `..., encore en chargement : 30.` | le texte de 30 éléments ne cite aucun vendeur, et le jeu n’a pas encore dit d’où ils viennent ; l’add-on cherche encore tout seul, jusqu’à 3 fois | attendre, ou cliquer sur **Rechercher à nouveau**. Si le nombre ne change pas, voyez la recherche des vendeurs dans [Fonctionnement](how-it-works.md), Lacunes connues |
| `Vendeurs chez qui vous avez déjà tout : 9.` | 9 vendeurs n’ont pas de ligne, car vous possédez tous les éléments que l’add-on connaît chez eux | rien |
| `Entrées du catalogue illisibles : 2.` | 2 entrées du catalogue ont causé une erreur et ont été ignorées. Comme elles peuvent manquer chez n’importe quel vendeur, la ligne ne dit alors pas où vous avez déjà tout | `/decorscout debug` affiche la première erreur ; merci de la signaler |
| `Le logis n’est pas disponible dans cette version du jeu.` | le catalogue d’éléments de décoration ou le suivi des collections manque dans le jeu | utiliser World of Warcraft Retail, mise à jour 12.0.5 ou plus récente |
| `Le catalogue d’éléments de décoration n’a pas répondu. Réessayez dans un instant.` | pas de réponse en 10 secondes | cliquer sur **Rechercher à nouveau** |

## Le message dans une liste vide

| Message | Signification | Que faire |
| --- | --- | --- |
| `Les vendeurs d’éléments de décoration qui vous manquent apparaissent ici.` | aucun vendeur trouvé | vous possédez peut-être tous les éléments vendus par des vendeurs ; ou les données sont encore en chargement : cliquer sur **Rechercher à nouveau** |

## Messages dans la discussion

Chaque ligne commence par `Decor Scout:` en bleu ; le tableau ne le répète pas.

| Message | Signification | Que faire |
| --- | --- | --- |
| `Point de passage placé : Jorid (Dornogal).` | TomTom a le point de passage ou, sans TomTom, la carte du jeu a un repère. La navigation du jeu guide aussi, quand elle connaît un itinéraire, sauf avec TomTom vers un vendeur dont le jeu ne connaît pas le chemin : là, TomTom guide seul. Quand elle n’en connaît pas, le suivi des objectifs du jeu affiche `Itinéraire non disponible`. La flèche de TomTom s’affiche tant que vous êtes sur le continent du vendeur et hors d’une instance | suivre la flèche de TomTom, et celle du jeu s’il en affiche une |
| `Le jeu vous guide vers Jorid (Dornogal) s’il connaît le chemin.` | TomTom n’est pas installé, ou le jeu n’a pas donné d’emplacement pour TomTom ; la navigation du jeu guide quand elle connaît un itinéraire. Quand elle n’en connaît pas, le suivi des objectifs du jeu affiche `Lieu non disponible` ou `Itinéraire non disponible` | suivre la flèche du jeu. Si TomTom est installé et que ce message s’affiche pour chaque vendeur, merci de le signaler |
| `Kil’rip (crête de Givrefeu): Mur-de-Givre 51.4, 61.0` | TomTom n’est pas installé, le jeu lui-même ne guide pas vers ce vendeur, et il n’accepte pas de repère sur cette carte. La discussion donne donc l’emplacement : le nom de la carte, puis le pourcentage depuis la gauche et depuis le haut | ouvrir cette carte et aller à cet endroit, ou installer TomTom et cliquer de nouveau |
| `Requiert Conseil de Dornogal : Renom 10`, ou une autre raison du tableau suivant | pour autant que l’add-on puisse le savoir, vous ne pouvez rien acheter chez le vendeur sur lequel vous avez cliqué. Le chemin est donné quand même, sur une ligne à part | voir le tableau suivant |
| `Aucun point de passage. Cravitz Lorent (Allée du meurtre)` | le jeu lui-même ne guide pas vers ce vendeur, et l’add-on ne sait pas où il se trouve | chercher le vendeur dans cette zone, et merci de le signaler |
| `Aucun point de passage. La limite de suivi a été atteinte.` | vous suivez déjà 15 objets de collection (apparences et éléments de décoration) ; les quêtes et les hauts faits ne comptent pas. Ce message ne s’affiche que pour les vendeurs dont l’add-on ne connaît pas lui-même l’emplacement | arrêter un suivi dans la partie **Collections** du suivi des objectifs (Maj+clic dessus) et cliquer de nouveau |
| `Aucun point de passage. Vous ne pouvez pas suivre cet objet` | le jeu refuse de suivre cet élément | chercher le vendeur vous-même |
| `/decorscout ouvre la liste. /decorscout debug affiche ce que l’add-on a trouvé.` | vous avez tapé une commande inconnue | utiliser `/decorscout` ou `/decorscout debug` |

## Pourquoi vous ne pouvez pas acheter

La première raison figure en rouge dans la ligne du vendeur et, après un clic, dans la discussion.

| Raison | Signification | Que faire |
| --- | --- | --- |
| `Pas assez de Cristaux de résonance : 300 sur 750` | vous n’avez pas assez de cette monnaie ou de cet objet. Les textes de quelques éléments indiquent un prix plus élevé que celui du vendeur (voir Lacunes connues dans [Fonctionnement](how-it-works.md)) | en récolter plus, ou regarder le prix chez le vendeur |
| `Requiert Conseil de Dornogal : Renom 10` | votre réputation est trop basse | l’augmenter d’abord |
| `Requiert Fermier Fung : Amical (non vérifiable)` | l’add-on ne peut pas comparer cette condition de réputation | la vérifier dans votre fenêtre de réputation |
| `Requiert le haut fait : Prêt à la guerre` | votre compte n’a pas ce haut fait | l’obtenir d’abord |
| `Requiert le haut fait : Prêt à la guerre (non vérifiable)` | l’add-on n’a pas trouvé ce haut fait par son nom dans la catégorie citée par le texte, par exemple parce que la fenêtre des hauts faits ne montre pas ceux de l’autre faction, ou il l’a trouvé plusieurs fois et seuls certains sont accomplis | le chercher dans la fenêtre des hauts faits |
| `Requiert la quête : Le dernier message du prophète` | le vendeur ne vend cet élément qu’après cette quête, et le personnage que vous jouez ne l’a pas faite | faire d’abord la quête |
| `Requiert la quête : Le dernier message du prophète (c’est fait avec un autre de vos personnages)` | un autre de vos personnages a fait la quête, pas celui que vous jouez. Des joueurs signalent que les vendeurs refusent alors souvent de vendre, bien que le jeu considère la quête comme faite pour tout le compte | se connecter avec le personnage qui a fait la quête et acheter avec lui |
| `Requiert le haut fait : Confrontation imminente (c’est fait avec un autre de vos personnages)` | chaque personnage obtient ce haut fait pour lui seul, et celui que vous jouez ne l’a pas | se connecter avec le personnage qui l’a, ou l’obtenir avec celui que vous jouez |
| `Requiert le trésor : Coffre-fort extra-fort` ou `Requiert un acte de mécénat` | le vendeur ne vend cet élément qu’une fois que le personnage que vous jouez a trouvé ce trésor ou utilisé un tel acte | trouver d’abord le trésor ou se procurer l’acte |
| `Seulement pour : Moine` | seul un personnage de cette classe ou de cette race peut atteindre le vendeur ou acheter chez lui, par exemple dans un domaine de classe | se connecter avec un tel personnage. Pour `Dracthyr`, il suffit aussi d’être Exalté auprès des Serres-Noires (Horde) ou des Gardes d’obsidienne (Alliance) |
| `Seulement pour les joueurs qui en possèdent déjà un` | cet élément venait d’une promotion, et le vendeur ne vend que des exemplaires supplémentaires | rien : sans le premier, vous ne pouvez pas l’acheter |
| `Pas pour : Voleur` | des joueurs signalent que ce vendeur n’est plus là pour les personnages de cette classe | se connecter avec un personnage d’une autre classe |
| `Le vendeur demande autre chose (non vérifiable)` | le vendeur a une condition qu’un add-on ne peut pas voir, par exemple un passage par la Recherche de groupe | regarder l’élément chez le vendeur, son infobulle indique la condition |
| `Quête : ... (non vérifiable)` | une mise à jour plus récente que la 12.1.7 a apporté cet élément. Son texte cite une quête, ou un rang de renom (`Renom : ...`), et l’add-on ne sait pas si le vendeur l’exige | regarder l’élément chez le vendeur |
| `Boutique (non vérifiable)` | un vendeur ne vend cet élément qu’une fois que vous l’avez obtenu dans la boutique en jeu ou par une promotion | si vous l’avez obtenu ainsi, l’acheter chez le vendeur |
| `Requiert le bâtiment : Comptoir (non vérifiable)` ou `Bâtiment : cabinet d’enchanteur (non vérifiable)` | le vendeur se trouve dans un bâtiment de fief, et l’add-on ne regarde pas dans votre fief | si vous avez ce bâtiment, y aller |
| `Disponible à l’achat juste avant la Sanssaint (non vérifiable)` | d’après le texte du jeu, cet élément est vendu peu avant un évènement saisonnier ; le calendrier ne dit pas combien de temps avant | y aller peu avant l’évènement |
| `Vendeur présent seulement pendant son évènement` | un vendeur d’évènement saisonnier, et le calendrier du jeu montre que son évènement n’est pas en cours | y aller pendant l’évènement |
| `Vendeur présent seulement pendant son évènement (non vérifiable)` | un vendeur des Marcheurs du temps (Insignes distordus dans le temps), un marchand d’une initiative de quartier (Bons communautaires), l’un des trois éléments des vendeurs saisonniers des zones de logis dont le texte ne cite aucun évènement, la vendeuse qui se déplace avec la poussée onirique, ou un vendeur d’évènement saisonnier alors que le calendrier n’est pas chargé, est verrouillé (en donjon, raid, champ de bataille ou arène, ou pendant un combat de boss), ou que son filtre **Évènements saisonniers** est désactivé | Marcheurs du temps, initiative : y aller pendant qu’ils sont en cours. Évènement saisonnier : activer **Évènements saisonniers** sous **Filtres** dans le calendrier du jeu, puis cliquer sur **Rechercher à nouveau** hors d’une instance |
| `Prix illisible.` | l’add-on n’a pas trouvé le prix, il ne peut donc pas le vérifier | regarder le prix dans le catalogue |

## Mentions dans l’infobulle

| Mention | Signification |
| --- | --- |
| `Prix illisible.` | l’add-on n’a pas trouvé le prix de ce vendeur dans le texte de l’élément, donc l’élément ne compte pas comme achetable |
| `(non vérifiable)` | une condition que l’add-on ne peut pas comparer (réputation, un haut fait introuvable ou trouvé plusieurs fois, une quête ou un rang de renom que seul le texte cite, un bâtiment de fief, une ligne d’évènement saisonnier ou de boutique, un vendeur des Marcheurs du temps ou d’une initiative, un calendrier illisible ou qui masque les évènements saisonniers), donc l’élément ne compte pas comme achetable |
| `(c’est fait avec un autre de vos personnages)` | le personnage que vous jouez n’a pas fait la quête ou n’a pas obtenu le haut fait, et le vendeur peut refuser de lui vendre |
| `300/750` en rouge | vous avez 300 des 750 nécessaires |
| `Objet 12345`, `Monnaie 3008` ou `Requiert la quête : 37322` au lieu d’un nom | le jeu n’a pas encore envoyé le nom. Survolez de nouveau la ligne ; la raison en rouge dans la liste se met à jour après **Rechercher à nouveau** |

## Ce qu’affiche `/decorscout debug`

Deux lignes, et une troisième après une erreur, chacune après `Decor Scout:` comme toute ligne de l’add-on
dans la discussion. Les nombres ci-dessous sont inventés ; ils ne montrent que la forme.

1. `Catalogue 2088, manquants 920, chez des vendeurs 640, ailleurs 250, en chargement 30, illisibles 0. Vendeurs 85, prix illisible 4, conditions non vérifiées 2. Suivi oui, TomTom oui.`
   Combien d’entrées du catalogue sont arrivées, combien d’éléments vous manquent, combien de ceux-ci sont
   vendus par des vendeurs, viennent d’ailleurs ou sont encore en chargement, combien d’entrées ont échoué, le
   nombre de vendeurs, combien de prix et de conditions n’ont pas pu être vérifiés, si le suivi des
   collections du jeu est actif et si TomTom est chargé.
2. `Recherche des vendeurs : 320 par la cible, 320 par l’élément de décoration, 0 non confirmés.` Pour combien
   d’éléments manquants le suivi du jeu a cité un vendeur, et quelle façon de demander a marché. Non
   confirmés : le texte de l’élément ne cite pas ce vendeur. Merci de signaler ces nombres : ils décident
   quelle façon la prochaine version gardera.
3. Seulement après une erreur : `Première erreur : ...` avec le texte de la première erreur.
