# Installateur / desinstallateur de la traduction francaise de Puppergeist (Windows).
# Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_JEU]
# Sans argument : menu interactif.
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModDir    = Join-Path $ScriptDir 'mod'
$BackupDir = Join-Path $ScriptDir 'backup'
$ModFiles  = @(
    'Puppergeist_Data\Managed\Assembly-CSharp.dll',
    'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-string-tables-english(en)_assets_all.bundle',
    'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-assets-english(en)_assets_all.bundle',
    'Puppergeist_Data\StreamingAssets\aa\catalog.bin',
    'Puppergeist_Data\sharedassets2.assets'
)
$GameRel   = 'steamapps\common\Puppergeist'

function Say([string]$Text) { Write-Host $Text }
function Err([string]$Text) { [Console]::Error.WriteLine($Text) }

function Find-Game {
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        if (Test-Path $key) {
            $props = Get-ItemProperty $key
            if ($props.SteamPath)   { $roots.Add($props.SteamPath) }
            if ($props.InstallPath) { $roots.Add($props.InstallPath) }
        }
    }
    foreach ($var in @('ProgramFiles(x86)', 'ProgramFiles')) {
        $base = [Environment]::GetEnvironmentVariable($var)
        if ($base) { $roots.Add((Join-Path $base 'Steam')) }
    }

    $libraries = New-Object System.Collections.Generic.List[string]
    foreach ($root in $roots) {
        if ($libraries -notcontains $root) { $libraries.Add($root) }
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($line in Get-Content -LiteralPath $vdf) {
                if ($line -match '"path"\s+"([^"]+)"') {
                    $lib = $Matches[1].Replace('\\', '\')
                    if ($libraries -notcontains $lib) { $libraries.Add($lib) }
                }
            }
        }
    }

    foreach ($lib in $libraries) {
        $candidate = Join-Path $lib $GameRel
        if (Test-Path -LiteralPath $candidate -PathType Container) { return $candidate }
    }
    return $null
}

function Resolve-Game([string]$Custom) {
    if ($Custom) {
        $p = $Custom.TrimEnd('\', '/')
        if (Test-Path -LiteralPath (Join-Path $p 'Puppergeist_Data') -PathType Container) { return $p }
        if ((Split-Path -Leaf $p) -ieq 'Puppergeist_Data') { return (Split-Path -Parent $p) }
        $child = Join-Path $p 'Puppergeist'
        if (Test-Path -LiteralPath (Join-Path $child 'Puppergeist_Data') -PathType Container) { return $child }
        return $p
    }
    return (Find-Game)
}

function Test-Payload {
    foreach ($rel in $ModFiles) {
        $src = Join-Path $ModDir $rel
        if (-not (Test-Path -LiteralPath $src -PathType Leaf)) {
            Err "Fichier du mod manquant : $src"
            return $false
        }
    }
    return $true
}

function Test-GamePath([string]$Game) {
    if (-not (Test-Path -LiteralPath (Join-Path $Game 'Puppergeist_Data') -PathType Container)) {
        Err "Dossier de jeu invalide : $Game"
        Err "Attendu : le dossier Puppergeist contenant Puppergeist_Data."
        return $false
    }
    return $true
}

function Test-GameRunning {
    $proc = Get-Process -Name 'Puppergeist' -ErrorAction SilentlyContinue
    return ($null -ne $proc)
}

function Test-SameFile([string]$A, [string]$B) {
    $ha = (Get-FileHash -LiteralPath $A -Algorithm SHA256).Hash
    $hb = (Get-FileHash -LiteralPath $B -Algorithm SHA256).Hash
    return ($ha -eq $hb)
}

function Get-OriginalHash([string]$Rel) {
    switch ($Rel) {
        'Puppergeist_Data\Managed\Assembly-CSharp.dll' { return '845BBC4008CF256C8E664F8431483449CB01184997C9ADF0A6006DBCA7CD3F41' }
        'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-string-tables-english(en)_assets_all.bundle' { return '7FDBED25EA1E0B3CA14A890F48AA67408BC96DA71402C7330D52C0053997C78B' }
        'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-assets-english(en)_assets_all.bundle' { return 'A3B6720E44DCF3CD76E36DFA27E98B415F8052A1F43080EE9DF9A611307D4D8F' }
        'Puppergeist_Data\StreamingAssets\aa\catalog.bin' { return '1ED4DD36A4D5A127203BE55B6C1BCC9B878C4616919C73AA27F52215DD20366D' }
        'Puppergeist_Data\sharedassets2.assets' { return '2C675698967EDBD3D5917C3CBFDBF8B68B48B31CF979FEEE0BF54430A6605DA0' }
    }
    return ''
}

function Get-PreviousModHashes([string]$Rel) {
    switch ($Rel) {
        'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-string-tables-english(en)_assets_all.bundle' { return @('47D93FAE45986F9CE4324841D511CCD6AD9486A10E1A753251287E277CEB23C3', '91836DFF1B1B64FE266CF85387FEBDD2CE93B8AF16A1AAA36BCE70EAB039E2AE', 'DDB95EF3124CE1D2D258C32B0DFEAD2DEE92B59A33881CB7CAD243C863B8A1A2', '37BA6A71D95B2056A11480840781008DE531D764039C39D2D6AD2E7641C2C873', '8B87DCA6FDE16AC55A810684640C231C168ED5EE0612617BC2A042347BA04787', '9C43E8E4C2CE255673A7BAC178843ACB25F8833B669D437082995578C5298C4E', '3061ABD4E90DCB90C5F8ED2F1E90E319315A2ECEEBB43B9B156E7B2CE37A2C20', 'B4C4A15BA1B3E72D619A3CECCD7C4A13D6FA217F830A43233772537AF338FC9EF') }
        'Puppergeist_Data\StreamingAssets\aa\StandaloneWindows64\localization-assets-english(en)_assets_all.bundle' { return @('1762E5400640C549E4AFB72998175DD231A365C02E637A894A1317EEBD5848C0') }
        'Puppergeist_Data\StreamingAssets\aa\catalog.bin' { return @('D72C53407EDFC321635161279DB5E37DD79FBA996A2B66B0419F8ABB0AE1C460', '64484F556B779B78FE894D4454E9EB3194551323E8AA8CB3E6DC5FA20D15B83B', '1BA38DC80CE3EAE95EA1AEF4056F34AFDDCA89D66C039F0FC5801ACAE71B10DB', '9E041CA523AF326E7343689BCEEFA371931833CD8A53DF7220B77C135DB566E4', 'F97E9CF0D7AE6B55773391645FAD9CAC4B37B82271CFC0D56CF4B8BD8D793FB7', '8E00F4CB84DD0C2888C41D7D0DD65E2FAFEB7C10AFB9F38DB8C3F6BFF9CF7360', 'A883650112292C9165BA391522159DDAE59C2C31D3C2A00DFA4B34866AAB030C', '5CDC1FC9CD215C6D9F47316C47B55A4D05C74994AF6617D7F472E3FB3C8DEB31') }
        'Puppergeist_Data\sharedassets2.assets' { return @('C6E497A3F8BE8C162954A81E7CCC1B646CC64680CAEA5EF117FC4D37349757E1', '64094C8F92257B3D0AC1A7E4E4842541E282BC69D609363B9A5013E43336B7E6', '654C2E2EA7D5E8720DAE00F3AEA0B2D5BC1F8E893655A4780CB1ECB6306CF008', 'ABD0A77611359113C5C7A4D1FF3B1A7040E84779666E7B751F2E38579555A456', '08A39CEFABA1EB343DF2667B51195A11F3BD5066ED405841D47DAC0D58C58718', 'FE62C26849F3FDA54B9D97DAECE0944472FB6897FEA6D95F8E315437F65A219C') }
    }
    return @()
}

function Test-PreviousModHash([string]$Rel, [string]$Hash) {
    return (Get-PreviousModHashes $Rel) -contains $Hash
}

function Do-Install([string]$Game) {
    if (-not (Test-Payload)) { return $false }
    if (-not (Test-GamePath $Game)) { return $false }
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Puppergeist puis relance l'installation."
        return $false
    }

    # Preflight : verifier les fichiers du jeu et la sauvegarde avant toute modification.
    foreach ($rel in $ModFiles) {
        $target = Join-Path $Game $rel
        $backup = Join-Path $BackupDir $rel
        $src    = Join-Path $ModDir $rel
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            Err "Fichier du jeu introuvable : $target"
            Err "Verifie l'integrite des fichiers du jeu dans Steam, puis relance l'installation."
            return $false
        }
        if (Test-SameFile $src $target) {
            if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
                Err "Le mod semble deja copie a la main dans : $target"
                Err "La sauvegarde d'origine est absente : $backup"
                Err "Dans Steam : clic droit sur Puppergeist > Proprietes > Fichiers installes > Verifier l'integrite, puis relance l'installation."
                return $false
            }
        } elseif (Test-Path -LiteralPath $backup -PathType Leaf) {
            $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
            if (-not (Test-SameFile $backup $target) -and (-not (Test-PreviousModHash $rel $hash))) {
                Err "Le fichier du jeu a change depuis la sauvegarde : $target"
                Err "Le jeu a peut-etre ete mis a jour. Verifie l'integrite dans Steam, supprime le dossier backup, puis reinstalle."
                return $false
            }
        }
    }

    # Sauvegarde des originaux (une seule fois).
    foreach ($rel in $ModFiles) {
        $target = Join-Path $Game $rel
        $backup = Join-Path $BackupDir $rel
        if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
            try {
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $backup) | Out-Null
                Copy-Item -LiteralPath $target -Destination $backup -Force
            } catch {
                Err "Sauvegarde impossible : $rel ($($_.Exception.Message))"
                return $false
            }
            if (-not (Test-SameFile $target $backup)) {
                Err "Verification de la sauvegarde echouee : $rel"
                return $false
            }
        }
    }

    # Copie du mod dans le jeu.
    foreach ($rel in $ModFiles) {
        $src    = Join-Path $ModDir $rel
        $target = Join-Path $Game $rel
        try {
            Copy-Item -LiteralPath $src -Destination $target -Force
        } catch {
            Err "Copie impossible : $rel ($($_.Exception.Message))"
            return $false
        }
        if (-not (Test-SameFile $src $target)) {
            Err "Verification echouee apres copie : $rel"
            return $false
        }
    }
    Say "Traduction francaise installee dans : $Game"
    Say "Sauvegarde des originaux : $BackupDir"
    Say "Lance le jeu : les textes doivent etre en francais."
    return $true
}

function Do-Uninstall([string]$Game) {
    if (-not (Test-GamePath $Game)) { return $false }
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Puppergeist puis relance la desinstallation."
        return $false
    }

    $anyBackup = $false
    $anyMod = $false
    foreach ($rel in $ModFiles) {
        $target = Join-Path $Game $rel
        $backup = Join-Path $BackupDir $rel
        if (Test-Path -LiteralPath $backup -PathType Leaf) { $anyBackup = $true }
        if ((Test-Path -LiteralPath $target -PathType Leaf) -and (Test-SameFile (Join-Path $ModDir $rel) $target)) { $anyMod = $true }
    }
    if (-not $anyBackup) {
        if ($anyMod) {
            Err "Sauvegarde d'origine introuvable : $BackupDir"
            Err "Dans Steam : clic droit sur Puppergeist > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
            return $false
        }
        Say "Rien a desinstaller : la traduction n'est pas installee dans $Game"
        return $true
    }

    # Preflight : toutes les sauvegardes doivent exister avant de restaurer.
    foreach ($rel in $ModFiles) {
        $backup = Join-Path $BackupDir $rel
        if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
            Err "Sauvegarde manquante : $backup"
            Err "Restauration annulee : sauvegarde incomplete. Verifie l'integrite dans Steam."
            return $false
        }
    }

    foreach ($rel in $ModFiles) {
        $target = Join-Path $Game $rel
        $backup = Join-Path $BackupDir $rel
        try {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
            Copy-Item -LiteralPath $backup -Destination $target -Force
        } catch {
            Err "Restauration impossible : $rel ($($_.Exception.Message))"
            return $false
        }
        if (-not (Test-SameFile $backup $target)) {
            Err "Verification echouee apres restauration : $rel"
            return $false
        }
    }
    Say "Traduction francaise desinstallee (fichiers d'origine restaures)."
    Say "Le jeu est revenu a l'anglais."
    return $true
}

function Do-Status([string]$Game) {
    if (-not (Test-GamePath $Game)) { return $false }
    Say "Jeu : $Game"
    foreach ($rel in $ModFiles) {
        $target = Join-Path $Game $rel
        $backup = Join-Path $BackupDir $rel
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            $state = 'absent'
        } elseif (Test-SameFile (Join-Path $ModDir $rel) $target) {
            if (Test-Path -LiteralPath $backup -PathType Leaf) {
                $state = 'installe (identique au mod)'
            } else {
                $state = "installe (identique au mod, sans sauvegarde d'origine !)"
            }
        } elseif ((Test-Path -LiteralPath $backup -PathType Leaf) -and (Test-SameFile $backup $target)) {
            $state = 'original (sauvegarde)'
        } elseif (Test-PreviousModHash $rel ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash)) {
            $state = 'installe (version precedente du mod)'
        } elseif ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq (Get-OriginalHash $rel)) {
            $state = 'original (jeu non modifie)'
        } else {
            $state = 'present mais different du mod (jeu mis a jour ?)'
        }
        Say "  $rel"
        Say "    -> $state"
    }
    return $true
}

function Show-Usage {
    Say "Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_JEU]"
    Say "Sans argument : menu interactif."
    Say "DOSSIER_JEU = ...\steamapps\common\Puppergeist (detecte automatiquement sinon)."
}

$action = ''
$customPath = ''
$i = 0
while ($i -lt $args.Count) {
    $a = [string]$args[$i]
    switch ($a) {
        'install'   { $action = $a }
        'uninstall' { $action = $a }
        'status'    { $action = $a }
        '--path' {
            $i++
            if ($i -ge $args.Count) { Err "--path attend un dossier"; exit 2 }
            $customPath = [string]$args[$i]
        }
        default { Err "Option inconnue : $a"; Show-Usage; exit 2 }
    }
    $i++
}

$game = Resolve-Game $customPath
if (-not $game) {
    if ($action) {
        Err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_JEU."
        Err "DOSSIER_JEU = ...\steamapps\common\Puppergeist"
        exit 1
    }
    Err "Jeu introuvable automatiquement."
    $customPath = Read-Host "Chemin du dossier du jeu (contenant Puppergeist_Data)"
    $game = Resolve-Game $customPath
    if (-not $game) {
        Err "Dossier invalide."
        exit 1
    }
}

if (-not $action) {
    Say "=== Puppergeist - traduction francaise ==="
    Say "Jeu : $game"
    Say "  1) Installer"
    Say "  2) Desinstaller"
    Say "  3) Etat"
    $choice = Read-Host "Choix [1-3]"
    switch ($choice) {
        '1' { $action = 'install' }
        '2' { $action = 'uninstall' }
        '3' { $action = 'status' }
        default { Err "Choix invalide."; exit 2 }
    }
}

switch ($action) {
    'install'   { if (-not (Do-Install $game))   { exit 1 } }
    'uninstall' { if (-not (Do-Uninstall $game)) { exit 1 } }
    'status'    { if (-not (Do-Status $game))    { exit 1 } }
}
exit 0
