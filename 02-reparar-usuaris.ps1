# 02-reparar-usuaris.ps1
# Sistema Marc - Fase 4 (Active Directory)
# Repara els empleats creats a mitges: posa la contrasenya inicial, activa el compte,
# assigna el carrec i afegeix cada usuari al seu grup de rol i a GG_Empleats.
#
# Nota: els noms d'usuari s'escriuen ja sense accents. Windows PowerShell 5.1 llegeix
# els fitxers UTF-8 sense BOM com a ANSI i els accents es corrompen; aixi evitem el problema.

$plantilla = @(
    "jordi.currellet|GG_Direccio|Director general"
    "cami.bellbona|GG_RRHH|Responsable de persones"
    "marti.querally|GG_Finances|Director financer"
    "pedrel.costira|GG_Logistica|Cap de logistica"
    "bernat.esquella|GG_IT|Tecnic de sistemes"
    "santos.riverela|GG_SanTruni_Encarregats|Encarregat de botiga"
    "tomas.fort|GG_SanTruni_Caixers|Caixer"
    "nuri.calpell|GG_SanTruni_Caixers|Caixera"
    "mandino.boulie|GG_SanTruni_Reposadors|Reposador"
    "quim.torreblanca|GG_SanTruni_Reposadors|Reposador"
    "clett.beayvon|GG_ZPJ_Editors|Editora en cap"
    "lluna.ferros|GG_ZPJ_Redactors|Redactora"
    "oskar.valdimer|GG_ZPJ_Redactors|Redactor"
)

$pw = Read-Host "Contrasenya inicial (min. 7 caracters, majuscules, minuscules, numeros i simbols)" -AsSecureString

foreach ($linia in $plantilla) {
    $sam, $grup, $carrec = $linia -split '\|'

    try {
        Set-ADAccountPassword $sam -Reset -NewPassword $pw -ErrorAction Stop
        Set-ADUser $sam -Title $carrec -ChangePasswordAtLogon $true -ErrorAction Stop
        Enable-ADAccount $sam -ErrorAction Stop
        Add-ADGroupMember $grup -Members $sam -ErrorAction Stop
        Add-ADGroupMember GG_Empleats -Members $sam -ErrorAction Stop
        Write-Host "OK    $sam" -ForegroundColor Green
    }
    catch {
        Write-Host "ERROR $sam : $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "Comprovacio:" -ForegroundColor Cyan
Get-ADUser -Filter * -SearchBase "OU=SistemaMarc,DC=sistemamarc,DC=internal" -Properties Title |
    Select-Object Name, SamAccountName, Title, Enabled | Format-Table -AutoSize
Write-Host "Membres de GG_Empleats: $((Get-ADGroupMember GG_Empleats | Measure-Object).Count)" -ForegroundColor Cyan
