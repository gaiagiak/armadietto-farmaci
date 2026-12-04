// seleziona.js — sceglie i farmaci comuni e prepara i campi per l'app
const { usoDomestico } = require('./filtra');

// ── Le regole ───────────────────────────────────────────────
const PRINCIPI_ATTIVI = [
  // dolore e febbre
  'PARACETAMOLO', 'IBUPROFENE', 'KETOPROFENE', 'ACIDO ACETILSALICILICO', 'NAPROSSENE', 'DICLOFENAC',
  // allergia
  'CETIRIZINA', 'LEVOCETIRIZINA', 'LORATADINA', 'DESLORATADINA', 'BILASTINA',
  // stomaco e intestino
  'OMEPRAZOLO', 'PANTOPRAZOLO', 'ESOMEPRAZOLO', 'LANSOPRAZOLO', 'ALGINATO', 'SIMETICONE',
  'DOMPERIDONE', 'LOPERAMIDE', 'LATTULOSIO', 'MACROGOL', 'BISACODILE', 'DIMENIDRINATO',
  // tosse e raffreddore
  'AMBROXOLO', 'ACETILCISTEINA', 'CARBOCISTEINA', 'DESTROMETORFANO', 'XILOMETAZOLINA',
  // occhi
  'NAFAZOLINA', 'TETRIZOLINA', 'KETOTIFENE', 'TOBRAMICINA',
  // pelle
  'BETAMETASONE', 'IDROCORTISONE', 'MOMETASONE', 'CLOTRIMAZOLO', 'ACICLOVIR', 'FUSIDICO',
  'CLOREXIDINA', 'IODOPOVIDONE',
  // antibiotici e cortisone
  'AMOXICILLINA', 'AZITROMICINA', 'CLARITROMICINA', 'PREDNISONE',
  // altro
  'SALBUTAMOLO', 'COLECALCIFEROLO',
];

// Forme che dopo l'apertura hanno una validità ridotta...
const DA_APRIRE = /collirio|oftalm|sciroppo|soluzione orale|sospensione orale|gocce|crema|gel|unguento|spray|soluzione cutanea|schiuma|emulsione|colluttorio|nebulizz/i;
// ...tranne bustine, monodose e simili, che si usano tutte in una volta
// (controllato su forma E descrizione: "12 BUSTINE" è scritto solo nella descrizione)
const MAI_DA_APRIRE = /bustin|monodose|capsul|granulat|inalazione/i;
// ────────────────────────────────────────────────────────────

// Nel file AIFA alcuni caratteri speciali (trattini, virgolette) sono diventati "?":
// li tolgo e compatto gli spazi doppi
const testo = s => s.replace(/\?/g, ' ').replace(/\s+/g, ' ').trim();

// 1. Tengo le confezioni che contengono almeno uno dei principi attivi
const comuni = usoDomestico.filter(c =>
  PRINCIPI_ATTIVI.some(pa => c.PA_ASSOCIATI.includes(pa))
);

// 2 e 3. Trasformo ogni riga del CSV nell'oggetto che userà l'app
const farmaci = comuni.map(c => ({
  aic: c.CODICE_AIC,
  nome: testo(c.DENOMINAZIONE),
  confezione: testo(c.DESCRIZIONE),
  principioAttivo: c.PA_ASSOCIATI,
  azienda: c.RAGIONE_SOCIALE,
  forma: c.FORMA,
  daAprire: DA_APRIRE.test(c.FORMA) && !MAI_DA_APRIRE.test(c.FORMA + ' ' + c.DESCRIZIONE),
  foglioIllustrativo: c.LINK_FI,
}));

console.log('Confezioni comuni:', farmaci.length);
console.log('Di cui da aprire:', farmaci.filter(f => f.daAprire).length);

module.exports = { farmaci };