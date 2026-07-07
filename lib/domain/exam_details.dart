import '../core/app_links.dart';
import 'models.dart';

// Fornisce descrizioni e link ufficiali degli esami.
class ExamDetails {
  // Descrizione generica usata quando non esiste un testo specifico.
  static const _fallbackDescription =
      'Insegnamento del piano di studi UniUrb. La scheda ufficiale consente di verificare programma, docente, obiettivi formativi, modalità d’esame e materiale didattico.';

  // Associa il nome dell'esame all'identificativo della pagina UniUrb.
  static const _courseIds = {
    // Primo anno
    'Programmazione Procedurale': '262432',
    'Reti Logiche': '262435',
    'Logica, Algebra e Geometria': '262433',
    'Algoritmi e Strutture Dati': '262416',
    'Architettura degli Elaboratori': '262417',
    'Analisi Matematica 1': '262434',
    'Lingua Inglese B1': '262418',

    // Secondo anno
    'Sistemi Operativi': '262419',
    'Programmazione e Modellazione a Oggetti': '264455',
    'Analisi Matematica 2': '262436',
    'Probabilità e Statistica Matematica': '262420',
    'Ingegneria e Architettura del Software': '264456',
    'Fisica Generale': '262439',
    'Elaborazione Numerica dei Segnali': '262441',
    'Tecnologie Web per la Gestione del Territorio': '266944',
    'Informatica Giuridica': '23729',
    'Sociologia della Comunicazione e dei Media Digitali': '264461',

    // Terzo anno
    'Basi di Dati': '266569',
    'Linguaggi di Programmazione e Verifica del Software': '264453',
    'Reti di Calcolatori': '266568',
    'Programmazione Logica e Funzionale': '266575',
    'Fisica e Quantum Computing': '266578',
    'Simulazione Numerica': '266574',
    'Sistemi per l’Internet of Things': '266576',
    "Sistemi per l'Internet of Things": '266576',
    'Geomatica': '266570',
    'Economia Aziendale': '262425',
    'Economia e Gestione delle Imprese': '266567',
    'Internet Studies': '266577',
    'Analisi delle Reti Sociali': '266571',

    // Esami a scelta
    'Pensiero Computazionale in Classe': '268989',
    'Umano Digitale': '268994',
    'Gestione d’Impresa e Marketing': '261839',
    "Gestione d'Impresa e Marketing": '261839',
  };

  // Descrizioni sintetiche individuate tramite parole chiave.
  static const _descriptions = {
    'programmazione procedurale':
        'Introduce i fondamenti della programmazione imperativa: variabili, controllo del flusso, funzioni, strutture dati elementari e risoluzione algoritmica dei problemi.',
    'reti logiche':
        'Studia la rappresentazione binaria dell’informazione, l’algebra booleana, le porte logiche, i circuiti combinatori e sequenziali.',
    'algoritmi':
        'Approfondisce progettazione, analisi e complessità degli algoritmi, con strutture dati fondamentali e tecniche di risoluzione efficiente.',
    'architettura':
        'Analizza l’organizzazione interna degli elaboratori: CPU, memoria, istruzioni macchina, rappresentazione dei dati e livelli hardware/software.',
    'analisi matematica 1':
        'Tratta limiti, continuità, derivate, integrali e strumenti di calcolo differenziale e integrale per funzioni reali.',
    'analisi matematica 2':
        'Approfondisce funzioni di più variabili, derivate parziali, integrali multipli, campi vettoriali e strumenti matematici avanzati.',
    'sistemi operativi':
        'Studia processi, thread, memoria, file system, concorrenza, scheduling e gestione delle risorse di un sistema operativo.',
    'modellazione a oggetti':
        'Introduce progettazione e sviluppo orientato agli oggetti, classi, ereditarietà, polimorfismo, interfacce e modellazione software.',
    'basi di dati':
        'Studia progettazione concettuale e logica dei database, modello relazionale, SQL, normalizzazione e interrogazione dei dati.',
    'reti di calcolatori':
        'Analizza architetture di rete, protocolli, livelli TCP/IP, indirizzamento, routing, trasporto e applicazioni distribuite.',
    'linguaggi di programmazione':
        'Approfondisce paradigmi linguistici, semantica, verifica del software, proprietà dei programmi e strumenti formali.',
    'programmazione logica':
        'Introduce paradigmi dichiarativi, programmazione logica e funzionale, valutazione delle espressioni e ragionamento simbolico.',
    'quantum':
        'Introduce concetti di computazione quantistica, stati, misure, qubit e basi teoriche dei modelli di calcolo quantistico.',
    'fisica':
        'Fornisce modelli fisici e strumenti quantitativi utili alla comprensione dei fenomeni naturali e computazionali.',
    'segnali':
        'Tratta rappresentazione, elaborazione e analisi numerica dei segnali, con applicazioni computazionali e ingegneristiche.',
    'geomatica':
        'Introduce tecniche digitali per il trattamento di dati geografici, rilievo, rappresentazione e monitoraggio del territorio.',
    'economia aziendale':
        'Fornisce concetti di base su azienda, bilancio, organizzazione, processi gestionali e analisi economico-finanziaria.',
    'gestione delle imprese':
        'Approfondisce strategia, organizzazione, marketing, gestione operativa e processi decisionali delle imprese.',
    'informatica giuridica':
        'Analizza il rapporto tra tecnologie informatiche, diritto, normativa digitale, dati e responsabilità nei sistemi informativi.',
    'internet studies':
        'Studia ambienti digitali, comunicazione online, piattaforme, reti sociali e impatto sociotecnico dei media.',
    'media':
        'Studia ambienti digitali, comunicazione online, piattaforme, reti sociali e impatto sociotecnico dei media.',
    'analisi delle reti sociali':
        'Introduce modelli, metodi e strumenti per analizzare relazioni, grafi sociali, connessioni e strutture di rete.',
    'pensiero computazionale':
        'Approfondisce il pensiero algoritmico e computazionale come metodo per analizzare problemi, progettare soluzioni e insegnare concetti informatici.',
    'umano digitale':
        'Analizza il rapporto tra tecnologie digitali, società, cultura, interazione uomo-macchina e trasformazione dei processi comunicativi.',
    'etica':
        'Affronta questioni etiche legate alla comunicazione digitale, alla responsabilità tecnologica e all’uso consapevole degli strumenti informatici.',
    'tecnologie didattiche':
        'Analizza strumenti, ambienti e metodologie digitali applicati alla didattica, alla formazione e all’apprendimento.',
  };

  // Restituisce la descrizione più adatta all'esame.
  static String description(Exam exam) {
    final name = exam.name.toLowerCase();

    if (name.contains('logica') && name.contains('algebra')) {
      return 'Fornisce basi matematiche essenziali per l’informatica: logica formale, algebra, strutture discrete e geometria analitica.';
    }

    if (name.contains('probabilità') || name.contains('statistica')) {
      return 'Fornisce strumenti probabilistici e statistici utili per analisi dei dati, incertezza, distribuzioni e valutazione quantitativa.';
    }

    if (name.contains('ingegneria') && name.contains('software')) {
      return 'Approfondisce progettazione, architettura, ciclo di vita, qualità e manutenzione dei sistemi software.';
    }

    if (name.contains('iot') || name.contains('internet of things')) {
      return 'Studia sistemi embedded e dispositivi connessi, sensori, comunicazione, acquisizione dati e architetture Internet of Things.';
    }

    for (final item in _descriptions.entries) {
      if (name.contains(item.key)) return item.value;
    }

    return _fallbackDescription;
  }

  // Costruisce il link alla scheda ufficiale dell'esame.
  static Uri url(Exam exam) {
    final id = _courseIds[exam.name];

    if (id != null) {
      return Uri.parse('$teachingsUrl/$id');
    }

    // Se manca l'ID, crea un link di ricerca usando il nome.
    final query = Uri.encodeComponent(exam.name);
    return Uri.parse('$teachingsUrl?search=$query');
  }
}