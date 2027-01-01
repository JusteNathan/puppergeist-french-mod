#!/usr/bin/env bash
# Installateur / desinstallateur de la traduction francaise de Puppergeist (Linux / Steam Deck).
# Usage : bash Traduction-Francaise.sh [install|uninstall|status] [--path DOSSIER_JEU]
# Sans argument : menu interactif.
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="$SCRIPT_DIR/mod"
BACKUP_DIR="$SCRIPT_DIR/backup"
MOD_FILES=(
  "Puppergeist_Data/Managed/Assembly-CSharp.dll"
  "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-string-tables-english(en)_assets_all.bundle"
  "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-assets-english(en)_assets_all.bundle"
  "Puppergeist_Data/StreamingAssets/aa/catalog.bin"
  "Puppergeist_Data/sharedassets2.assets"
)
GAME_REL="steamapps/common/Puppergeist"

say() { printf '%s\n' "$*"; }
err() { printf '%s\n' "$*" >&2; }
sha() { sha256sum -- "$1" | awk '{print $1}'; }

find_game() {
  local vdf lib vdfs=(
    "$HOME/.steam/steam/steamapps/libraryfolders.vdf"
    "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf"
  )
  for vdf in "${vdfs[@]}"; do
    [ -f "$vdf" ] || continue
    while IFS= read -r lib; do
      [ -n "$lib" ] && [ -d "$lib/$GAME_REL" ] && { printf '%s\n' "$lib/$GAME_REL"; return 0; }
    done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf")
  done
  local base dir
  for base in /run/media /media /mnt; do
    [ -d "$base" ] || continue
    while IFS= read -r dir; do
      [ -d "$dir/$GAME_REL" ] && { printf '%s\n' "$dir/$GAME_REL"; return 0; }
    done < <(find "$base" -maxdepth 3 -type d -name steamapps 2>/dev/null)
  done
  return 1
}

# Accepte la racine du jeu (contenant Puppergeist_Data), le dossier Puppergeist_Data,
# ou un dossier parent contenant Puppergeist/Puppergeist_Data.
resolve_game() {
  local p="${1:-}"
  if [ -n "$p" ]; then
    p="${p%/}"
    if [ -d "$p/Puppergeist_Data" ]; then printf '%s\n' "$p"; return 0; fi
    if [ "$(basename -- "$p")" = "Puppergeist_Data" ]; then printf '%s\n' "$(dirname -- "$p")"; return 0; fi
    if [ -d "$p/Puppergeist/Puppergeist_Data" ]; then printf '%s\n' "$p/Puppergeist"; return 0; fi
    printf '%s\n' "$p"
    return 0
  fi
  local found
  found="$(find_game)" || return 1
  printf '%s\n' "$found"
}

check_game() {
  local game="$1"
  if ! [ -d "$game/Puppergeist_Data" ]; then
    err "Dossier de jeu invalide : $game"
    err "Attendu : le dossier Puppergeist contenant Puppergeist_Data."
    return 1
  fi
  return 0
}

# Retourne 0 si le jeu tourne.
game_running() {
  pgrep -f 'Puppergeist(\.exe|\.x86_64)' >/dev/null 2>&1
}

check_payload() {
  local rel
  for rel in "${MOD_FILES[@]}"; do
    if [ ! -f "$MOD_DIR/$rel" ]; then
      err "Fichier du mod manquant : $MOD_DIR/$rel"
      return 1
    fi
  done
  return 0
}

original_hash() {
  case "$1" in
    "Puppergeist_Data/Managed/Assembly-CSharp.dll")
      printf '%s\n' "845bbc4008cf256c8e664f8431483449cb01184997c9adf0a6006dbca7cd3f41" ;;
    "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-string-tables-english(en)_assets_all.bundle")
      printf '%s\n' "7fdbed25ea1e0b3ca14a890f48aa67408bc96da71402c7330d52c0053997c78b" ;;
    "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-assets-english(en)_assets_all.bundle")
      printf '%s\n' "a3b6720e44dcf3cd76e36dfa27e98b415f8052a1f43080ee9df9a611307d4d8f" ;;
    "Puppergeist_Data/StreamingAssets/aa/catalog.bin")
      printf '%s\n' "1ed4dd36a4d5a127203be55b6c1bcc9b878c4616919c73aa27f52215dd20366d" ;;
    "Puppergeist_Data/sharedassets2.assets")
      printf '%s\n' "2c675698967edbd3d5917c3cbfdbf8b68b48b31cf979feee0bf54430a6605da0" ;;
  esac
}

# Empreintes des versions precedentes du mod, pour autoriser une mise a jour.
previous_mod_hash() {
  case "$1" in
    "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-string-tables-english(en)_assets_all.bundle")
      printf '%s\n' "47d93fae45986f9ce4324841d511ccd6ad9486a10e1a753251287e277ceb23c3" "91836dff1b1b64fe266cf85387febdd2ce93b8af16a1aaa36bce70eab039e2ae" "ddb95ef3124ce1d2d258c32b0dfead2dee92b59a33881cb7cad243c863b8a1a2" "37ba6a71d95b2056a11480840781008de531d764039c39d2d6ad2e7641c2c873" "8b87dca6fde16ac55a810684640c231c168ed5ee0612617bc2a042347ba04787" "9c43e8e4c2ce255673a7bac178843acb25f8833b669d437082995578c5298c4e" "3061abd4e90dcb90c5f8ed2f1e90e319315a2eceebb43b9b156e7b2ce37a2c20" "b4c4a15ba1b3e72d619a3cecd7c4a13d6fa217f830a43233772537af338fc9ef" ;;
    "Puppergeist_Data/StreamingAssets/aa/StandaloneWindows64/localization-assets-english(en)_assets_all.bundle")
      printf '%s\n' "1762e5400640c549e4afb72998175dd231a365c02e637a894a1317eebd5848c0" ;;
    "Puppergeist_Data/StreamingAssets/aa/catalog.bin")
      printf '%s\n' "d72c53407edfc321635161279db5e37dd79fba996a2b66b0419f8abb0ae1c460" "64484f556b779b78fe894d4454e9eb3194551323e8aa8cb3e6dc5fa20d15b83b" "1ba38dc80ce3eae95ea1aef4056f34afddca89d66c039f0fc5801acae71b10db" "9e041ca523af326e7343689bceefa371931833cd8a53df7220b77c135db566e4" "f97e9cf0d7ae6b55773391645fad9cac4b37b82271cfc0d56cf4b8bd8d793fb7" "8e00f4cb84dd0c2888c41d7d0dd65e2fafeb7c10afb9f38db8c3f6bff9cf7360" "a883650112292c9165ba391522159ddae59c2c31d3c2a00dfa4b34866aab030c" "5cdc1fc9cd215c6d9f47316c47b55a4d05c74994af6617d7f472e3fb3c8deb31" ;;
    "Puppergeist_Data/sharedassets2.assets")
      printf '%s\n' "c6e497a3f8be8c162954a81e7ccc1b646cc64680caea5ef117fc4d37349757e1" "64094c8f92257b3d0ac1a7e4e4842541e282bc69d609363b9a5013e43336b7e6" "654c2e2ea7d5e8720dae00f3aea0b2d5bc1f8e893655a4780cb1ecb6306cf008" "abd0a77611359113c5c7a4d1ff3b1a7040e84779666e7b751f2e38579555a456" "08a39cefaba1eb343df2667b51195a11f3bd5066ed405841d47dac0d58c58718" "fe62c26849f3fda54b9d97daece0944472fb6897fea6d95f8e315437f65a219c" ;;
  esac
}

is_previous_mod_hash() {
  local rel="$1" sum="$2" h
  while IFS= read -r h; do
    [ -n "$h" ] && [ "$sum" = "$h" ] && return 0
  done < <(previous_mod_hash "$rel")
  return 1
}

do_install() {
  local game="$1" rel target backup
  check_payload || return 1
  check_game "$game" || return 1
  if game_running; then
    err "Le jeu est lance. Ferme Puppergeist puis relance l'installation."
    return 1
  fi

  # Preflight : verifier les fichiers du jeu et la sauvegarde avant toute modification.
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    backup="$BACKUP_DIR/$rel"
    if ! [ -f "$target" ]; then
      err "Fichier du jeu introuvable : $target"
      err "Verifie l'integrite des fichiers du jeu dans Steam, puis relance l'installation."
      return 1
    fi
    if cmp -s "$MOD_DIR/$rel" "$target"; then
      if ! [ -f "$backup" ]; then
        err "Le mod semble deja copie a la main dans : $target"
        err "La sauvegarde d'origine est absente : $backup"
        err "Dans Steam : clic droit sur Puppergeist > Proprietes > Fichiers installes > Verifier l'integrite, puis relance l'installation."
        return 1
      fi
    elif [ -f "$backup" ]; then
      if ! cmp -s "$backup" "$target" && ! is_previous_mod_hash "$rel" "$(sha "$target")"; then
        err "Le fichier du jeu a change depuis la sauvegarde : $target"
        err "Le jeu a peut-etre ete mis a jour. Verifie l'integrite dans Steam, supprime le dossier backup, puis reinstalle."
        return 1
      fi
    fi
  done

  # Sauvegarde des originaux (une seule fois).
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    backup="$BACKUP_DIR/$rel"
    if ! [ -f "$backup" ]; then
      mkdir -p -- "$(dirname -- "$backup")" || { err "Dossier de sauvegarde impossible : $backup"; return 1; }
      cp -p -- "$target" "$backup" || { err "Sauvegarde impossible : $rel"; return 1; }
      if ! cmp -s "$target" "$backup"; then
        err "Verification de la sauvegarde echouee : $rel"
        return 1
      fi
    fi
  done

  # Copie du mod dans le jeu.
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    cp -f -- "$MOD_DIR/$rel" "$target" || { err "Copie impossible : $rel"; return 1; }
    if ! cmp -s "$MOD_DIR/$rel" "$target"; then
      err "Verification echouee apres copie : $rel"
      return 1
    fi
  done
  say "Traduction francaise installee dans : $game"
  say "Sauvegarde des originaux : $BACKUP_DIR"
  say "Lance le jeu : les textes doivent etre en francais."
  return 0
}

do_uninstall() {
  local game="$1" rel target backup any_backup=0 any_mod=0 missing=0
  check_game "$game" || return 1
  if game_running; then
    err "Le jeu est lance. Ferme Puppergeist puis relance la desinstallation."
    return 1
  fi
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    backup="$BACKUP_DIR/$rel"
    [ -f "$backup" ] && any_backup=1
    [ -f "$target" ] && cmp -s "$MOD_DIR/$rel" "$target" && any_mod=1
  done
  if [ "$any_backup" -eq 0 ]; then
    if [ "$any_mod" -eq 1 ]; then
      err "Sauvegarde d'origine introuvable : $BACKUP_DIR"
      err "Dans Steam : clic droit sur Puppergeist > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
      return 1
    fi
    say "Rien a desinstaller : la traduction n'est pas installee dans $game"
    return 0
  fi
  # Preflight : toutes les sauvegardes doivent exister avant de restaurer.
  for rel in "${MOD_FILES[@]}"; do
    if ! [ -f "$BACKUP_DIR/$rel" ]; then
      err "Sauvegarde manquante : $BACKUP_DIR/$rel"
      missing=1
    fi
  done
  if [ "$missing" -ne 0 ]; then
    err "Restauration annulee : sauvegarde incomplete. Verifie l'integrite dans Steam."
    return 1
  fi
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    backup="$BACKUP_DIR/$rel"
    mkdir -p -- "$(dirname -- "$target")" || { err "Dossier cible impossible : $target"; return 1; }
    cp -f -- "$backup" "$target" || { err "Restauration impossible : $rel"; return 1; }
    if ! cmp -s "$backup" "$target"; then
      err "Verification echouee apres restauration : $rel"
      return 1
    fi
  done
  say "Traduction francaise desinstallee (fichiers d'origine restaures)."
  say "Le jeu est revenu a l'anglais."
  return 0
}

do_status() {
  local game="$1" rel target backup state
  check_game "$game" || return 1
  say "Jeu : $game"
  for rel in "${MOD_FILES[@]}"; do
    target="$game/$rel"
    backup="$BACKUP_DIR/$rel"
    if [ ! -f "$target" ]; then
      state="absent"
    elif cmp -s "$MOD_DIR/$rel" "$target"; then
      if [ -f "$backup" ]; then
        state="installe (identique au mod)"
      else
        state="installe (identique au mod, sans sauvegarde d'origine !)"
      fi
    elif [ -f "$backup" ] && cmp -s "$backup" "$target"; then
      state="original (sauvegarde)"
    elif is_previous_mod_hash "$rel" "$(sha "$target")"; then
      state="installe (version precedente du mod)"
    elif [ "$(sha "$target")" = "$(original_hash "$rel")" ]; then
      state="original (jeu non modifie)"
    else
      state="present mais different du mod (jeu mis a jour ?)"
    fi
    printf '  %s\n    -> %s\n' "$rel" "$state"
  done
  return 0
}

usage() {
  say "Usage : $0 [install|uninstall|status] [--path DOSSIER_JEU]"
  say "Sans argument : menu interactif."
  say "DOSSIER_JEU = .../steamapps/common/Puppergeist (detecte automatiquement sinon)."
}

main() {
  local action="" custom_path=""
  while [ $# -gt 0 ]; do
    case "$1" in
      install|uninstall|status) action="$1" ;;
      --path)
        shift
        [ $# -gt 0 ] || { err "--path attend un dossier"; return 2; }
        custom_path="$1"
        ;;
      -h|--help) usage; return 0 ;;
      *) err "Option inconnue : $1"; usage; return 2 ;;
    esac
    shift
  done

  local game
  if ! game="$(resolve_game "$custom_path")"; then
    if [ -n "$action" ] || ! [ -t 0 ]; then
      err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_JEU."
      err "DOSSIER_JEU = .../steamapps/common/Puppergeist"
      return 1
    fi
    err "Jeu introuvable automatiquement."
    read -r -p "Chemin du dossier du jeu (contenant Puppergeist_Data) : " custom_path || return 1
    game="$(resolve_game "$custom_path")" || { err "Dossier invalide."; return 1; }
  fi

  if [ -z "$action" ]; then
    if ! [ -t 0 ]; then usage; return 2; fi
    say "=== Puppergeist - traduction francaise ==="
    say "Jeu : $game"
    say "  1) Installer"
    say "  2) Desinstaller"
    say "  3) Etat"
    local choice
    read -r -p "Choix [1-3] : " choice || return 0
    case "$choice" in
      1) action=install ;;
      2) action=uninstall ;;
      3) action=status ;;
      *) err "Choix invalide."; return 2 ;;
    esac
  fi

  case "$action" in
    install) do_install "$game" ;;
    uninstall) do_uninstall "$game" ;;
    status) do_status "$game" ;;
  esac
}

main "$@"
