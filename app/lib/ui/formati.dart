/// Piccole funzioni per mostrare le date in italiano.
const _mesi = [
  'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
  'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre',
];

/// Es. "29 dicembre 2026"
String dataEstesa(DateTime d) => '${d.day} ${_mesi[d.month - 1]} ${d.year}';

/// Es. "05/03/2028"
String dataBreve(DateTime d) =>
    '${_dueCifre(d.day)}/${_dueCifre(d.month)}/${d.year}';

String _dueCifre(int n) => n.toString().padLeft(2, '0');