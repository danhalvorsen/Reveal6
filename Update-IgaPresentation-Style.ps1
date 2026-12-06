#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true)]
param([string] $RepositoryRoot = (Get-Location).Path)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $RepositoryRoot).ProviderPath
$slidesDirectory = Join-Path $root 'src/slides'
$encoding = [System.Text.UTF8Encoding]::new($false, $true)
foreach ($name in @('index.ts', 'iga-presentation.css', '05-hva-er-iga.html', '00-foredragsholder.html')) {
    if (-not (Test-Path -LiteralPath (Join-Path $slidesDirectory $name) -PathType Leaf)) {
        throw "Mangler $name. Skriptet forutsetter den eksisterende 12-temaversjonen. Ingen filer endret."
    }
}
$index = [System.IO.File]::ReadAllText((Join-Path $slidesDirectory 'index.ts'), $encoding)
$css = [System.IO.File]::ReadAllText((Join-Path $slidesDirectory 'iga-presentation.css'), $encoding)
if ($index -notmatch '(?m)^\s*import\s+hvaErIga\s+from\s+["'']\./05-hva-er-iga\.html\?raw["'']\s*;\s*$' -or
    $index -notmatch '(?m)^\s*import\s+["'']\./iga-presentation\.css["'']\s*;\s*$') {
    throw 'Uventet slide-register. Ingen filer endret.'
}
# Remove only the block previously managed by this script.
$index = [regex]::Replace($index, '(?ms)^// BEGIN IGA DOMAIN STACK\r?\n.*?^// END IGA DOMAIN STACK[^\r\n]*\r?\n?', '')
$entry = [regex]::new('(?m)^([ \t]*)hvaErIga(?:Stack)?,[ \t]*\r?$')
$export = [regex]::new('(?m)^export const slides\s*=\s*\[')
if ($entry.Matches($index).Count -ne 1 -or $export.Matches($index).Count -ne 1) {
    throw 'Fant ikke entydig IGA-oppføring i slide-registeret. Ingen filer endret.'
}
$index = $entry.Replace($index, '${1}hvaErIgaStack,', 1)
$domainBlock = @'
// BEGIN IGA DOMAIN STACK
import igaDomain1 from "./05-01-identitetslivssyklus.html?raw";
import igaDomain2 from "./05-02-provisjonering.html?raw";
import igaDomain3 from "./05-03-tilgangsforesporsler.html?raw";
import igaDomain4 from "./05-04-rolle-policy.html?raw";
import igaDomain5 from "./05-05-governance.html?raw";
import igaDomain6 from "./05-06-kjerneobjekter.html?raw";
import igaDomain7 from "./05-07-domenerelasjoner.html?raw";
import igaDomain8 from "./05-08-forvaltningsprinsipper.html?raw";
const hvaErIgaStack = [
  '<section id="hva-er-iga" class="iga-stack">',
  hvaErIga,
  igaDomain1,
  igaDomain2,
  igaDomain3,
  igaDomain4,
  igaDomain5,
  igaDomain6,
  igaDomain7,
  igaDomain8,
  "</section>",
].join("");
// END IGA DOMAIN STACK
'@
$index = $export.Replace($index, ($domainBlock + "`n" + 'export const slides = ['), 1)
$styleBlock = @'
/* BEGIN IGA SHARED STYLE */
.reveal {
  --iga-heading: #f4f7fb;
  --iga-text: #e0e6ed;
  --iga-muted: #b9c5d2;
  --iga-blue: #83baff;
  --iga-green: #5ee0b2;
  --iga-panel: rgba(150, 165, 185, .10);
  --iga-border: rgba(180, 190, 200, .22);
}
.reveal .slides section.iga-page { text-align: left; box-sizing: border-box; padding: 12px 24px; }
.reveal .iga-page h2 { color: var(--iga-heading); font-size: 1.12em; font-weight: 650; line-height: 1.14; text-transform: none; margin: 0 0 .55em; overflow-wrap: break-word; }
.reveal .iga-page .iga-kicker { color: var(--iga-blue); font-size: .40em; font-weight: 700; letter-spacing: .10em; text-transform: uppercase; margin: 0 0 .9em; }
.reveal .iga-page .iga-subtitle { color: var(--iga-muted); font-size: .60em; line-height: 1.4; margin: 0 0 1em; }
.reveal .iga-page .iga-grid { gap: 18px; margin: 0 0 20px; }
.reveal .iga-page .iga-card, .reveal .iga-page .iga-flow li { background: var(--iga-panel); border-radius: 10px; padding: 20px; }
.reveal .iga-page .iga-card h4, .reveal .iga-page .iga-flow h4 { color: var(--iga-heading); font-size: .67em; line-height: 1.25; text-transform: none; margin: 0 0 .55em; }
.reveal .iga-page .iga-card p, .reveal .iga-page .iga-flow p, .reveal .iga-page .iga-card ul { color: var(--iga-text); font-size: .56em; line-height: 1.45; }
.reveal .iga-page .iga-card li + li { margin-top: .35em; }
.reveal .iga-page .iga-card--accent { border-top-color: #10b981; }
.reveal .iga-page .iga-message { color: var(--iga-text); font-size: .56em; line-height: 1.4; }
.reveal .iga-page .iga-navigation { color: var(--iga-muted); font-size: .38em; margin-top: 18px; }
.reveal .iga-page .iga-table { color: var(--iga-text); font-size: .51em; }
.reveal .iga-page .iga-table thead th { color: var(--iga-blue); }
.reveal .iga-page .iga-table th, .reveal .iga-page .iga-table td { border-color: var(--iga-border); overflow-wrap: break-word; }
.reveal .iga-page .iga-domain-list { display: grid; gap: .42em; box-sizing: border-box; width: 100%; list-style: disc; list-style-position: outside; text-align: left; font-size: .70em; color: var(--iga-text); line-height: 1.35; margin: .2em 0 0; padding: .8em 1em .8em 2em; background: var(--iga-panel); border-left: 4px solid #2b7de9; border-radius: 10px; }
.reveal .iga-page .iga-domain-list li::marker { color: var(--iga-blue); }
/* Speaker slide: supports the original and the later initials-based layout. */
.reveal .slides #foredragsholder { text-align: left; box-sizing: border-box; padding: 12px 24px; }
.reveal .slides #foredragsholder h3 { color: var(--iga-heading); font-size: 1.12em; font-weight: 650; text-transform: none; margin: 0 0 .55em; }
.reveal .slides #foredragsholder .speaker-profile, .reveal .slides .mp-speaker-container { background: var(--iga-panel); border-left: 4px solid #2b7de9; border-radius: 10px; box-sizing: border-box; padding: 28px; gap: 32px; margin: 24px 0; max-width: none; }
.reveal .slides #foredragsholder .speaker-name, .reveal .slides .mp-speaker-info h3 { color: var(--iga-heading); font-size: .88em !important; text-transform: none; }
.reveal .slides #foredragsholder .speaker-role, .reveal .slides .mp-speaker-role { color: var(--iga-blue); font-size: .60em !important; }
.reveal .slides #foredragsholder .speaker-experience, .reveal .slides .mp-speaker-list { color: var(--iga-text); font-size: .58em !important; line-height: 1.55; }
/* END IGA SHARED STYLE */
'@
$css = [regex]::Replace($css, '(?ms)^/\* BEGIN IGA SHARED STYLE \*/\r?\n.*?^/\* END IGA SHARED STYLE \*/[^\r\n]*\r?\n?', '')
$css = $css.TrimEnd() + "`n`n" + $styleBlock + "`n"
$files = [ordered]@{
    '05-hva-er-iga.html' = @'
<section id="hva-er-iga-oversikt" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fra IAM til IGA</p>
  <h2>Hva er IGA?</h2>
  <p class="iga-subtitle">Identity Governance &amp; Administration</p>
  <div class="iga-grid iga-grid--2">
    <article class="iga-card">
      <h4>Funksjonelle domener</h4>
      <ul>
      <li>Identitetslivssyklus (ILM)</li>
      <li>Provisjonering og avstemming</li>
      <li>Tilgangsforespørsler og godkjenning</li>
      <li>Rolle- og policyforvaltning</li>
      <li>Governance og etterlevelse</li>
      </ul>
    </article>
    <article class="iga-card iga-card--accent">
      <h4>Domenemodell og prinsipper</h4>
      <ul>
      <li>Kjerneobjekter</li>
      <li>Domenerelasjoner</li>
      <li>Forvaltningsprinsipper</li>
      </ul>
    </article>
  </div>
  <p class="iga-navigation">↓ Domener og fordypning · → Neste tema</p>
  <aside class="notes">Fem funksjonelle domener og tre supplerende temaer om domenemodellen. Gå ned ved behov for detaljer.</aside>
</section>
'@
    '05-01-identitetslivssyklus.html' = @'
<section id="iga-domain-identitetslivssyklus" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 01 / 08</p>
  <h2>Identitetslivssyklus (ILM)</h2>
  <ul class="iga-domain-list">
      <li>Autoritative datakilder (HR)</li>
      <li>Menneskelige og ikke-menneskelige identiteter</li>
      <li>Joiner – Mover – Leaver</li>
      <li>Identitetskorrelasjon</li>
      <li>Livssyklusautomatisering</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Identiteter forvaltes fra registrering til avslutning. Korrelasjon kobler identiteten til eksisterende kontoer.</aside>
</section>
'@
    '05-02-provisjonering.html' = @'
<section id="iga-domain-provisjonering" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 02 / 08</p>
  <h2>Provisjonering og avstemming</h2>
  <ul class="iga-domain-list">
      <li>Opprettelse og deaktivering av kontoer</li>
      <li>Tildeling og tilbakekalling av rettigheter</li>
      <li>Systemintegrasjoner og konnektorer</li>
      <li>Ønsket versus faktisk tilstand</li>
      <li>Avviksdeteksjon</li>
      <li>Eierløse kontoer</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Provisjonering utfører tilgangsendringer. Avstemming sammenligner faktisk tilstand med forventet tilstand.</aside>
</section>
'@
    '05-03-tilgangsforesporsler.html' = @'
<section id="iga-domain-tilgangsforesporsler" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 03 / 08</p>
  <h2>Tilgangsforespørsler og godkjenning</h2>
  <ul class="iga-domain-list">
      <li>Selvbetjening</li>
      <li>Tilgangskatalog</li>
      <li>Godkjenningsprosesser</li>
      <li>Risikobasert godkjenning</li>
      <li>Tidsbegrensede tilganger</li>
      <li>Just-in-Time Access (JIT)</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Tilgang utover grunntilgang kan forespørres og godkjennes. Tidsbegrensning og JIT avhenger av integrasjoner og policy.</aside>
</section>
'@
    '05-04-rolle-policy.html' = @'
<section id="iga-domain-rolle-policy" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 04 / 08</p>
  <h2>Rolle- og policyforvaltning</h2>
  <ul class="iga-domain-list">
      <li>Forretningsroller</li>
      <li>Tekniske roller</li>
      <li>Rollebasert tilgang (RBAC)</li>
      <li>Attributtbasert tilgang (ABAC)</li>
      <li>Automatiske grunntilganger</li>
      <li>Rolleoptimalisering (Role Mining)</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Forretningsroller uttrykker behov; tekniske roller grupperer rettigheter. Attributter og policyer kan styre tildeling.</aside>
</section>
'@
    '05-05-governance.html' = @'
<section id="iga-domain-governance" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 05 / 08</p>
  <h2>Governance og etterlevelse</h2>
  <ul class="iga-domain-list">
      <li>Tilgangsgjennomgang (Access Review)</li>
      <li>Tilgangssertifisering</li>
      <li>Rollekonflikter (SoD)</li>
      <li>Minste privilegium (Least Privilege)</li>
      <li>Revisjonsspor (Audit Trail)</li>
      <li>Rapportering og etterlevelse</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Tilgangsgjennomgang dokumenterer vurderinger av eksisterende rettigheter. Governance omfatter også kontroll av rollekonflikter.</aside>
</section>
'@
    '05-06-kjerneobjekter.html' = @'
<section id="iga-domain-kjerneobjekter" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 06 / 08</p>
  <h2>Kjerneobjekter</h2>
  <ul class="iga-domain-list">
      <li>Identitet (Identity)</li>
      <li>Konto (Account)</li>
      <li>Organisasjon (Organization)</li>
      <li>Rolle (Role)</li>
      <li>Rettighet (Entitlement)</li>
      <li>Regelverk (Policy)</li>
      <li>Tilgangsforespørsel (Access Request)</li>
      <li>Sertifisering (Certification)</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Dette er en konseptuell modell. Identitet er ikke det samme som en teknisk konto.</aside>
</section>
'@
    '05-07-domenerelasjoner.html' = @'
<section id="iga-domain-domenerelasjoner" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 07 / 08</p>
  <h2>Domenerelasjoner</h2>
  <ul class="iga-domain-list">
      <li>Identitet → Kontoer (1:N)</li>
      <li>Identitet → Forretningsroller (M:N)</li>
      <li>Forretningsrolle → Tekniske roller (M:N)</li>
      <li>Teknisk rolle → Rettigheter (M:N)</li>
      <li>Konto → Faktiske rettigheter (M:N)</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · ↓ Neste underside · → Neste tema</p>
  <aside class="notes">Kardinalitetene beskriver en typisk modell. Ukorrelerte kontoer kan eksistere uten en tilknyttet identitet.</aside>
</section>
'@
    '05-08-forvaltningsprinsipper.html' = @'
<section id="iga-domain-forvaltningsprinsipper" class="iga-page">
  <p class="iga-kicker">04 / 12 · Fordypning 08 / 08</p>
  <h2>Forvaltningsprinsipper</h2>
  <ul class="iga-domain-list">
      <li>Autoritative datakilder</li>
      <li>Dataeierskap</li>
      <li>Ønsket og faktisk tilstand</li>
      <li>Tidsbegrensede tildelinger</li>
      <li>Sporbarhet</li>
      <li>Kontinuerlig avstemming</li>
  </ul>
  <p class="iga-navigation">↑ Forrige underside · → Neste tema</p>
  <aside class="notes">Skille kildedata, tilgangsbeslutninger og observert tilstand. Avstemming kan være hendelsesstyrt eller periodisk.</aside>
</section>
'@
    'index.ts' = $index
    'iga-presentation.css' = $css
}

# Calculate the complete change set before writing anything.
$changes = @(foreach ($entry in $files.GetEnumerator()) {
    $path = Join-Path $slidesDirectory $entry.Key
    $content = ($entry.Value -replace '\r?\n', "`r`n").TrimEnd("`r", "`n") + "`r`n"
    if (Test-Path -LiteralPath $path -PathType Container) {
        throw "Målfil er en mappe: $path"
    }
    $exists = Test-Path -LiteralPath $path -PathType Leaf
    $same = $exists -and ([System.IO.File]::ReadAllText($path, $encoding) -ceq $content)
    if (-not $same) {
        [pscustomobject]@{ Name = $entry.Key; Path = $path; Content = $content; Exists = $exists }
    }
})
if ($changes.Count -eq 0) {
    Write-Host 'Presentasjonen er allerede oppdatert.'
    return
}
foreach ($change in $changes) {
    $action = if ($change.Exists) { 'Oppdater' } else { 'Opprett' }
    Write-Host "$action : src/slides/$($change.Name)"
}
if (-not $PSCmdlet.ShouldProcess($root, 'Oppdatere felles stil og åtte IGA-undersider')) { return }

# Back up every existing target before writing the first file.
$backup = Join-Path (Join-Path $root '.iga-update-backups') ([guid]::NewGuid().ToString('N'))
[void][System.IO.Directory]::CreateDirectory($backup)
foreach ($change in $changes) {
    if ($change.Exists) {
        [System.IO.File]::Copy($change.Path, (Join-Path $backup $change.Name), $false)
    }
}
$manifest = @($changes | Select-Object Name, Exists)
[System.IO.File]::WriteAllText((Join-Path $backup 'manifest.json'), (ConvertTo-Json -InputObject $manifest -Depth 3), $encoding)

$attempted = [System.Collections.Generic.List[object]]::new()
try {
    foreach ($change in $changes) {
        $attempted.Add($change)
        [System.IO.File]::WriteAllText($change.Path, $change.Content, $encoding)
    }
} catch {
    $failure = $_
    $restoreErrors = [System.Collections.Generic.List[string]]::new()
    foreach ($change in $attempted) {
        try {
            if ($change.Exists) {
                [System.IO.File]::Copy((Join-Path $backup $change.Name), $change.Path, $true)
            } elseif ([System.IO.File]::Exists($change.Path)) {
                [System.IO.File]::Delete($change.Path)
            }
        } catch {
            $restoreErrors.Add("$($change.Name): $($_.Exception.Message)")
        }
    }
    if ($restoreErrors.Count -gt 0) {
        throw "Oppdatering feilet: $($failure.Exception.Message). Tilbakeføring ufullstendig: $($restoreErrors -join '; '). Backup: $backup"
    }
    throw "Oppdatering feilet; forsøkte endringer er tilbakeført. Backup: $backup. Feil: $($failure.Exception.Message)"
}
Write-Host 'Oppdatert felles stil og åtte separate IGA-undersider.'
Write-Host "Backup: $backup"
Write-Host 'Valider: pnpm build'
