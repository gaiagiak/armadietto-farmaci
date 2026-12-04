# Armadietto dei farmaci

**Studente:** Gaia Giacomini · **Matricola:** 346786
Progetto per l'esame di Programmazione di dispositivi mobili e interfacce utente (PDMIU).

## Panoramica

App Flutter per gestire i farmaci di casa: si cerca il farmaco in una banca dati, lo si aggiunge al proprio armadietto con scadenza e quantità, si segna quando viene aperto, e l'app mostra la *scadenza effettiva*, cioè la prima tra la scadenza stampata e la fine della validità dopo l'apertura (ad esempio 28 giorni per molti colliri).

*In sviluppo.*

## Esperienza utente

*Screenshot e descrizione delle schermate: da completare.*

## Tecnologie e scelte

### Dati dei farmaci

I dati provengono dagli open data di AIFA (Agenzia Italiana del Farmaco), dataset "Confezioni e fornitura", con licenza [CC-BY 4.0](https://www.aifa.gov.it/open-data).

Il file originale (circa 160.000 confezioni, 82 MB) viene ridotto da uno script Node nella cartella `dati/`:

1. **Lettura** del CSV (`leggi.js`).
2. **Filtri** (`filtra.js`): solo confezioni autorizzate, non omeopatiche, con regime di fornitura da farmacia e forma d'uso domestico (esclusi iniettabili, infusioni, gas medicinali).
3. **Selezione** (`seleziona.js`): confezioni di 46 principi attivi d'uso comune; per ogni confezione si stabilisce se ha senso tracciarne l'apertura (colliri, sciroppi, creme…).
4. **Scrittura** (`scrivi.js`) di `farmaci.json`: circa 8.500 confezioni, con data di generazione, fonte e licenza.

Il file è pubblicato con GitHub Pages e l'app lo scarica via HTTP.

**Rigenerare i dati:**

1. Scaricare il CSV "Confezioni e fornitura" dalla pagina [Liste dei farmaci](https://www.aifa.gov.it/liste-dei-farmaci) di AIFA e salvarlo come `dati/confezioni_fornitura.csv`.
2. Dalla cartella `dati/` eseguire `node scrivi.js` (serve Node.js).

### App

*Da completare: Flutter, gestione dello stato, database locale, navigazione e layout responsive.*

## Fonte dei dati

Dati AIFA – Agenzia Italiana del Farmaco, rilasciati con licenza CC-BY 4.0. I dati sono stati filtrati e trasformati come descritto sopra.
