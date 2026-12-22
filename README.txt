Puppergeist - traduction francaise
==================================

Contenu :
  mod/Puppergeist_Data/Managed/Assembly-CSharp.dll
  mod/Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-string-tables-english(en)_assets_all.bundle
  mod/Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-assets-english(en)_assets_all.bundle
  mod/Puppergeist_Data/StreamingAssets/aa/catalog.bin
  mod/Puppergeist_Data/sharedassets2.assets
                                        <- les 5 fichiers du mod (remplacent les fichiers d'origine)
  Traduction-Francaise.sh               <- lanceur Linux / Steam Deck (menu : installer, desinstaller, etat)
  Traduction-Francaise.bat              <- lanceur Windows (menu : installer, desinstaller, etat)
  Traduction-Francaise.ps1              <- script appele par le .bat
  GUIDE-STEAM.md                        <- guide complet a copier dans un guide Steam

Le lanceur trouve le dossier du jeu tout seul. A l'installation, il sauvegarde
les 5 fichiers d'origine dans le dossier "backup" cree a cote du script, puis
copie les fichiers francais dans le jeu. A la desinstallation, il restaure les
originaux depuis "backup". Le jeu revient a l'anglais.

Le jeu affiche "Francais" dans le menu Langue. Tous les textes (menus, dialogues,
options, demo, credits) et les images de score (Chien Vedette, Bon Garcon, Ouaf...)
sont traduits. Les noms de lieux et de personnages du jeu restent coherents
(Monde Souterrain des Toutous, Chiens Vedettes, Louve Priere, Puppergeist, Pup,
Fido, Claire, Lunne, Cookie, Cerberus...).

LINUX / STEAM DECK
  Dans un terminal, depuis ce dossier :
    bash Traduction-Francaise.sh
  Menu : 1 Installer, 2 Desinstaller, 3 Etat. Le script s'arrete apres l'action.

  Sans menu (ligne de commande) :
    bash Traduction-Francaise.sh install
    bash Traduction-Francaise.sh uninstall
    bash Traduction-Francaise.sh status
  Si le jeu n'est pas detecte, ajoute la racine du jeu (dossier Puppergeist) :
    bash Traduction-Francaise.sh install --path "/chemin/.../steamapps/common/Puppergeist"

  Steam Deck : mode Bureau, ouvrir un terminal dans le dossier decompresse.

WINDOWS
  Double-clic sur Traduction-Francaise.bat -> menu (1 Installer, 2 Desinstaller, 3 Etat).
  En ligne de commande :
    Traduction-Francaise.bat install
    Traduction-Francaise.bat uninstall
    Traduction-Francaise.bat status
    Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Puppergeist"

REGLES
  - Fermer le jeu avant d'installer ou de desinstaller.
  - Ne pas supprimer le dossier "backup" : il contient les fichiers d'origine du jeu
    necessaires a la desinstallation.
  - Installation manuelle possible : copie les 5 fichiers de mod/ vers le meme chemin
    dans le dossier du jeu. Sauvegarde d'abord les 5 fichiers d'origine toi-meme.
  - catalog.bin met a jour les CRC des deux bundles modifies : sans lui, le jeu
    refuse de charger les textes francais (erreur CRC Mismatch / No translation found).
  - sharedassets2.assets contient les dialogues (Yarn Spinner) : le jeu les lit
    dans cet objet "en" et non dans les bundles de localisation. Sans ce fichier,
    les menus sont en francais mais les dialogues restent en anglais.
  - Apres une mise a jour Steam du jeu, relancer "Etat" :
      "original (jeu non modifie)"      = jeu propre, mod non installe.
      "installe (identique au mod)"     = traduction active.
      "different du mod (jeu mis a jour ?)" = Steam a remplace un fichier ; verifier
        l'integrite dans Steam, supprimer backup, puis reinstalle le mod.
  - Le dossier "mod" peut etre copie tel quel sur Windows (meme fichiers).
