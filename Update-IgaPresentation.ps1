[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter()]
    [string] $RepositoryRoot = (Get-Location).Path,

    [Parameter()]
    [switch] $Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path -LiteralPath $RepositoryRoot).ProviderPath
$slidesDirectory = Join-Path $root 'src/slides'
$indexPath = Join-Path $slidesDirectory 'index.ts'
$slideName = '03-fra-iam-til-iga.html'
$slidePath = Join-Path $slidesDirectory $slideName
$utf8 = [System.Text.UTF8Encoding]::new($false, $true)

foreach ($required in @('package.json', 'presentation.html', 'src/presentation/main.ts', 'src/slides/index.ts')) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $required) -PathType Leaf)) {
        throw "Mangler forventet prosjektfil: $required. Kjør fra Reveal6-prosjektets rot."
    }
}

$package = Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$revealDependency = $package.dependencies.PSObject.Properties['reveal.js']
if ($null -eq $revealDependency -or [string]$revealDependency.Value -notmatch '^[~^]?6(?:\.|$)') {
    throw 'Prosjektet bruker ikke den forventede Reveal.js 6-avhengigheten.'
}

$slide = @'
<section id="fra-iam-til-iga" class="iga-extension-stack">
  <section id="iga-oversikt" class="iga-extension-slide">
    <style>
      .reveal .iga-extension-slide { text-align: left; }
      .reveal .iga-extension-slide h3 { text-transform: none; margin: 0 0 12px; }
      .reveal .iga-extension-slide .iga-kicker {
        color: #70b6ff; font-size: .42em; font-weight: 700;
        letter-spacing: .12em; text-transform: uppercase; margin: 0 0 12px;
      }
      .reveal .iga-extension-slide .iga-subtitle {
        color: #c1c7d0; font-size: .57em; margin: 0 0 24px;
      }
      .reveal .iga-extension-slide .iga-columns {
        display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
        gap: 20px; margin: 0 0 22px;
      }
      .reveal .iga-extension-slide .iga-card {
        box-sizing: border-box; padding: 19px; border-radius: 8px;
        background: rgba(128,128,128,.12); border-top: 4px solid #2b7de9;
      }
      .reveal .iga-extension-slide .iga-card--added { border-top-color: #10b981; }
      .reveal .iga-extension-slide .iga-card h4 {
        text-transform: none; font-size: .72em; margin: 0 0 12px;
      }
      .reveal .iga-extension-slide .iga-card ul {
        font-size: .52em; line-height: 1.5; margin: 0 0 0 1.1em;
      }
      .reveal .iga-extension-slide .iga-card li { margin-bottom: .45em; }
      .reveal .iga-extension-slide .iga-callout {
        padding: 15px 19px; border-left: 4px solid #10b981;
        background: rgba(16,185,129,.10); border-radius: 5px;
        font-size: .57em; line-height: 1.4;
      }
      .reveal .iga-extension-slide .iga-hint {
        text-align: right; color: #c1c7d0; font-size: .39em; margin: 16px 0 0;
      }
      .reveal .iga-extension-slide .iga-detail-table {
        width: 100%; table-layout: fixed; border-collapse: collapse;
        font-size: .48em; line-height: 1.4; margin: 0 0 22px;
      }
      .reveal .iga-extension-slide .iga-detail-table th,
      .reveal .iga-extension-slide .iga-detail-table td {
        padding: 11px 9px; vertical-align: top;
        border-bottom: 1px solid rgba(180,190,200,.25);
      }
      .reveal .iga-extension-slide .iga-detail-table th { color: #70b6ff; }
      .reveal .iga-extension-slide .iga-detail-table th:first-child { width: 24%; }
      .reveal .iga-extension-slide .iga-detail-table td:first-child { font-weight: 600; }
    </style>

    <p class="iga-kicker">Identitets- og tilgangsstyring</p>
    <h3>Hva tilfører IGA?</h3>
    <p class="iga-subtitle">Fra administrasjon av tilganger til helhetlig identitetsforvaltning.</p>

    <div class="iga-columns">
      <div class="iga-card">
        <h4>Tradisjonell IAM</h4>
        <ul>
          <li>Opprette og administrere identiteter</li>
          <li>Tilordne og fjerne tilganger</li>
          <li>Autentisering og tilgangskontroll</li>
          <li>Administrere brukerkontoer</li>
        </ul>
      </div>
      <div class="iga-card iga-card--added">
        <h4>IGA – utvidet styringsperspektiv</h4>
        <ul>
          <li>Automatisert livssyklus fra HR-data</li>
          <li>Roller, tilgangsbehov og godkjenning</li>
          <li>Regelmessig kontroll av tilganger</li>
          <li>Sporbarhet, ansvar og etterlevelse</li>
        </ul>
      </div>
    </div>

    <div class="iga-callout">
      <strong>Fra «har personen tilgang?» til «bør personen ha tilgang – og hvorfor?»</strong>
    </div>
    <p class="iga-hint">↓ Fordypning: praktiske eksempler &nbsp; · &nbsp; → Neste tema</p>
    <aside class="notes">
      IAM er paraplybegrepet. Vi sammenligner her med en tradisjonell IAM-løsning
      med hovedvekt på teknisk administrasjon og tilgangskontroll, ikke med hele IAM-fagområdet.
      IGA tilfører et mer helhetlig styringsperspektiv. Enkelte IAM-løsninger har allerede
      deler av disse funksjonene. Bruk ned-pilen dersom publikum ønsker konkrete eksempler.
    </aside>
  </section>

  <section id="iga-fordypning" class="iga-extension-slide">
    <p class="iga-kicker">Valgfri fordypning</p>
    <h3>Hva betyr dette i praksis?</h3>
    <p class="iga-subtitle">En kommunalt ansatt gjennom arbeidsforholdet.</p>

    <table class="iga-detail-table" aria-label="Eksempler på tradisjonell IAM og IGA">
      <thead>
        <tr><th scope="col">Situasjon</th><th scope="col">Tradisjonell IAM</th><th scope="col">IGA-perspektiv</th></tr>
      </thead>
      <tbody>
        <tr><td>Ansettelse</td><td>Konto og tilganger opprettes.</td><td>HR-data og roller styrer hvilke tilganger som er nødvendige.</td></tr>
        <tr><td>Bytte av stilling</td><td>Rettigheter endres.</td><td>Nye behov vurderes, og tilganger som ikke lenger trengs, fjernes.</td></tr>
        <tr><td>Tilgangsbehov</td><td>Tilgang tildeles etter bestilling.</td><td>Selvbetjening, godkjenning og dokumentert begrunnelse.</td></tr>
        <tr><td>Tilgangskontroll</td><td>Eksisterende rettigheter kan listes.</td><td>Ansvarlig leder eller systemeier bekrefter fortsatt behov.</td></tr>
        <tr><td>Avslutning</td><td>Konto deaktiveres.</td><td>Livssyklusen styrer tilbakekalling og oppfølging av avvik.</td></tr>
      </tbody>
    </table>

    <div class="iga-callout">
      <strong>Gevinst:</strong> Mindre manuelt arbeid, bedre oversikt og mer kontroll over tilgangene.
    </div>
    <p class="iga-hint">↑ Tilbake til hovedslide &nbsp; · &nbsp; → Neste tema</p>
    <aside class="notes">
      Eksemplene beskriver et mulig målbilde, ikke en kartlegging av dagens kommunale løsning.
      Forklar at teknisk automatisering også kan finnes i tradisjonell IAM.
      IGA knytter automatiseringen til tilgangsbehov, regler, ansvar og dokumenterbare beslutninger.
      Eksempler på fagbegreper: Joiner–Mover–Leaver, RBAC, Access Request og Access Certification.
      Gevinstene avhenger av datakvalitet, integrasjoner og etablerte forvaltningsprosesser.
    </aside>
  </section>
</section>
'@

$originalIndex = [System.IO.File]::ReadAllText($indexPath, $utf8)
$newIndex = $originalIndex
$newline = if ($originalIndex.Contains("`r`n")) { "`r`n" } else { "`n" }

# Repair the two mismatched imports found in the supplied repository snapshot.
$knownImports = @(
    @{ Alias = 'begrepsavklaring'; Actual = '01-begrepsavklaring.html' },
    @{ Alias = 'hovedpilarer'; Actual = '02-Hovedpilarene i plattformen.html' }
)

foreach ($mapping in $knownImports) {
    $pattern = '(?m)^(?<prefix>[ \t]*import[ \t]+' + [regex]::Escape($mapping.Alias) + '[ \t]+from[ \t]+["''])\./(?<file>[^"''\r\n]+)\?raw(?<suffix>["''];?[ \t]*)(?=\r?$)'
    $matches = [regex]::Matches($newIndex, $pattern)
    if ($matches.Count -ne 1) {
        throw "Forventet én import for $($mapping.Alias) i index.ts. Ingen filer endret."
    }
    $match = $matches[0]
    $currentFile = $match.Groups['file'].Value
    if (-not (Test-Path -LiteralPath (Join-Path $slidesDirectory $currentFile) -PathType Leaf)) {
        if (-not (Test-Path -LiteralPath (Join-Path $slidesDirectory $mapping.Actual) -PathType Leaf)) {
            throw "Finner ikke lysbildet for $($mapping.Alias). Ingen filer endret."
        }
        $replacement = $match.Groups['prefix'].Value + './' + $mapping.Actual + '?raw' + $match.Groups['suffix'].Value
        $newIndex = $newIndex.Remove($match.Index, $match.Length).Insert($match.Index, $replacement)
    }
}

$importPattern = '(?m)^[ \t]*import[ \t]+igaComparison[ \t]+from[ \t]+["'']\./03-fra-iam-til-iga\.html\?raw["''];?[ \t]*(?=\r?$)'
$arrayPattern = '(?s)\bexport\s+const\s+slides\s*=\s*\[(?<body>.*?)\]\s*;'
$arrayMatches = [regex]::Matches($newIndex, $arrayPattern)
if ($arrayMatches.Count -ne 1) {
    throw 'Ukjent slide-register. Ingen filer endret.'
}
$arrayBody = $arrayMatches[0].Groups['body']
$entryPattern = '(?m)^[ \t]*igaComparison[ \t]*,?[ \t]*(?=\r?$)'
$importCount = [regex]::Matches($newIndex, $importPattern).Count
$entryCount = [regex]::Matches($arrayBody.Value, $entryPattern).Count

if ($importCount -eq 0 -and $entryCount -eq 0) {
    if ($newIndex -match '\bigaComparison\b' -or $newIndex.Contains($slideName)) {
        throw 'Navnekonflikt i slide-registeret. Ingen filer endret.'
    }
    $anchorPattern = '(?m)^(?<indent>[ \t]*)begrepsavklaring[ \t]*,[ \t]*(?=\r?$)'
    $anchors = [regex]::Matches($arrayBody.Value, $anchorPattern)
    if ($anchors.Count -ne 1) {
        throw 'Finner ikke entydig plassering etter begrepsavklaring. Ingen filer endret.'
    }
    $anchor = $anchors[0]
    $position = $arrayBody.Index + $anchor.Index + $anchor.Length
    $entry = $newline + $anchor.Groups['indent'].Value + 'igaComparison,'
    $newIndex = $newIndex.Insert($position, $entry)
    $newIndex = 'import igaComparison from "./03-fra-iam-til-iga.html?raw";' + $newline + $newIndex
} elseif ($importCount -ne 1 -or $entryCount -ne 1) {
    throw 'Ufullstendig eller duplisert IGA-registrering. Ingen filer endret.'
}

$slide = $slide.TrimEnd("`r", "`n") + $newline
$slideExists = Test-Path -LiteralPath $slidePath -PathType Leaf
$originalSlide = if ($slideExists) { [System.IO.File]::ReadAllText($slidePath, $utf8) } else { $null }
$slideChanged = -not $slideExists -or ($originalSlide -cne $slide)
$indexChanged = $originalIndex -cne $newIndex

if ($slideExists -and $slideChanged -and -not $Force) {
    throw "Lysbildet finnes allerede med annet innhold: $slidePath. Bruk -Force for å erstatte det."
}
if (-not ($slideChanged -or $indexChanged)) {
    Write-Host 'Presentasjonen er allerede oppdatert.'
    return
}

if (-not $PSCmdlet.ShouldProcess($root, 'Oppdatere IGA-lysbildet og slide-registeret')) { return }

$backupDirectory = Join-Path (Join-Path $root '.iga-update-backups') ([guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $backupDirectory | Out-Null
$indexBackup = Join-Path $backupDirectory 'index.ts'
Copy-Item -LiteralPath $indexPath -Destination $indexBackup
$slideBackup = Join-Path $backupDirectory $slideName
if ($slideExists) { Copy-Item -LiteralPath $slidePath -Destination $slideBackup }

try {
    if ($slideChanged) { [System.IO.File]::WriteAllText($slidePath, $slide, $utf8) }
    if ($indexChanged) { [System.IO.File]::WriteAllText($indexPath, $newIndex, $utf8) }
} catch {
    # Restore the previous state if either write fails.
    Copy-Item -LiteralPath $indexBackup -Destination $indexPath -Force
    if ($slideExists) {
        Copy-Item -LiteralPath $slideBackup -Destination $slidePath -Force
    } elseif (Test-Path -LiteralPath $slidePath -PathType Leaf) {
        Remove-Item -LiteralPath $slidePath -Force
    }
    throw
}

Write-Host 'IGA-lysbildet er oppdatert.'
Write-Host "Backup: $backupDirectory"
Write-Host 'Valider: pnpm build'
Write-Host 'Start:   pnpm dev (åpne /presentation.html)'
