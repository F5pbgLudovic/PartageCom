# Essai du refus de com0com par Windows 11 (ADR-0019) : rien d'installe, pas de droits administrateur, aucun port
# touche. Les fonctions de src\gui.ps1 sont lues dans le fichier, et CHAQUE appel au systeme y est remplace par un
# appel simule avant execution (CiTool, redemarrage, messages, hub4com) ; s'il en reste un, l'essai s'arrete.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\essai-refus.ps1 [-Reference gui-1.06.ps1] [-Images dossier]
# -Reference : compare etape par etape avec une version precedente (git show v1.06:src/gui.ps1 > gui-1.06.ps1)
# -Images    : enregistre la fenetre d'explication dans chacun de ses cas (PNG)
# Ce fichier reste en ASCII (PowerShell 5.1 lit un .ps1 sans BOM en ANSI).
param([string]$Reference = "", [string]$Images = "")
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$script:nb = 0; $script:echecs = 0
function Verifie($quoi, $ok) { $script:nb++; if ($ok) { "OK     $quoi" } else { $script:echecs++; "ECHEC  $quoi" } }

$voulues = "Test-Com0comBloque", "Get-EtatWindows", "Etat-Retrait", "Demande-Redemarrage", "Autoriser-Com0com", "New-RefusForm", "Explique-Refus", "Start-Partage", "Get-VPort", "Hub-Name"
function Lire-Gui($fichier) {
    $err = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($fichier), [ref]$null, [ref]$err)
    if ($err.Count) { throw "$fichier : $($err[0].Message)" }
    $f = @{}
    foreach ($n in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
        if ($voulues -notcontains $n.Name) { continue }
        $t = $n.Extent.Text.Replace('[System.Windows.Forms.MessageBox]::Show(', 'Faux-Message(').Replace('& $citool ', 'Faux-CiTool ').Replace('Restart-Computer -Force', 'Faux-Redemarrage')
        if ($t -match 'Restart-Computer|&\s*\$citool|MessageBox|shutdown') { throw "$($n.Name) : un appel au systeme n'est pas simule" }
        $f[$n.Name] = $t
    }
    return $f
}
$gui = Lire-Gui (Join-Path $PSScriptRoot "..\src\gui.ps1")

# Un PC simule. bloque : Windows refuse com0com en ce moment ; regle : la regle est en place ; citool : code de
# sortie ($null = outil absent) ; tenace : la regle revient toute seule ; reponses : aux questions, dans l'ordre.
function Nouveau-PC($bloque, $citool, $reponses, $plus) {
    $pc = @{ bloque = $bloque; regle = $bloque; citool = $citool; tenace = $false; reponses = @($reponses); auto = $false; allume = (Get-Date).AddHours(-3)
             cfg = @{}; radio = "COM5"; baud = "38400"; ports = @("COM14", "COM15"); codes = $null; panne = $false; fenetre = $true }
    if ($plus) { foreach ($k in $plus.Keys) { $pc[$k] = $plus[$k] } }
    return $pc
}
function Redemarre($pc) { $pc.allume = (Get-Date).AddSeconds(2); if ($pc.tenace) { $pc.regle = $true }; $pc.bloque = $pc.regle }

# Un clic sur MARCHE (ou un demarrage automatique) : rend la liste de ce que PartageCOM a fait, dans l'ordre.
function Marche($f, $pc) {
    & {
        param($f, $pc)
        $fait = New-Object System.Collections.ArrayList
        foreach ($n in $f.Keys) { . ([scriptblock]::Create($f[$n])) }
        function Get-CimInstance { param($ClassName, $Filter, $ErrorAction)
            if ($pc.panne) { throw "WMI indisponible" }
            if ($ClassName -eq "Win32_OperatingSystem") { return [pscustomobject]@{ LastBootUpTime = $pc.allume } }
            $c = $pc.codes; if ($null -eq $c) { $c = if ($pc.bloque) { 52, 52 } else { 0, 0 } }
            $i = 0; foreach ($x in $c) { [pscustomobject]@{ DeviceID = ("ROOT\COM0COM\{0:0000}" -f $i++); ConfigManagerErrorCode = $x } }
        }
        function Get-WinEvent { throw "aucun evenement" }
        function Test-Path { return ($null -ne $pc.citool) }
        function Log($m) { [void]$fait.Add("journal : $m") }
        function LogFile($m) { [void]$fait.Add("fichier : $m") }
        function Set-Problem($m) { [void]$fait.Add("incident : $m") }
        function Clear-Problem { [void]$fait.Add("incident efface") }
        function Set-Etat($on) { [void]$fait.Add("partage actif : $on") }
        function Save-Config { [void]$fait.Add("reglages enregistres") }
        function Install-Components { [void]$fait.Add("composants verifies"); return "C:\nulle-part" }
        function Ensure-Pair($dir, $n) { [void]$fait.Add("paire COM$n") }
        function Start-Sleep { }
        function Start-Process { param($FilePath, $ArgumentList, $WindowStyle, [switch]$PassThru)
            [void]$fait.Add("lance : $FilePath $ArgumentList"); return [pscustomobject]@{ HasExited = $false } }
        function Faux-CiTool { [void]$fait.Add("CiTool $($args -join ' ')"); $global:LASTEXITCODE = $pc.citool; if ($pc.citool -eq 0) { $pc.regle = $false }; "reponse de CiTool" }
        function Faux-Redemarrage { [void]$fait.Add("redemarrage"); Redemarre $pc }
        function Faux-Message($a) {
            if ($a[2] -ne "YesNo") { [void]$fait.Add("message : $($a[0])"); return "OK" }
            if ($a[0] -match "Autoriser maintenant") { [void]$fait.Add("question : autoriser") } elseif ($a[0] -match "Red.marrer l'ordinateur maintenant") { [void]$fait.Add("question : redemarrer") } else { [void]$fait.Add("question INCONNUE : $($a[0])") }
            $r = $pc.reponses[0]; $pc.reponses = @($pc.reponses | Select-Object -Skip 1)
            if ($null -eq $r) { throw "question sans reponse prevue : $($a[0])" }
            return $r
        }
        if ($f.ContainsKey("New-RefusForm")) {
            function New-RefusForm($code, $suite) {
                if (-not $pc.fenetre) { throw "affichage impossible" }
                [void]$fait.Add("fenetre : code $code, $suite")
                $o = [pscustomobject]@{ TopMost = $false }
                $o | Add-Member ScriptMethod ShowDialog { return "Cancel" }
                $o | Add-Member ScriptMethod Dispose { }
                return $o
            }
        }
        $cfg = $pc.cfg
        $env:PARTAGECOM_AUTO = $(if ($pc.auto) { "/auto" } else { "" })
        $form = [pscustomobject]@{ TopMost = $true }
        $cbRadio = [pscustomobject]@{ Text = $pc.radio }; $cbBaud = [pscustomobject]@{ Text = $pc.baud }
        $cbV1, $cbV2, $cbV3, $cbV4, $cbV5 = (@($pc.ports) + @("Aucun") * (5 - @($pc.ports).Count)) | ForEach-Object { [pscustomobject]@{ Text = $_ } }
        $script:disState = @($false) * 5; $script:proc = $null; $script:codeRefus = 0; $script:suiteRetrait = ""
        Start-Partage
        , $fait.ToArray()
    } $f $pc
}
function A($t, $motif) { return @($t | Where-Object { $_ -match $motif }).Count }
$guid = "{8F9CB695-5D48-48D6-A329-7202B44607E3}"

"--- com0com marche"
$pc = Nouveau-PC $false 0 @()
$t = Marche $gui $pc
Verifie "le partage demarre, sans question ni fenetre" ((A $t "^lance : .*hub4com.exe ") -eq 1 -and (A $t "^question|^fenetre|^message|^CiTool|^redem") -eq 0 -and $t[-1] -eq "partage actif : True")
Verifie "rien d'ajoute aux reglages" ($pc.cfg.Count -eq 0)
$t = Marche $gui (Nouveau-PC $false 0 @() @{ codes = @(10, 22) })
Verifie "autres codes d'erreur : pas un refus" ((A $t "^lance") -eq 1)
$t = Marche $gui (Nouveau-PC $false 0 @() @{ panne = $true })
Verifie "Windows ne repond pas : pas un refus" ((A $t "^lance") -eq 1)

"--- com0com refuse, la suppression marche"
$pc = Nouveau-PC $true 0 @("Yes", "Yes")
$t = Marche $gui $pc
Verifie "question, retrait de cette seule regle, question, redemarrage" ((($t | Where-Object { $_ -match "^question|^CiTool|^redem" }) -join " / ") -eq "question : autoriser / CiTool --remove-policy $guid / question : redemarrer / redemarrage")
Verifie "aucune fenetre d'explication, partage pas lance avant le redemarrage" ((A $t "^fenetre|^message|^lance") -eq 0)
$t = Marche $gui $pc
Verifie "apres le redemarrage, MARCHE lance le partage" ((A $t "^lance") -eq 1 -and (A $t "^question|^fenetre") -eq 0 -and (A $t "a reussi") -eq 1)
Verifie "la date du retrait est oubliee" ($pc.cfg.Count -eq 0)
$pc = Nouveau-PC $true 0 @("Yes", "No", "No")
$null = Marche $gui $pc
$t = Marche $gui $pc
Verifie "pas encore redemarre : MARCHE redemande seulement de redemarrer" ((($t | Where-Object { $_ -match "^question|^CiTool|^redem|^fenetre" }) -join " / ") -eq "question : redemarrer")

"--- com0com refuse, la suppression ne marche pas : l'explication s'affiche"
foreach ($cas in @(
    @{ nom = "CiTool rend le code 1"; pc = (Nouveau-PC $true 1 @("Yes")); fenetre = "fenetre : code 52, CiTool, code 1"; citool = 1; questions = 1 },
    @{ nom = "CiTool absent"; pc = (Nouveau-PC $true $null @()); fenetre = "fenetre : code 52, absent"; citool = 0; questions = 0 },
    @{ nom = "l'utilisateur repond Non"; pc = (Nouveau-PC $true 0 @("No")); fenetre = "fenetre : code 52, non"; citool = 0; questions = 1 },
    @{ nom = "demarrage automatique"; pc = (Nouveau-PC $true 0 @() @{ auto = $true }); fenetre = "fenetre : code 52, auto"; citool = 0; questions = 0 })) {
    $t = Marche $gui $cas.pc
    Verifie $cas.nom ((A $t "^fenetre") -eq 1 -and $t -contains $cas.fenetre -and (A $t "^CiTool") -eq $cas.citool -and (A $t "^question") -eq $cas.questions -and (A $t "^lance|^redem|^message") -eq 0 -and (A $t "^incident : Windows refuse") -eq 1 -and $t[-1] -eq "partage actif : False" -and $cas.pc.cfg.Count -eq 0)
}
$pc = Nouveau-PC $true 0 @("Yes", "Yes", "Yes", "No") @{ tenace = $true }
$null = Marche $gui $pc
$t = Marche $gui $pc
Verifie "regle revenue apres le redemarrage : explication, sans redemander" ($t -contains "fenetre : code 52, sans effet" -and (A $t "^question|^CiTool|^lance") -eq 0)
$t = Marche $gui $pc
Verifie "le clic suivant sur MARCHE propose un nouvel essai" ((A $t "^question : autoriser") -eq 1 -and (A $t "^CiTool") -eq 1)
$t = Marche $gui (Nouveau-PC $true 1 @("Yes") @{ cfg = @{ RegleRetiree = "illisible" } })
Verifie "date illisible : la question est posee" ((A $t "^question : autoriser") -eq 1)
$t = Marche $gui (Nouveau-PC $true 1 @("Yes") @{ fenetre = $false })
Verifie "fenetre impossible : le message complet s'affiche quand meme" ((A $t "^message : Windows refuse de charger le pilote com0com") -eq 1 -and $t[-1] -eq "partage actif : False")
Verifie "la version de Windows est notee dans le fichier journal" ((A $t "^fichier : Etat de Windows : Windows .*\(\d+\.\d+\)") -eq 1)

"--- la vraie fenetre d'explication, hors de l'ecran"
. ([scriptblock]::Create($gui["New-RefusForm"]))
foreach ($suite in "CiTool, code 1", "absent", "non", "auto", "sans effet") {
    $w = New-RefusForm 52 $suite
    $w.StartPosition = "Manual"; $w.Location = New-Object System.Drawing.Point(-6000, -6000)
    $w.Show(); [System.Windows.Forms.Application]::DoEvents()
    $l = @($w.Controls); $faute = ""
    for ($i = 0; $i -lt $l.Count; $i++) {
        if (-not $w.ClientRectangle.Contains($l[$i].Bounds)) { $faute += " depasse : $($l[$i].Text)" }
        for ($j = $i + 1; $j -lt $l.Count; $j++) { if ($l[$i].Bounds.IntersectsWith($l[$j].Bounds)) { $faute += " se touchent : $($l[$i].Text) / $($l[$j].Text)" } }
    }
    Verifie "cas '$suite' : rien ne deborde ni ne se chevauche ($($w.Width) x $($w.Height))$faute" ($faute -eq "" -and $w.Height -lt 700)
    if ($Images) {
        $bmp = New-Object System.Drawing.Bitmap($w.Width, $w.Height)
        $w.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle(0, 0, $w.Width, $w.Height)))
        $bmp.Save((Join-Path $Images ("refus-" + ($suite -replace '\W+', '-') + ".png")), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    }
    $w.Close(); $w.Dispose()
}

if ($Reference) {
    "--- comparaison avec $(Split-Path -Leaf $Reference), etape par etape"
    $avant = Lire-Gui $Reference
    # L'explication remplace le message d'erreur : c'est la seule difference admise (et une ligne du fichier journal).
    function Etapes($t) { return (@($t | Where-Object { $_ -notmatch "^fichier : " } | ForEach-Object { $_ -replace "^fenetre : .*$|(?s)^message : Windows refuse de charger.*$", "EXPLICATION" }) -join "`n") }
    $cas = @()
    foreach ($radio in "COM3", "COM5") { foreach ($baud in "4800", "38400", "115200") { foreach ($n in 2, 3, 5) {
        $p = @{ radio = $radio; baud = $baud; ports = @("COM14", "COM15", "COM16", "COM17", "COM18")[0..($n - 1)] }
        $cas += , @("marche", $false, 0, @(), $p)
        $cas += , @("supprime et redemarre", $true, 0, @("Yes", "Yes"), $p)
        $cas += , @("supprime, redemarre plus tard", $true, 0, @("Yes", "No"), $p)
        $cas += , @("CiTool code 1", $true, 1, @("Yes"), $p)
        $cas += , @("CiTool absent", $true, $null, @(), $p)
        $cas += , @("repond Non", $true, 0, @("No"), $p)
        $cas += , @("automatique, marche", $false, 0, @(), ($p + @{ auto = $true }))
        $cas += , @("automatique, refuse", $true, 0, @(), ($p + @{ auto = $true }))
        $cas += , @("un seul port en erreur", $false, 1, @("Yes"), ($p + @{ codes = @(0, 39) }))
        $cas += , @("autre code", $false, 0, @(), ($p + @{ codes = @(10) }))
    } } }
    $ecarts = 0
    foreach ($c in $cas) {
        $x = Etapes (Marche $avant (Nouveau-PC $c[1] $c[2] $c[3] $c[4]))
        # la date du retrait est notee dans les reglages : un enregistrement de plus, juste avant la question du redemarrage
        $y = (Etapes (Marche $gui (Nouveau-PC $c[1] $c[2] $c[3] $c[4]))) -replace "reglages enregistres\n(incident : Redemarrage necessaire)", '$1'
        if ($x -cne $y) { $ecarts++; if ($ecarts -le 2) { "ECART ($($c[0]))`n--- avant`n$x`n--- maintenant`n$y" } }
    }
    Verifie "$($cas.Count) clics sur MARCHE : memes etapes, dans le meme ordre, au mot pres dans le journal" ($ecarts -eq 0)
}
"{0} verifications, {1} echec(s)" -f $script:nb, $script:echecs
exit $script:echecs
