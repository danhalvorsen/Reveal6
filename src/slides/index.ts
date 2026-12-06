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
export const slides = [
  foredragsholder,
  fraIamTilIga,
  dagensUtfordringer,
  begrepsavklaring,
  hvaErIgaStack,
  ansattesLivssyklus,
  automatiserteProsesser,
  rollerOgTilganger,
  selvbetjening,
  governance,
  hovedpilarer,
  gevinster,
  veienVidere,
];
