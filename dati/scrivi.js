// scrivi.js — ultimo passo: salva farmaci.json per l'app
// Lancia questo file: esegue da solo anche leggi, filtra e seleziona.
const fs = require('fs');
const { farmaci } = require('./seleziona');

// Ordino per nome e confezione: il file è più leggibile e sempre uguale a parità di dati
farmaci.sort((a, b) =>
  a.nome.localeCompare(b.nome) || a.confezione.localeCompare(b.confezione)
);

const risultato = {
  aggiornato: new Date().toISOString().slice(0, 10),   // es. "2026-12-04"
  fonte: 'AIFA – Agenzia Italiana del Farmaco, open data "Confezioni e fornitura"',
  licenza: 'CC-BY 4.0',
  totale: farmaci.length,
  farmaci,
};

// Senza spazi né a capo: il file è più leggero da scaricare.
// Per leggerlo a occhio: JSON.stringify(risultato, null, 2)
fs.writeFileSync('farmaci.json', JSON.stringify(risultato));

const kb = (fs.statSync('farmaci.json').size / 1024).toFixed(0);
console.log(`Scritto farmaci.json: ${farmaci.length} confezioni, ${kb} KB`);