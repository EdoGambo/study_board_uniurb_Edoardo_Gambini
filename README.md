# StudyBoard UniUrb

**Studente:** Edoardo Gambini  
**Matricola:** 345266  
**Corso:** Programmazione di Dispositivi Mobili e Interfacce Utente  
**Titolo progetto:** StudyBoard UniUrb  

## Descrizione del progetto

StudyBoard UniUrb è un'app Flutter pensata per aiutare uno studente universitario a organizzare il proprio percorso di studio. L'app permette di creare un profilo locale con accesso tramite PIN, selezionare curriculum ed esami opzionali, monitorare esami, CFU, media e avanzamento complessivo, e generare un calendario settimanale di studio tramite un planner basato su sessione target, esami mancanti e ore disponibili.

L'app è pensata come strumento personale di supporto allo studio e non sostituisce il libretto universitario ufficiale.

## Funzionalità principali

- Registrazione e accesso tramite profilo locale protetto da PIN.
- Salvataggio locale dei dati con Hive.
- PIN salvato come hash e non in chiaro.
- Selezione del curriculum e degli esami opzionali.
- Visualizzazione degli esami divisi per anno.
- Dettaglio esame con descrizione, stato, voto, data e link alla scheda UniUrb.
- Dashboard con CFU superati, CFU mancanti, esami superati, media pesata e avanzamento.
- Modifica di anno e semestre corrente dalle impostazioni.
- Planner per stimare il carico di studio e generare un calendario settimanale.
- Calendario di studio salvato localmente.

## User experience

All'avvio l'utente può registrare un nuovo profilo oppure accedere con un profilo già salvato. Durante la registrazione vengono richiesti nome, PIN, anno, semestre, curriculum ed esami opzionali.

Dopo l'accesso, l'app presenta una barra di navigazione inferiore con cinque sezioni:

1. **Dashboard**  
   Mostra una sintesi del percorso universitario: CFU superati, CFU mancanti, media, numero di esami superati e avanzamento complessivo.

2. **Esami**  
   Permette di consultare gli esami divisi per anno. Selezionando un esame si apre una scheda con descrizione, link UniUrb, stato, voto e data di superamento.

3. **Planner**  
   Permette di scegliere sessione target, esami da preparare, ore settimanali disponibili e periodi di studio. L'app valuta il carico e propone una distribuzione delle ore.

4. **Calendario**  
   Mostra il calendario settimanale generato dal planner.

5. **Impostazioni**  
   Permette di visualizzare il profilo, modificare anno e semestre corrente ed effettuare il logout.

## Screenshot

Registrazione

![Registrazione](screenshots/register.png)

Dashboard

![Dashboard](screenshots/dashboard.png)

Esami

![Esami](screenshots/exams.png)

Planner

![Planner configurazione](screenshots/planner_setup.png)

![Planner riepilogo](screenshots/planner_summary.png)

Calendario

![Calendario](screenshots/calendar.png)

### Impostazioni

![Impostazioni](screenshots/setting.png)

## Tecnologie utilizzate

Il progetto è stato sviluppato con **Flutter** e **Dart**, usando componenti **Material 3** per l'interfaccia.

Package utilizzati:

- **hive** e **hive_flutter**: usati per salvare localmente profili, esami, stato degli esami, voti, date e calendario.
- **crypto**: usato per calcolare l'hash del PIN, evitando di salvarlo in chiaro.
- **url_launcher**: usato per aprire nel browser le schede degli insegnamenti UniUrb.
- **cupertino_icons**: incluso per il supporto alle icone Cupertino.

## Scelte implementative

Il codice è organizzato separando interfaccia, dati, modelli e logica applicativa.

```text
lib/
├── core/
│   ├── app_colors.dart
│   ├── app_links.dart
│   └── app_theme.dart
├── data/
│   └── repo.dart
├── domain/
│   ├── exam_details.dart
│   ├── models.dart
│   ├── plan_factory.dart
│   └── planner_service.dart
├── features/
│   ├── auth/
│   ├── calendar/
│   ├── dashboard/
│   ├── exams/
│   ├── planner/
│   ├── settings/
│   └── shell/
├── shared/
│   └── widgets.dart
├── main.dart
└── study_board_app.dart
```

Le responsabilità principali sono:

- **core**: tema, colori e link globali.
- **data**: repository per la persistenza locale tramite Hive.
- **domain**: modelli dati, dettagli degli esami e logica del planner.
- **features**: schermate principali dell'app.
- **shared**: widget grafici riutilizzabili.

La persistenza è centralizzata nella classe `Repo`, che gestisce creazione profilo, login, salvataggio dati, profilo corrente e logout. I dati sono salvati localmente sul dispositivo tramite Hive.

La logica del planner è separata dalla UI in `planner_service.dart`. Il planner filtra gli esami mancanti, considera anno e semestre corrente, assegna priorità agli esami coerenti con la sessione target, valuta il carico di studio e genera slot settimanali con attività diverse.

## Responsive design

Le schermate principali sono state adattate per funzionare sia su layout larghi sia su finestre più strette. Sono stati usati `ListView`, `LayoutBuilder`, `Wrap`, card responsive e layout scrollabili per evitare overflow e mantenere l'interfaccia leggibile.

## Problemi risolti durante lo sviluppo

Durante lo sviluppo sono stati risolti alcuni problemi legati alla persistenza dei dati su Flutter Web. L'avvio dell'app su porte diverse generava origini browser differenti e quindi archivi Hive separati. Il problema è stato risolto avviando l'app su una porta fissa.

Sono stati inoltre corretti alcuni overflow grafici introducendo layout scrollabili e componenti responsive basati su `LayoutBuilder`, `Wrap` e `ListView`. La logica del planner è stata separata dall'interfaccia per rendere il codice più ordinato e facilmente verificabile.

## Avvio del progetto

Dopo aver scaricato il progetto da GitHub ed estratto l'archivio ZIP, aprire con Visual Studio Code la cartella principale del progetto, cioè quella contenente il file `pubspec.yaml`.

Se necessario, posizionarsi nella cartella del progetto:

```bash
cd study_board_uniurb_Edoardo_Gambini-main
```

Per pulire eventuali file temporanei e installare tutte le dipendenze del progetto:

```bash
flutter clean
flutter pub get
```

Per verificare l'assenza di errori nel codice:

```bash
flutter analyze
```

Per eseguire i test automatici presenti nel progetto:

```bash
flutter test
```

Per avviare l'app su Chrome:

```bash
flutter run -d chrome --web-port 8080
```

L'utilizzo della porta `8080` mantiene costante l'origine del browser, evitando la creazione di archivi Hive differenti durante lo sviluppo.

Per avviare l'app su un dispositivo o emulatore Android:

```bash
flutter run
```

## Piattaforme

Il progetto è stato sviluppato e testato principalmente su **Web tramite Google Chrome**. Sono presenti anche i progetti host generati da Flutter per Android, iOS, Windows, Linux e macOS, ma queste piattaforme non sono state oggetto del test principale.