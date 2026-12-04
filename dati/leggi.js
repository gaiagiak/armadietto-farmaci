// leggi.js — trasforma il CSV AIFA in una lista di oggetti
const fs = require('fs');

function leggiCsv(percorso) {
  const righe = fs.readFileSync(percorso, 'utf8')
    .split(/\r?\n/)
    .filter(r => r.trim() !== '');           // salto le righe vuote

  // Tolgo le virgolette intorno a ogni valore e gli spazi ai bordi
  const pulisci = v => v.replace(/^"|"$/g, '').trim();

  const colonne = righe[0].split(';').map(pulisci);

  // Ogni riga diventa { CODICE_AIC: '...', DENOMINAZIONE: '...', ... }
  return righe.slice(1).map(riga => {
    const valori = riga.split(';').map(pulisci);
    const oggetto = {};
    colonne.forEach((nome, i) => { oggetto[nome] = valori[i]; });
    return oggetto;
  });
}

// Quante righe per ogni valore di una colonna
function conta(lista, colonna) {
  const conteggi = {};
  for (const c of lista) conteggi[c[colonna]] = (conteggi[c[colonna]] || 0) + 1;
  console.table(conteggi);
}

// Esegui i conteggi solo se lanci direttamente "node leggi.js"
if (require.main === module) {
  const confezioni = leggiCsv('confezioni_fornitura.csv');
  console.log('Confezioni lette:', confezioni.length);
  conta(confezioni, 'TIPO_PROCEDURA');
  conta(confezioni, 'FORNITURA');
}

module.exports = { leggiCsv, conta };