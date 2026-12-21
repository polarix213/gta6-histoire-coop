# Installe un VODKA separe pour la co-op, a cote du VODKA normal.
# Le VODKA d'origine, ses mods et ses sauvegardes ne sont jamais modifies.
param([string]$Vodka, [string]$Bureau = [Environment]::GetFolderPath('Desktop'), [switch]$SansPause)
$ErrorActionPreference = 'Stop'
$ici = $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding $false

function Fin([string]$texte, [string]$couleur, [int]$code) {
    Write-Host ''; Write-Host $texte -ForegroundColor $couleur; Write-Host ''
    if (-not $SansPause) { Read-Host 'Appuie sur Entrée pour fermer' | Out-Null }
    exit $code
}

function Lire-Config([string]$chemin) {
    try { return ([IO.File]::ReadAllText($chemin).TrimStart([char]0xFEFF) | ConvertFrom-Json) } catch { return $null }
}

# Remplace un chemin dans le JSON sans toucher au reste du fichier.
function Changer-Chemin([string]$json, [string]$cle, [string]$valeur) {
    $texte = '"' + $cle + '": ' + (ConvertTo-Json $valeur -Compress)
    $motif = '"' + $cle + '"\s*:\s*"(?:[^"\\]|\\.)*"'
    $n = [regex]::Matches($json, $motif).Count
    if ($n -gt 1) { throw "Réglages de Vodka inattendus ($cle)." }
    if ($n -eq 1) { return [regex]::Replace($json, $motif, { param($m) $texte }) }
    $debut = [regex]'"paths"\s*:\s*\{'
    if (-not $debut.IsMatch($json)) { throw 'Réglages de Vodka inattendus (paths).' }
    return $debut.Replace($json, { param($m) $m.Value + $texte + ',' }, 1)
}

# Un dossier Vodka utilisable : les deux programmes, et des reglages avec le jeu choisi.
function Lire-Vodka([string]$dossier) {
    if (-not $dossier -or -not (Test-Path -LiteralPath "$dossier\vodka-launcher.exe") -or -not (Test-Path -LiteralPath "$dossier\vodka.exe")) { return }
    if (Test-Path -LiteralPath "$dossier\coop-gta6.txt") { return }
    $dossier = (Get-Item -LiteralPath $dossier).FullName.TrimEnd('\')
    $portable = (Test-Path -LiteralPath "$dossier\launcher-config.json") -or (Test-Path -LiteralPath "$dossier\vodka-portable.txt")
    $config = if ($portable) { "$dossier\launcher-config.json" } else { "$env:APPDATA\app.skuza.vodka\launcher-config.json" }
    if (-not (Test-Path -LiteralPath $config)) { return }
    $c = Lire-Config $config
    if (-not $c -or -not $c.paths.gameDir) { return }
    [pscustomobject]@{ Dossier = $dossier; Config = $config; Paths = $c.paths; Date = (Get-Item -LiteralPath $config).LastWriteTime }
}

function Trouver-Vodka {
    $pistes = @("$env:LOCALAPPDATA\VODKA")
    $c = if (Test-Path "$env:APPDATA\app.skuza.vodka\launcher-config.json") { Lire-Config "$env:APPDATA\app.skuza.vodka\launcher-config.json" }
    if ($c -and $c.paths.larpExe) { $pistes += Split-Path $c.paths.larpExe }
    $shell = New-Object -ComObject WScript.Shell
    foreach ($d in $Bureau, "$env:APPDATA\Microsoft\Windows\Start Menu\Programs") {
        Get-ChildItem -LiteralPath $d -Filter *.lnk -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            $cible = $shell.CreateShortcut($_.FullName).TargetPath
            if ($cible -like '*vodka-launcher.exe') { $pistes += Split-Path $cible }
        }
    }
    $racines = @("$env:USERPROFILE\Downloads", "$env:USERPROFILE\Documents", $Bureau, 'C:\Games', 'C:\Jeux')
    $racines += Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -ne 'C:\' -and $_.Free } | ForEach-Object { $_.Root }
    foreach ($d in $racines) {
        Get-ChildItem -LiteralPath $d -Filter vodka-launcher.exe -File -Recurse -Depth 3 -ErrorAction SilentlyContinue | ForEach-Object { $pistes += $_.DirectoryName }
    }
    $pistes | Select-Object -Unique | ForEach-Object { Lire-Vodka $_ } | Sort-Object Date -Descending | Select-Object -First 1
}

function Demander-Vodka {
    Write-Host 'Vodka introuvable tout seul. Choisis le fichier vodka-launcher.exe dans la fenêtre.' -ForegroundColor Yellow
    Add-Type -AssemblyName System.Windows.Forms
    $f = New-Object Windows.Forms.OpenFileDialog
    $f.Title = 'Choisis vodka-launcher.exe'; $f.Filter = 'Vodka|vodka-launcher.exe'
    if ($f.ShowDialog() -eq 'OK') { return Lire-Vodka (Split-Path $f.FileName) }
}

try {
    Write-Host ''; Write-Host '  GTA VI Coop : installation' -ForegroundColor Cyan; Write-Host ''

    if (Get-Process vodka, vodka-launcher -ErrorAction SilentlyContinue) { Fin 'Ferme GTA et Vodka, puis relance INSTALLER.' Red 1 }
    if (-not (Test-Path -LiteralPath "$ici\mods\MenyooDX12.asi")) {
        Fin "Il manque un fichier du mod. Soit le zip n'est pas extrait, soit ton antivirus l'a retiré.`nNe force pas l'antivirus : préviens celui qui t'a envoyé le lien." Red 1
    }

    Write-Host 'Recherche de Vodka (ça peut prendre une minute)...'
    $v = if ($Vodka) { Lire-Vodka $Vodka } else { Trouver-Vodka }
    if (-not $v -and -not $Vodka) { $v = Demander-Vodka }
    if (-not $v) { Fin "Je ne trouve pas un Vodka prêt à jouer.`nOuvre Vodka, choisis le dossier du jeu, lance le jeu une fois, ferme tout, puis relance INSTALLER." Red 1 }
    Write-Host "Vodka trouvé : $($v.Dossier)"

    $coop = Join-Path (Split-Path $v.Dossier) 'VODKA-Coop'
    $marque = "$coop\coop-gta6.txt"
    if ((Test-Path -LiteralPath $coop) -and -not (Test-Path -LiteralPath $marque) -and (Get-ChildItem -LiteralPath $coop -Force | Select-Object -First 1)) {
        Fin "Le dossier $coop existe déjà et ne vient pas de cet installateur. Je n'y touche pas." Red 1
    }

    if (Test-Path -LiteralPath "$coop\launcher-config.json") {
        Write-Host 'Déjà installé : je mets juste le mod à jour. Ta partie co-op est gardée.'
    } else {
        # Tout copier, sauf les sauvegardes, le cache, les mods et les reglages du Vodka normal.
        $sauf = @("$($v.Dossier)\data", "$($v.Dossier)\cache", "$($v.Dossier)\mods", "$($v.Dossier)\logs")
        foreach ($p in $v.Paths.dataDir, $v.Paths.cacheDir, $v.Paths.gameDir, $v.Paths.modsDir) { if ($p) { $sauf += ([string]$p).Replace('/', '\').TrimEnd('\') } }
        $sauf = @($sauf | Where-Object { $_ -ne $v.Dossier })
        $aCopier = Get-ChildItem -LiteralPath $v.Dossier -Force | Where-Object { $sauf -notcontains $_.FullName }
        $taille = 0
        foreach ($e in $aCopier) {
            if ($e.PSIsContainer) { $taille += (Get-ChildItem -LiteralPath $e.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $f = $_.FullName; -not ($sauf | Where-Object { $f.StartsWith("$_\", 'OrdinalIgnoreCase') }) } | Measure-Object Length -Sum).Sum }
            else { $taille += $e.Length }
        }
        $libre = (Get-Item -LiteralPath $v.Dossier).PSDrive.Free
        if ($libre -lt $taille + 1GB) { Fin ('Pas assez de place : il faut {0:N1} Go libres.' -f (($taille + 1GB) / 1GB)) Red 1 }

        Write-Host ('Création de VODKA-Coop ({0:N0} Mo)...' -f ($taille / 1MB))
        New-Item -ItemType Directory -Force $coop | Out-Null
        [IO.File]::WriteAllText($marque, "Dossier créé par l'installateur GTA VI Coop.`r`n", $utf8)
        & robocopy $v.Dossier $coop /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP /XD @sauf /XF launcher-config.json vodka-portable.txt Uninstall.exe | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "La copie de Vodka a échoué (code $LASTEXITCODE)." }
        # Les chargeurs d'autres mods, a la racine, ne suivent pas.
        foreach ($f in 'dxgi.dll', 'version.dll', 'xinput1_4.dll', 'dinput8.dll') { if (Test-Path -LiteralPath "$coop\$f") { Remove-Item -LiteralPath "$coop\$f" -Force } }

        # Partie neuve : un dossier de sauvegarde vide, seuls les reglages graphiques sont repris.
        New-Item -ItemType Directory -Force "$coop\data\7952987A" | Out-Null
        $vieux = [string]$v.Paths.dataDir
        if ($vieux) {
            if (Test-Path -LiteralPath "$vieux\7952987A\settings.ini") { Copy-Item -LiteralPath "$vieux\7952987A\settings.ini" "$coop\data\7952987A\settings.ini" }
            if (Test-Path -LiteralPath "$vieux\bindings.ini") { Copy-Item -LiteralPath "$vieux\bindings.ini" "$coop\data\bindings.ini" }
        }

        # Meme reglages de Vodka, mais avec ses propres dossiers. Ecrit en dernier : c'est la preuve d'une installation complete.
        $json = [IO.File]::ReadAllText($v.Config).TrimStart([char]0xFEFF)
        $json = Changer-Chemin $json 'larpExe' "$coop\vodka.exe"
        $json = Changer-Chemin $json 'dataDir' "$coop\data"
        $json = Changer-Chemin $json 'modsDir' ''
        $sr = [string]$v.Paths.shaderReplace
        if ($sr -and $sr.Replace('/', '\').StartsWith("$($v.Dossier)\", 'OrdinalIgnoreCase')) { $json = Changer-Chemin $json 'shaderReplace' ($coop + $sr.Substring($v.Dossier.Length)) }
        $json = $json -replace '("disableNativeMods"\s*:\s*)true', '${1}false'
        $essai = $json | ConvertFrom-Json
        if ($essai.paths.dataDir -ne "$coop\data" -or $essai.paths.larpExe -ne "$coop\vodka.exe") { throw 'Les réglages de Vodka Coop sont incorrects.' }
        [IO.File]::WriteAllText("$coop\launcher-config.json", $json, $utf8)
    }

    Write-Host 'Installation du mod...'
    New-Item -ItemType Directory -Force "$coop\mods\menyooStuff" | Out-Null
    Copy-Item -LiteralPath "$ici\mods\MenyooDX12.asi" "$coop\mods\MenyooDX12.asi" -Force
    foreach ($f in 'rvas.json', 'names.json') { Copy-Item -LiteralPath "$ici\mods\menyooStuff\$f" "$coop\mods\menyooStuff\$f" -Force }
    if (-not (Test-Path -LiteralPath "$coop\mods\menyooStuff\menyooConfig.ini")) { Copy-Item -LiteralPath "$ici\mods\menyooStuff\menyooConfig.ini" "$coop\mods\menyooStuff\menyooConfig.ini" }
    Start-Sleep -Seconds 3
    if (-not (Test-Path -LiteralPath "$coop\mods\MenyooDX12.asi") -or (Get-FileHash -LiteralPath "$coop\mods\MenyooDX12.asi").Hash -ne (Get-FileHash -LiteralPath "$ici\mods\MenyooDX12.asi").Hash) {
        Fin "Ton antivirus a retiré le mod. Ne le force pas : préviens celui qui t'a envoyé le lien." Red 1
    }

    $l = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $Bureau 'GTA VI Coop.lnk'))
    $l.TargetPath = "$coop\vodka-launcher.exe"; $l.Arguments = '--play'; $l.WorkingDirectory = $coop; $l.IconLocation = "$coop\vodka-launcher.exe,0"; $l.Save()

    Fin "C'EST BON !`n`n1. Double-clique sur « GTA VI Coop » sur ton bureau.`n2. Commence une nouvelle partie et finis l'intro TOUT SEUL.`n3. Quand tu peux te balader : F7 > Online > Join by Code.`n`nTon Vodka normal et ta partie normale n'ont pas bougé." Green 0
} catch {
    Fin "Ça n'a pas marché : $($_.Exception.Message)`nTon Vodka normal n'a pas été modifié. Envoie une photo de cette fenêtre." Red 1
}