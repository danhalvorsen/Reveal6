#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter()]
    [string] $RepositoryRoot = (Get-Location).Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $RepositoryRoot).ProviderPath
$slidesDirectory = Join-Path $root 'src/slides'
$encoding = [System.Text.UTF8Encoding]::new($false, $true)

# Validate the expected project before modifying any files.
$required = @(
    'package.json', 'presentation.html', 'src/presentation/main.ts',
    'src/slides/index.ts', 'src/slides/00-foredragsholder.html',
    'src/slides/01-begrepsavklaring.html',
    'src/slides/02-Hovedpilarene i plattformen.html'
)
foreach ($relativePath in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $relativePath) -PathType Leaf)) {
        throw "Mangler forventet prosjektfil: $relativePath. Ingen filer er endret."
    }
}
$package = [System.IO.File]::ReadAllText((Join-Path $root 'package.json'), $encoding) | ConvertFrom-Json
if (-not $package.PSObject.Properties['dependencies']) { throw 'package.json mangler dependencies.' }
$reveal = $package.dependencies.PSObject.Properties['reveal.js']
if ($null -eq $reveal -or [string]$reveal.Value -notmatch '^[~^]?6(?:\.|$)') {
    throw 'Forventet Reveal.js 6. Ingen filer er endret.'
}

# One HTML file per topic. Existing overlapping slides are deliberately updated.
$files = [ordered]@{
    '03-fra-iam-til-iga.html' = @'
<section id="fra-iam-til-iga" class="iga-stack">
  <section id="fra-iam-til-iga-oversikt" class="iga-page">
    <p class="iga-kicker">01 / 12 · Fra IAM til IGA</p>
    <h2>Forenkle og effektivisere IAM-løsningen</h2>
    <p class="iga-subtitle">Fra IAM til Identity Governance &amp; Administration (IGA)</p>
    <div class="iga-grid iga-grid--2 iga-compare">
<article class="iga-card "><h4>Tradisjonell IAM</h4><ul><li>Identiteter og brukerkontoer</li><li>Autentisering og tilgangskontroll</li><li>Tilordne og fjerne rettigheter</li></ul></article>
<article class="iga-card iga-card--accent"><h4>IGA-perspektivet</h4><ul><li>Automatisert livssyklus</li><li>Roller, godkjenning og ansvar</li><li>Tilgangsgjennomgang og sporbarhet</li></ul></article>
</div>
    <p class="iga-message">Hvem har tilgang, hvem bør ha den, og hvordan vet vi at tilgangen fortsatt er riktig?</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Introduser målet som en utvidelse av dagens IAM, ikke som en erstatning for innlogging eller sikkerhetsmekanismer. Begrepene overlapper: IGA er en del av IAM-fagområdet. Bruk eksempler fra kommunal arbeidshverdag, ikke tekniske produktdetaljer.</aside>
  </section>
  <section id="fra-iam-til-iga-fordypning" class="iga-page">
    <p class="iga-kicker">01 / 12 · Fordypning</p>
    <h2>Hva tilfører IGA?</h2>
    <table class="iga-table"><thead><tr><th scope="col">Spørsmål</th><th scope="col">Administrasjon</th><th scope="col">Styringsperspektiv</th></tr></thead><tbody>
<tr><th scope="row">Hvem?</th><td>Konto og identitet</td><td>Tilknytning og ansvar</td></tr>
<tr><th scope="row">Hva?</th><td>Tildelte rettigheter</td><td>Behov og rolle</td></tr>
<tr><th scope="row">Hvorfor?</th><td>Bestilling eller regel</td><td>Begrunnelse og godkjenning</td></tr>
<tr><th scope="row">Fortsatt riktig?</th><td>Status i systemet</td><td>Gjennomgang og avvik</td></tr>
</tbody></table>
    <p class="iga-message">IGA gjør tilgangsbeslutninger mer systematiske og etterprøvbare.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Presiser at en eksisterende IAM-løsning allerede kan ha IGA-funksjoner. Tabellen illustrerer forskjellig vektlegging, ikke en absolutt produktgrense.</aside>
  </section>
</section>
'@
    '04-dagens-utfordringer.html' = @'
<section id="dagens-utfordringer" class="iga-stack">
  <section id="dagens-utfordringer-oversikt" class="iga-page">
    <p class="iga-kicker">02 / 12 · Fra IAM til IGA</p>
    <h2>Hvorfor trenger vi en endring?</h2>
    <p class="iga-subtitle">Typiske utfordringer ved fragmentert tilgangsforvaltning.</p>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Manuelle bestillinger</h4><p>Tid går til registrering, avklaringer og oppfølging.</p></article>
  <article class="iga-card"><h4>Ulik praksis</h4><p>Tilgangsbeslutninger kan variere mellom enheter.</p></article>
  <article class="iga-card"><h4>Gamle tilganger</h4><p>Rettigheter kan bli værende etter endrede oppgaver.</p></article>
  <article class="iga-card"><h4>Manglende oversikt</h4><p>Det kan være vanskelig å forklare hvorfor en tilgang finnes.</p></article>
</div>
    <p class="iga-message">Målet er mindre friksjon og bedre kontroll.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Presenter dette som typiske problemstillinger, ikke kartlagte avvik i Stavanger kommune. Spør publikum hvilke de kjenner igjen.</aside>
  </section>
  <section id="dagens-utfordringer-fordypning" class="iga-page">
    <p class="iga-kicker">02 / 12 · Fordypning</p>
    <h2>Eksempel: En ansatt bytter avdeling</h2>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Ny stilling</h4><p>HR registrerer endringen.</p></li>
  <li><span class="iga-step">02</span><h4>Manuell oppfølging</h4><p>Nye rettigheter bestilles; gamle må vurderes.</p></li>
  <li><span class="iga-step">03</span><h4>Risiko</h4><p>En tidligere tilgang kan bli stående.</p></li>
</ol>
    <p class="iga-message">Både nye og eksisterende tilganger må vurderes når behovet endres.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Et illustrativt scenario. Det er ikke dokumentasjon på en konkret hendelse.</aside>
  </section>
</section>
'@
    '01-begrepsavklaring.html' = @'
<section id="hva-er-iam" class="iga-stack">
  <section id="hva-er-iam-oversikt" class="iga-page">
    <p class="iga-kicker">03 / 12 · Fra IAM til IGA</p>
    <h2>Hva er IAM?</h2>
    <p class="iga-subtitle">Identity and Access Management – identitets- og tilgangsstyring.</p>
    <div class="iga-grid iga-grid--3">
  <article class="iga-card"><h4>Identitet</h4><p>Hvem er personen eller tjenesten?</p></article>
  <article class="iga-card"><h4>Autentisering</h4><p>Hvordan bekrefter vi identiteten?</p></article>
  <article class="iga-card"><h4>Autorisasjon</h4><p>Hva har identiteten lov til å gjøre?</p></article>
</div>
    <p class="iga-message">IAM er paraplybegrepet. IDM og IGA er deler av dette fagområdet.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Forklar IAM med tre spørsmål. IDM omfatter identitetsadministrasjon, blant annet opprettelse og endring av kontoer. IGA tilfører forvaltning og kontroll. Innlogging og MFA har fortsatt en viktig rolle.</aside>
  </section>
  <section id="hva-er-iam-fordypning" class="iga-page">
    <p class="iga-kicker">03 / 12 · Fordypning</p>
    <h2>IDM, IAM og IGA</h2>
    <table class="iga-table"><thead><tr><th scope="col">Begrep</th><th scope="col">Hovedfokus</th><th scope="col">Eksempel</th></tr></thead><tbody>
<tr><th scope="row">IDM</th><td>Identitetsadministrasjon</td><td>Opprette og synkronisere konto</td></tr>
<tr><th scope="row">IAM</th><td>Identitet og tilgang</td><td>Innlogging, tilgang og livssyklus</td></tr>
<tr><th scope="row">IGA</th><td>Forvaltning og kontroll</td><td>Godkjenning, roller og tilgangsgjennomgang</td></tr>
</tbody></table>
    <p class="iga-message">Begrepene overlapper. IAM er ikke begrenset til autentisering.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Denne begrepsavklaringen erstatter den tidligere motor/kontroll-metaforen med en mer presis modell.</aside>
  </section>
</section>
'@
    '05-hva-er-iga.html' = @'
<section id="hva-er-iga" class="iga-stack">
  <section id="hva-er-iga-oversikt" class="iga-page">
    <p class="iga-kicker">04 / 12 · Fra IAM til IGA</p>
    <h2>Hva er IGA?</h2>
    <p class="iga-subtitle">Identity Governance &amp; Administration – styring og administrasjon av identiteter og tilganger.</p>
    <div class="iga-grid iga-grid--2">
  <article class="iga-card"><h4>Administration</h4><p>Forvalte identiteter, roller og tilgang gjennom livssyklusen.</p></article>
  <article class="iga-card"><h4>Governance</h4><p>Fastsette regler, plassere ansvar og kontrollere tilgangsbeslutninger.</p></article>
</div>
    <p class="iga-message">Riktig tilgang til riktig person, på riktig tidspunkt og med dokumentert grunnlag.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Forklar at administrasjon gjennomfører endringer, mens governance gjør beslutninger og ansvar etterprøvbare. IGA kan automatisere begge deler innenfor definerte regler.</aside>
  </section>
  <section id="hva-er-iga-fordypning" class="iga-page">
    <p class="iga-kicker">04 / 12 · Fordypning</p>
    <h2>Fra regel til kontroll</h2>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Beslutte</h4><p>Definere behov, regler og eierskap.</p></li>
  <li><span class="iga-step">02</span><h4>Gjennomføre</h4><p>Tildele eller trekke tilbake tilgang.</p></li>
  <li><span class="iga-step">03</span><h4>Kontrollere</h4><p>Gjennomgå faktisk tilgang og behandle avvik.</p></li>
</ol>
    <p class="iga-message">Automatisering og kontroll hører sammen.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Kontroll kan bestå av planlagte tilgangsgjennomganger, avvikssjekker og revisjonsspor. Teknisk støtte alene etablerer ikke eierskap.</aside>
  </section>
</section>
'@
    '06-den-ansattes-livssyklus.html' = @'
<section id="ansattes-livssyklus" class="iga-stack">
  <section id="ansattes-livssyklus-oversikt" class="iga-page">
    <p class="iga-kicker">05 / 12 · Fra IAM til IGA</p>
    <h2>Den ansattes livssyklus</h2>
    <p class="iga-subtitle">Joiner – Mover – Leaver.</p>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Ansettelse</h4><p>Gi nødvendige tilganger ved oppstart.</p></li>
  <li><span class="iga-step">02</span><h4>Endring</h4><p>Tilpass tilgang til nye arbeidsoppgaver.</p></li>
  <li><span class="iga-step">03</span><h4>Avslutning</h4><p>Trekk tilbake tilgang når behovet opphører.</p></li>
</ol>
    <p class="iga-message">Tilgang følger arbeidsbehovet – ikke bare brukerkontoen.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Bruk én fiktiv ansatt som eksempel gjennom presentasjonen. Ved flere stillinger må rettigheter som fortsatt er begrunnet i en aktiv rolle beholdes.</aside>
  </section>
  <section id="ansattes-livssyklus-fordypning" class="iga-page">
    <p class="iga-kicker">05 / 12 · Fordypning</p>
    <h2>Eksempel: Fra ansettelse til avslutning</h2>
    <table class="iga-table"><thead><tr><th scope="col">Hendelse</th><th scope="col">IGA-respons</th></tr></thead><tbody>
<tr><th scope="row">Ny medarbeider</th><td>Bruk HR-data og regler til å tildele grunnleggende tilgang.</td></tr>
<tr><th scope="row">Ny stilling</th><td>Beregn ny tilgang, vurder tidligere roller og eventuelle unntak.</td></tr>
<tr><th scope="row">Midlertidig oppgave</th><td>Tidsbegrens ekstra tilgang og avklar ansvar.</td></tr>
<tr><th scope="row">Slutter</th><td>Trekk tilbake tilganger etter fastsatte regler og kontroller resultatet.</td></tr>
</tbody></table>
    <p class="iga-message">Livssyklusen krever pålitelige kildedata og integrasjoner.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Forklar at tidspunkt og unntak styres av virksomhetens regler, ikke at alle kontoer nødvendigvis slettes umiddelbart.</aside>
  </section>
</section>
'@
    '07-fra-manuell-til-automatisert.html' = @'
<section id="automatiserte-prosesser" class="iga-stack">
  <section id="automatiserte-prosesser-oversikt" class="iga-page">
    <p class="iga-kicker">06 / 12 · Fra IAM til IGA</p>
    <h2>Fra manuelt til automatisert</h2>
    <p class="iga-subtitle">Standardiser gjentakende oppgaver, og behold kontroll over unntak.</p>
    <div class="iga-grid iga-grid--2 iga-compare">
<article class="iga-card "><h4>Manuell prosess</h4><ul><li>Bestilling og avklaring</li><li>Registrering i flere systemer</li><li>Manuell oppfølging</li></ul></article>
<article class="iga-card iga-card--accent"><h4>Automatisert prosess</h4><ul><li>Hendelse fra autoritativ kilde</li><li>Regelbasert beslutning og utførelse</li><li>Avvik til ansvarlig for behandling</li></ul></article>
</div>
    <p class="iga-message">Automatiser det som kan standardiseres – ikke alle beslutninger.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Eksempel: En HR-hendelse utløser beregning av standardtilgang. Godkjenning kan fortsatt være nødvendig for sensitiv eller ikke-standardisert tilgang.</aside>
  </section>
  <section id="automatiserte-prosesser-fordypning" class="iga-page">
    <p class="iga-kicker">06 / 12 · Fordypning</p>
    <h2>Eksempel på automatisert arbeidsflyt</h2>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>HR-hendelse</h4><p>En ny stilling registreres.</p></li>
  <li><span class="iga-step">02</span><h4>IGA</h4><p>Regler beregner behov og eventuelle godkjenninger.</p></li>
  <li><span class="iga-step">03</span><h4>Målsystem</h4><p>Tilganger oppdateres og resultat kontrolleres.</p></li>
</ol>
    <p class="iga-message">Feil og avvik må håndteres, ikke skjules av automatiseringen.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Beskriv behov for sporbarhet, feilbehandling, gjenforsøk og kontroll av faktisk resultat. Dette er en målmodell, ikke en påstand om eksisterende integrasjoner.</aside>
  </section>
</section>
'@
    '08-roller-og-tilganger.html' = @'
<section id="roller-og-tilganger" class="iga-stack">
  <section id="roller-og-tilganger-oversikt" class="iga-page">
    <p class="iga-kicker">07 / 12 · Fra IAM til IGA</p>
    <h2>Roller og tilganger</h2>
    <p class="iga-subtitle">Fra individuelle rettigheter til forvaltede tilgangsbehov.</p>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Arbeidsoppgave</h4><p>Hva skal den ansatte gjøre?</p></li>
  <li><span class="iga-step">02</span><h4>Rolle</h4><p>Hvilket tilgangsbehov følger oppgaven?</p></li>
  <li><span class="iga-step">03</span><h4>Rettigheter</h4><p>Hvilke konkrete systemtilganger trengs?</p></li>
</ol>
    <p class="iga-message">En rolle samler et definert tilgangsbehov.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Forklar RBAC med et enkelt eksempel. Roller kan knyttes til stilling, enhet eller oppgave, men individuell og tidsbegrenset tilgang kan fortsatt være nødvendig.</aside>
  </section>
  <section id="roller-og-tilganger-fordypning" class="iga-page">
    <p class="iga-kicker">07 / 12 · Fordypning</p>
    <h2>Eksempel: Flere roller for én ansatt</h2>
    <table class="iga-table"><thead><tr><th scope="col">Rolle</th><th scope="col">Illustrativ tilgang</th><th scope="col">Grunnlag</th></tr></thead><tbody>
<tr><th scope="row">Ansatt</th><td>Grunnleggende tjenester</td><td>Aktivt arbeidsforhold</td></tr>
<tr><th scope="row">Saksbehandler</th><td>Relevant fagsystem</td><td>Arbeidsoppgave</td></tr>
<tr><th scope="row">Leder</th><td>Lederfunksjoner</td><td>Lederansvar</td></tr>
<tr><th scope="row">Prosjektdeltaker</th><td>Prosjektområde</td><td>Tidsbegrenset oppdrag</td></tr>
</tbody></table>
    <p class="iga-message">Minste privilegium: gi bare den tilgangen oppgaven krever.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Tilgangseksemplene er illustrative. Faktiske roller og rettigheter må avklares med system- og rolleeiere.</aside>
  </section>
</section>
'@
    '09-selvbetjening.html' = @'
<section id="selvbetjening" class="iga-stack">
  <section id="selvbetjening-oversikt" class="iga-page">
    <p class="iga-kicker">08 / 12 · Fra IAM til IGA</p>
    <h2>Selvbetjening</h2>
    <p class="iga-subtitle">En tydelig inngang for å finne og be om tilgang.</p>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Finn</h4><p>Søk etter en rolle eller tjeneste.</p></li>
  <li><span class="iga-step">02</span><h4>Be om</h4><p>Oppgi behov og eventuell varighet.</p></li>
  <li><span class="iga-step">03</span><h4>Få tilgang</h4><p>Godkjenning og utførelse etter gjeldende regler.</p></li>
</ol>
    <p class="iga-message">Mindre administrasjon og mer forutsigbarhet for ansatte og ledere.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Selvbetjening skal forenkle prosessen, ikke omgå sikkerhetskrav. Vis forskjellen på standardtilgang fra livssyklusen og ekstra tilgang som krever forespørsel.</aside>
  </section>
  <section id="selvbetjening-fordypning" class="iga-page">
    <p class="iga-kicker">08 / 12 · Fordypning</p>
    <h2>Hvem gjør hva?</h2>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Ansatt</h4><p>Beskriver behov og følger status.</p></article>
  <article class="iga-card"><h4>Godkjenner</h4><p>Vurderer forespørselen etter regler og ansvar.</p></article>
  <article class="iga-card"><h4>IGA</h4><p>Orkestrerer godkjenning, tildeling og sporbarhet.</p></article>
  <article class="iga-card"><h4>Systemeier</h4><p>Definerer tilgangsregler og håndterer relevante avvik.</p></article>
</div>
    <p class="iga-message">En forespørsel er ikke det samme som en godkjent tilgang.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Godkjenningsansvar og behov for flere godkjennere varierer med tilgangstype og lokal styringsmodell.</aside>
  </section>
</section>
'@
    '10-governance.html' = @'
<section id="governance" class="iga-stack">
  <section id="governance-oversikt" class="iga-page">
    <p class="iga-kicker">09 / 12 · Fra IAM til IGA</p>
    <h2>Governance – styring og kontroll</h2>
    <p class="iga-subtitle">Hvem eier tilgangen, og hvordan vet vi at den fortsatt er riktig?</p>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Eierskap</h4><p>Definere hvem som har ansvar for roller og tilgang.</p></article>
  <article class="iga-card"><h4>Tilgangsgjennomgang</h4><p>Bekrefte, endre eller fjerne eksisterende tilganger.</p></article>
  <article class="iga-card"><h4>Regler</h4><p>Forebygge uheldige kombinasjoner av rettigheter.</p></article>
  <article class="iga-card"><h4>Revisjonsspor</h4><p>Dokumentere beslutninger, endringer og avvik.</p></article>
</div>
    <p class="iga-message">Kontroll skal være en del av den løpende forvaltningen.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Forklar Access Review, Access Certification og Segregation of Duties i vanlig språk. IGA gir verktøy for kontroll, men virksomheten må definere ansvar, regler og oppfølging.</aside>
  </section>
  <section id="governance-fordypning" class="iga-page">
    <p class="iga-kicker">09 / 12 · Fordypning</p>
    <h2>Fordypning: En tilgangsgjennomgang</h2>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Oversikt</h4><p>Samle aktuelle tilganger og grunnlag.</p></li>
  <li><span class="iga-step">02</span><h4>Vurdering</h4><p>Ansvarlig bekrefter eller avviser behovet.</p></li>
  <li><span class="iga-step">03</span><h4>Oppfølging</h4><p>Gjennomfør endringer og kontroller at de er utført.</p></li>
</ol>
    <p class="iga-message">En gjennomgang har først verdi når beslutningene følges opp.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Eksempel: En leder eller systemeier får en avgrenset oversikt til vurdering. Hvem som er ansvarlig må defineres i styringsmodellen.</aside>
  </section>
</section>
'@
    '02-Hovedpilarene i plattformen.html' = @'
<section id="fremtidens-losning" class="iga-stack">
  <section id="fremtidens-losning-oversikt" class="iga-page">
    <p class="iga-kicker">10 / 12 · Fra IAM til IGA</p>
    <h2>Fremtidens løsning – midPoint</h2>
    <p class="iga-subtitle">En samlet plattform for IDM og IGA, integrert med øvrige IAM-tjenester.</p>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Livssyklus og provisjonering</h4><p>HR-drevne identiteter, synkronisering og tilgangsendringer.</p></article>
  <article class="iga-card"><h4>Tilgang og roller</h4><p>Rollemodell, selvbetjening og godkjenningsprosesser.</p></article>
  <article class="iga-card"><h4>Styring og etterlevelse</h4><p>Tilgangsgjennomgang, regler og revisjonsspor.</p></article>
  <article class="iga-card"><h4>Åpen arkitektur</h4><p>Konnektorer, integrasjoner og simulering av endringer.</p></article>
</div>
    <p class="iga-message">Felles identitetsmodell · Åpen kildekode · Integrasjon med eksisterende systemer</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Dette viderefører de fire hovedpilarene fra den eksisterende midPoint-sliden. midPoint er IGA/IDM-plattformen, ikke en erstatning for alle IAM-tjenester. Integrasjonsmuligheter, driftsmodell, support og abonnement må vurderes konkret.</aside>
  </section>
  <section id="fremtidens-losning-fordypning" class="iga-page">
    <p class="iga-kicker">10 / 12 · Fordypning</p>
    <h2>Fordypning: Plattformens plass i IAM</h2>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Kildesystemer</h4><p>HR og andre autoritative kilder.</p></li>
  <li><span class="iga-step">02</span><h4>midPoint – IGA</h4><p>Identiteter, roller, regler, styring og provisjonering.</p></li>
  <li><span class="iga-step">03</span><h4>Målsystemer</h4><p>AD, Entra ID og relevante fagsystemer.</p></li>
</ol>
    <p class="iga-message">Innlogging og autentisering ivaretas av etablerte IAM-tjenester.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Forklar at konnektorer og API-er må konfigureres og testes. Synkroniseringens frekvens avhenger av kildene og integrasjonene. Simulering og role mining (analyse av eksisterende tilgangsmønstre) vurderes ved innføring. Vurder også lokal drift, sky eller hybrid ut fra virksomhetens krav.</aside>
  </section>
</section>
'@
    '11-gevinster.html' = @'
<section id="gevinster" class="iga-stack">
  <section id="gevinster-oversikt" class="iga-page">
    <p class="iga-kicker">11 / 12 · Fra IAM til IGA</p>
    <h2>Hva oppnår virksomheten?</h2>
    <p class="iga-subtitle">Forventede gevinster som bør måles og følges opp.</p>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Effektivisering</h4><p>Færre manuelle steg og kortere behandlingstid.</p></article>
  <article class="iga-card"><h4>Sikkerhet</h4><p>Tilganger bedre tilpasset det faktiske behovet.</p></article>
  <article class="iga-card"><h4>Oversikt</h4><p>Bedre innsikt i hvem som har tilgang, og hvorfor.</p></article>
  <article class="iga-card"><h4>Etterlevelse</h4><p>Mer systematisk dokumentasjon og kontroll.</p></article>
</div>
    <p class="iga-message">Gevinster må dokumenteres gjennom måling, ikke bare antas.</p>
    <p class="iga-navigation">↓ Fordypning · → Neste tema</p>
    <aside class="notes">Dette er mål, ikke realiserte gevinster. Få frem at effektivitet og sikkerhet skal vurderes samlet.</aside>
  </section>
  <section id="gevinster-fordypning" class="iga-page">
    <p class="iga-kicker">11 / 12 · Fordypning</p>
    <h2>Hvordan kan vi måle gevinstene?</h2>
    <table class="iga-table"><thead><tr><th scope="col">Område</th><th scope="col">Eksempel på indikator</th></tr></thead><tbody>
<tr><th scope="row">Effektivitet</th><td>Tid fra godkjent behov til aktiv tilgang.</td></tr>
<tr><th scope="row">Livssyklus</th><td>Tid fra avslutning til bekreftet tilbakekalling.</td></tr>
<tr><th scope="row">Kontroll</th><td>Andel gjennomgåtte tilganger og lukkede avvik.</td></tr>
<tr><th scope="row">Automatisering</th><td>Andel standardendringer utført uten manuelle steg.</td></tr>
</tbody></table>
    <p class="iga-message">Etabler nullpunkt og målemetode før innføring.</p>
    <p class="iga-navigation">↑ Hovedslide · → Neste tema</p>
    <aside class="notes">Unngå å love prosentsatser eller besparelser uten et dokumentert utgangspunkt.</aside>
  </section>
</section>
'@
    '12-veien-videre.html' = @'
<section id="veien-videre" class="iga-stack">
  <section id="veien-videre-oversikt" class="iga-page">
    <p class="iga-kicker">12 / 12 · Fra IAM til IGA</p>
    <h2>Veien videre</h2>
    <p class="iga-subtitle">Trinnvis innføring med virksomhetsbehov som utgangspunkt.</p>
    <ol class="iga-flow">
  <li><span class="iga-step">01</span><h4>Kartlegg</h4><p>Dagens prosesser, ansvar, data og integrasjoner.</p></li>
  <li><span class="iga-step">02</span><h4>Pilotér</h4><p>Avgrenset livssyklus og tilgangsmodell.</p></li>
  <li><span class="iga-step">03</span><h4>Utvid</h4><p>Flere systemer, roller og styringsprosesser.</p></li>
</ol>
    <p class="iga-message">Start avgrenset, mål effekten og utvid basert på erfaring.</p>
    <p class="iga-navigation">↓ Fordypning</p>
    <aside class="notes">Presenter en mulig retning, ikke et besluttet prosjekt eller en tidsplan. Prioriter avhengigheter og ansvar før teknisk implementering.</aside>
  </section>
  <section id="veien-videre-fordypning" class="iga-page">
    <p class="iga-kicker">12 / 12 · Fordypning</p>
    <h2>Hva må avklares før en pilot?</h2>
    <div class="iga-grid iga-grid--4">
  <article class="iga-card"><h4>Omfang</h4><p>Velg målgruppe, system og avgrenset prosess.</p></article>
  <article class="iga-card"><h4>Data</h4><p>Avklar autoritativ kilde, kvalitet og identitetsnøkler.</p></article>
  <article class="iga-card"><h4>Ansvar</h4><p>Utpek prosess-, rolle- og systemeiere.</p></article>
  <article class="iga-card"><h4>Akseptanse</h4><p>Definer sikkerhet, testkriterier og gevinstmåling.</p></article>
</div>
    <p class="iga-message">Neste steg: bli enige om en avgrenset pilot og hvordan den skal vurderes.</p>
    <p class="iga-navigation">↑ Hovedslide</p>
    <aside class="notes">Dette er et forslag til beslutningsgrunnlag. Ikke impliser godkjenning, finansiering eller at pilot allerede er startet.</aside>
  </section>
</section>
'@
    'iga-presentation.css' = @'
/* Shared styles for the IGA topic pages; existing slides remain unaffected. */
.reveal .iga-page { text-align: left; }
.reveal .iga-page h2 { font-size: 1.30em; line-height: 1.12; text-transform: none; margin: 0 0 .35em; }
.reveal .iga-page .iga-kicker { color: #83baff; font-size: .38em; font-weight: 700; text-transform: uppercase; letter-spacing: .10em; margin: 0 0 1em; }
.reveal .iga-page .iga-subtitle { font-size: .60em; color: #c4cbd4; margin: 0 0 1.15em; }
.reveal .iga-page .iga-grid { display: grid; gap: 16px; margin: 0 0 22px; }
.reveal .iga-page .iga-grid--2, .reveal .iga-page .iga-grid--4 { grid-template-columns: repeat(2, minmax(0, 1fr)); }
.reveal .iga-page .iga-grid--3 { grid-template-columns: repeat(3, minmax(0, 1fr)); }
.reveal .iga-page .iga-card { box-sizing: border-box; min-width: 0; padding: 19px; background: rgba(150,165,185,.10); border-top: 4px solid #2b7de9; border-radius: 8px; }
.reveal .iga-page .iga-card--accent { border-top-color: #10b981; }
.reveal .iga-page .iga-card h4, .reveal .iga-page .iga-flow h4 { font-size: .65em; text-transform: none; line-height: 1.25; margin: 0 0 .5em; }
.reveal .iga-page .iga-card p, .reveal .iga-page .iga-flow p { font-size: .52em; line-height: 1.45; margin: 0; }
.reveal .iga-page .iga-card ul { font-size: .52em; line-height: 1.55; margin: 0 0 0 1.05em; }
.reveal .iga-page .iga-card li + li { margin-top: .38em; }
.reveal .iga-page .iga-flow { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 22px; width: 100%; list-style: none; margin: 0 0 22px; padding: 0; }
.reveal .iga-page .iga-flow li { position: relative; box-sizing: border-box; min-width: 0; padding: 18px; border-radius: 8px; background: rgba(150,165,185,.10); border-top: 4px solid #2b7de9; }
.reveal .iga-page .iga-flow li:not(:last-child)::after { content: "→"; position: absolute; right: -22px; top: 45%; width: 22px; text-align: center; font-size: .48em; color: #83baff; }
.reveal .iga-page .iga-step { display: block; color: #83baff; font-size: .50em; font-weight: 700; margin-bottom: .6em; }
.reveal .iga-page .iga-message { font-size: .57em; line-height: 1.4; background: rgba(16,185,129,.10); border-left: 4px solid #10b981; padding: 14px 18px; border-radius: 5px; margin: 0; }
.reveal .iga-page .iga-navigation { color: #c4cbd4; font-size: .36em; text-align: right; margin: 16px 0 0; }
.reveal .iga-page .iga-table { width: 100%; table-layout: fixed; border-collapse: collapse; font-size: .48em; line-height: 1.4; margin: 0 0 22px; }
.reveal .iga-page .iga-table th, .reveal .iga-page .iga-table td { padding: 10px 12px; vertical-align: top; text-align: left; border-bottom: 1px solid rgba(180,190,200,.25); }
.reveal .iga-page .iga-table thead th { color: #83baff; }
.reveal .iga-page .iga-table th:first-child { width: 26%; }
.reveal .iga-page .iga-table tbody th { font-weight: 600; }
'@
    'index.ts' = @'
import "./iga-presentation.css";
import foredragsholder from "./00-foredragsholder.html?raw";
import fraIamTilIga from "./03-fra-iam-til-iga.html?raw";
import dagensUtfordringer from "./04-dagens-utfordringer.html?raw";
import begrepsavklaring from "./01-begrepsavklaring.html?raw";
import hvaErIga from "./05-hva-er-iga.html?raw";
import ansattesLivssyklus from "./06-den-ansattes-livssyklus.html?raw";
import automatiserteProsesser from "./07-fra-manuell-til-automatisert.html?raw";
import rollerOgTilganger from "./08-roller-og-tilganger.html?raw";
import selvbetjening from "./09-selvbetjening.html?raw";
import governance from "./10-governance.html?raw";
import hovedpilarer from "./02-Hovedpilarene i plattformen.html?raw";
import gevinster from "./11-gevinster.html?raw";
import veienVidere from "./12-veien-videre.html?raw";

// One horizontal column per topic; nested sections provide optional detail.
export const slides = [
  foredragsholder,
  fraIamTilIga,
  dagensUtfordringer,
  begrepsavklaring,
  hvaErIga,
  ansattesLivssyklus,
  automatiserteProsesser,
  rollerOgTilganger,
  selvbetjening,
  governance,
  hovedpilarer,
  gevinster,
  veienVidere,
];
'@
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
if (-not $PSCmdlet.ShouldProcess($root, 'Oppdatere IGA-presentasjonen (12 temaer med fordypning)')) { return }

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
Write-Host 'Oppdatert: 12 temaer, 24 temalysbilder og eksisterende foredragsholder.'
Write-Host "Backup: $backup"
Write-Host 'Valider: pnpm build'
Write-Host 'Start:   pnpm dev (åpne /presentation.html)'
