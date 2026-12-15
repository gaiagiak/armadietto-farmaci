import '../models/confezione.dart';
import '../models/farmaco.dart';

/// Confezioni finte per provare la schermata prima di avere Hive.
/// Le date sono calcolate a partire da oggi, così ogni giorno
/// si vedono tutti e tre gli stati (ok, in scadenza, scaduto).
/// Verrà eliminato quando l'armadietto sarà salvato davvero.
DateTime _traGiorni(int giorni) {
  final oggi = DateTime.now();
  return DateTime(oggi.year, oggi.month, oggi.day + giorni);
}

const _eustamyl = Farmaco(
  aic: '039436011',
  nome: 'EUSTAMYL',
  confezione: '0,5 MG/ML COLLIRIO, SOLUZIONE- FLACONE DA 10 ML',
  principioAttivo: 'KETOTIFENE',
  azienda: 'VISUFARMA S.P.A.',
  forma: 'Collirio, soluzione',
  daAprire: true,
  foglioIllustrativo:
      'https://api.aifa.gov.it/aifa-bdf-eif-be/1.0.0/organizzazione/902/farmaci/39436/stampati?ts=FI',
);

const _tachipirina = Farmaco(
  aic: '012745372',
  nome: 'TACHIPIRINA',
  confezione: '120 MG/5ML SCIROPPO FLACONE IN PET DA 240 ML',
  principioAttivo: 'PARACETAMOLO',
  azienda: 'AZIENDE CHIMICHE RIUNITE ANGELINI FRANCESCO A.C.R.A.F. S.P.A.',
  forma: 'Sciroppo',
  daAprire: true,
  foglioIllustrativo:
      'https://api.aifa.gov.it/aifa-bdf-eif-be/1.0.0/organizzazione/219/farmaci/12745/stampati?ts=FI',
);

const _moment = Farmaco(
  aic: '025669211',
  nome: 'MOMENT',
  confezione: '200 MG GRANULATO PER SOLUZIONE ORALE - 12 BUSTINE',
  principioAttivo: 'IBUPROFENE',
  azienda: 'AZIENDE CHIMICHE RIUNITE ANGELINI FRANCESCO A.C.R.A.F. S.P.A.',
  forma: 'Granulato per soluzione orale',
  daAprire: false,
  foglioIllustrativo:
      'https://api.aifa.gov.it/aifa-bdf-eif-be/1.0.0/organizzazione/219/farmaci/25669/stampati?ts=FI',
);

List<Confezione> datiDiProva() => [
      // Collirio aperto 10 giorni fa, valido 28 giorni: scade tra 18 giorni
      Confezione(
        id: 'prova_1',
        farmaco: _eustamyl,
        scadenza: _traGiorni(700),
        dataApertura: _traGiorni(-10),
        giorniDopoApertura: 28,
      ),
      // Bustine chiuse, due scatole, ancora lontane dalla scadenza
      Confezione(
        id: 'prova_2',
        farmaco: _moment,
        scadenza: _traGiorni(120),
        quantita: 2,
      ),
      // Sciroppo chiuso ma già scaduto
      Confezione(
        id: 'prova_3',
        farmaco: _tachipirina,
        scadenza: _traGiorni(-5),
      ),
      // Prodotto inserito a mano, non presente nel catalogo AIFA
      Confezione(
        id: 'prova_4',
        nomeLibero: 'Vitamina C effervescente',
        scadenza: _traGiorni(25),
      ),
    ];
