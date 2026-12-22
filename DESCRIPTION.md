# Descriptifs du mod

## Une ligne (titre / accroche)

Traduction française complète de Puppergeist — installation en 2 minutes, sauvegarde automatique des fichiers d'origine, désinstallation propre.

## Court (Steam, page itch.io, README)

Traduction française de Puppergeist. Menus, options, dialogues, démo, crédits et images de score passent en français. Un simple double-clic sur le script Windows (ou une commande sous Linux) installe la traduction, sauvegarde les fichiers d'origine, la retire, ou vérifie son état. Compatible Windows, Linux et Steam Deck. Le jeu revient à l'anglais dès que le mod est désinstallé.

## Long (page itch.io, dépôt GitHub)

Ce mod traduit Puppergeist en français : menus, options, dialogues, textes de démo, crédits et images de score (« Chien Vedette !! », « Bon Garçon ! », « Ouaf... »). Le menu Langue affiche « Français ».

**Simple.** Décompressez l'archive, lancez `Traduction-Francaise.bat` sous Windows ou `bash Traduction-Francaise.sh` sous Linux, choisissez « Installer ». Le script trouve le dossier du jeu tout seul, y compris sur un autre disque ou une autre bibliothèque Steam. Pour les pressés, une installation manuelle en trois étapes est expliquée dans le guide.

**Propre.** Le mod remplace cinq fichiers du jeu : `Assembly-CSharp.dll`, `sharedassets2.assets` (les dialogues), deux bundles de localisation et `catalog.bin` (qui contient les CRC des bundles). Avant de les remplacer, le script copie les originaux dans un dossier `backup`. Une option « Désinstaller » les restaure et le jeu redevient anglais, comme avant.

**Sûr.** Avant d'installer, le script vérifie que le jeu est fermé, que les cinq fichiers du jeu sont bien présents et que la sauvegarde est cohérente. Chaque copie est comparée à l'original pour confirmer que l'installation est correcte. Une option « État » indique si la traduction est installée, si le jeu est propre, ou si une mise à jour Steam a modifié un fichier.

**Sans dépendance.** Pas de logiciel tiers, pas de compte, rien à installer en dehors du jeu.

**Compatibilité.** Windows, Linux et Steam Deck. Les fichiers du mod sont identiques sur toutes les plateformes.

**En cas de mise à jour du jeu.** Si une mise à jour Steam change les fichiers de localisation, la traduction peut devenir partielle. L'option « État » le signale ; il suffit alors de vérifier l'intégrité du jeu dans Steam, de supprimer le dossier `backup`, puis de réinstaller le mod ou de signaler le problème pour qu'il soit reconstruit.
