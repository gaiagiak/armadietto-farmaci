// filtra.js — tiene solo le confezioni da armadietto di casa
const { leggiCsv, conta } = require('./leggi');

// ── Le regole, in un solo punto ─────────────────────────────
const FORNITURE_AMMESSE = [
  'Medicinali non soggetti a prescrizione medica, da banco.',
  'Medicinali non soggetti a prescrizione medica ma non da banco',
  'Medicinali soggetti a prescrizione medica',
  'Medicinali soggetti a prescrizione medica da rinnovare volta per volta',
];

// Forme che non si usano a casa. \b = parola intera,
// così "gas" non scarta per sbaglio i "gastroresistenti"
const FORME_ESCLUSE = /iniett|infusion|\bgas\b|dialisi|parenteral|endoven|non nota/i;
// ────────────────────────────────────────────────────────────

const tutte = leggiCsv('confezioni_fornitura.csv');
console.log('Totale:', tutte.length);

const autorizzate = tutte.filter(c => c.STATO_AMMINISTRATIVO === 'Autorizzata');
console.log('Autorizzate:', autorizzate.length);

const senzaOmeopatici = autorizzate.filter(c => c.TIPO_PROCEDURA !== 'Omeopatico');
console.log('Senza omeopatici:', senzaOmeopatici.length);

const daFarmacia = senzaOmeopatici.filter(c => FORNITURE_AMMESSE.includes(c.FORNITURA));
console.log('Da farmacia:', daFarmacia.length);

const usoDomestico = daFarmacia.filter(c => !FORME_ESCLUSE.test(c.FORMA));
console.log('Uso domestico:', usoDomestico.length);

// Per rivedere le forme rimaste: conta(usoDomestico, 'FORMA');

module.exports = { usoDomestico };