# Traduction française — Puppergeist

[FR] Traduction complète du jeu en français : menus, options, dialogues, démo, crédits et images de score. Installation en 2 minutes, désinstallation propre, sauvegarde automatique des fichiers d'origine.

**Téléchargement :** [LIEN DU MOD — à coller ici]

---

## Ce que contient le mod

Cinq fichiers, qui remplacent les fichiers anglais du jeu :

- `Puppergeist_Data/Managed/Assembly-CSharp.dll` — affiche « Français » dans le menu Langue.
- `Puppergeist_Data/sharedassets2.assets` — dialogues (Yarn Spinner) en français.
- `Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-string-tables-english(en)_assets_all.bundle` — textes français.
- `Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-assets-english(en)_assets_all.bundle` — images de score françaises (« Chien Vedette !! », « Bon Garçon ! », « Ouaf... »).
- `Puppergeist_Data/StreamingAssets/aa/catalog.bin` — met à jour les CRC des deux bundles modifiés, pour que le jeu accepte de les charger.

Le script sauvegarde les cinq fichiers d'origine dans un dossier `backup` avant de les remplacer. La désinstallation les restaure et le jeu revient en anglais.

---

## Installation — Windows (recommandé)

1. Décompressez l'archive du mod dans un dossier, par exemple `Documents\Puppergeist-FR`.
2. Fermez Puppergeist s'il est ouvert.
3. Double-cliquez sur **`Traduction-Francaise.bat`**.
4. Le script détecte tout seul le dossier du jeu. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. Les textes sont en français.

« Traduction française installée dans : ... » = c'est bon.

### Installation manuelle (si le script échoue)

L'installation manuelle ne crée pas de sauvegarde automatique. Sauvegardez d'abord les cinq fichiers d'origine au même endroit.

1. Dans Steam : clic droit sur **Puppergeist** → **Gérer** → **Parcourir les fichiers locaux**.
2. Copiez le dossier `mod/Puppergeist_Data` du mod par-dessus celui du jeu (acceptez de remplacer les 5 fichiers).
3. Lancez le jeu. Pour revenir en anglais, restaurez vos copies d'origine ou utilisez « Vérifier l'intégrité des fichiers du jeu » dans Steam.

### Le jeu est sur un autre disque ?

Le script lit les bibliothèques Steam et trouve le jeu où qu'il soit. S'il ne le trouve pas, lancez :

```
Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Puppergeist"
```

Le chemin `--path` pointe vers le dossier **Puppergeist** (celui qui contient `Puppergeist_Data`).

---

## Installation — Linux / Steam Deck

1. Décompressez l'archive du mod.
2. Ouvrez un terminal dans ce dossier.
3. Fermez le jeu, puis lancez :

```
bash Traduction-Francaise.sh
```

4. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. Les textes sont en français.

Sur Steam Deck, faites-le en mode Bureau. Le script détecte Steam (`~/.steam`, `~/.local/share/Steam`, Flatpak, `/media`, `/mnt`, `/run/media`).

### Sans menu

```
bash Traduction-Francaise.sh install
bash Traduction-Francaise.sh uninstall
bash Traduction-Francaise.sh status
```

Si le jeu n'est pas détecté :

```
bash Traduction-Francaise.sh install --path "/chemin/.../steamapps/common/Puppergeist"
```

---

## Désinstaller

Relancez le script et choisissez **`2`** (Désinstaller). Il restaure les cinq fichiers d'origine depuis `backup`. Le jeu revient en anglais.

En ligne de commande : remplacez `install` par `uninstall`.

Ne supprimez pas le dossier `backup` avant la désinstallation : sans lui, le script ne peut pas restaurer les originaux. Dans ce cas, utilisez « Vérifier l'intégrité des fichiers du jeu » dans Steam.

---

## Vérifier l'installation

Choisissez **`3`** (État) dans le menu. Le script affiche pour chaque fichier :

- `installe (identique au mod)` — tout va bien.
- `original (jeu non modifie)` ou `original (sauvegarde)` — le jeu est en anglais, le mod n'est pas actif.
- `absent` — un fichier du jeu manque ; vérifiez l'intégrité dans Steam.
- `present mais different du mod (jeu mis a jour ?)` — une mise à jour Steam a changé un fichier. Le mod doit être réinstallé ou reconstruit : signalez-le sur la page du mod.

---

## Problèmes fréquents

**Le jeu reste en anglais**
- Le jeu était-il fermé pendant l'installation ? Fermez-le et recommencez.
- Vérifiez que le script a bien écrit dans le dossier `steamapps/common/Puppergeist` (pas dans un autre jeu).
- Choisissez **`3`** (État) pour voir ce que le script voit.
- Dans le jeu, ouvrez **Options** → **Langue** et choisissez **Français**.

**« Le jeu est lancé »**
- Fermez complètement le jeu (vérifiez avec le Gestionnaire des tâches / `pgrep` sous Linux) et relancez le script.

**« Jeu introuvable automatiquement »**
- Passez la racine du jeu à la main avec `--path "chemin complet"` (le dossier `Puppergeist`).

**« Le fichier du jeu a changé depuis la sauvegarde »**
- Une mise à jour Steam a modifié le jeu. Dans Steam : « Vérifier l'intégrité des fichiers du jeu », supprimez le dossier `backup`, puis réinstallez le mod.

---

## Bon à savoir

- Le mod remplace l'emplacement anglais du jeu par le français ; les autres langues d'origine ne sont pas touchées.
- Les noms propres du jeu sont conservés (Puppergeist, Pup, Fido, Claire, Lunne, Cookie, Cerberus) et les termes récurrents sont traduits de façon cohérente (Monde Souterrain des Toutous, Chiens Vedettes, Louve Prière, Spectrats).
- Aucune dépendance, aucun logiciel tiers.
- Les fichiers du mod sont identiques sur Windows et Linux.
- Après une grosse mise à jour Steam, vérifiez l'état avec l'option 3.

---

## Signaler un problème

Indiquez : Windows ou Linux, votre version du jeu (après mise à jour ?), l'écran où la traduction manque, et le texte exact affiché en anglais. Avec ça, la correction est rapide.
