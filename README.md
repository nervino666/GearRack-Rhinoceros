# GearRack per Rhinoceros

Ingranaggi e cremagliere **parametrici** per Rhinoceros, pronti per la stampa 3D: diritti, elicoidali
e a spina di pesce, corone interne, coppie coniche, riduttori planetari, viti senza fine,
differenziali e cremagliere. Profilo a **evolvente esatto**, foro albero tondo o a D, mozzi con
grani, sedi per cuscinetti, anteprima con barra di avanzamento.

Autore: Nervino666 · Licenza: [Apache 2.0](LICENSE) · Compatibile con **Rhino 8 e 9** per Windows.
Esiste anche la versione per SolidCraft: [GearRack-SolidCraft](https://github.com/Nervino666/GearRack-SolidCraft).

![Coppia di ingranaggi diritti (schema)](immagini/gearrack-diritto.png)

| Riduttore planetario | Cremagliera e pignone |
|---|---|
| ![Schema del riduttore planetario](immagini/gearrack-planetario.png) | ![Schema di cremagliera e pignone](immagini/gearrack-cremagliera.png) |

*Le figure di questa pagina sono schemi 2D disegnati con lo stesso profilo a evolvente del plug-in,
per mostrare cosa si ottiene in ogni scheda.*

---

## Installazione (con il file .bat)

### 1. Scarica

Apri la pagina **[Releases](../../releases)** e scarica il file `GearRack-<versione>.zip`
dell'ultima versione. Lo zip contiene:

| File | Cos'è |
|---|---|
| `GearRack-<versione>.yak` | Il pacchetto del plug-in. |
| `Installa_GearRack.bat` | Il programma che lo installa in Rhino. |

Estrai lo zip in una cartella qualsiasi: i due file devono restare **nella stessa cartella**.

### 2. Installa

1. **Salva il lavoro aperto in Rhino.** L'installazione chiude Rhino se è aperto, perché un
   plug-in non si può aggiornare mentre è in uso. Se ci sono file non salvati, Rhino chiede se
   salvarli.
2. **Esegui `Installa_GearRack.bat` come amministratore**: clic **con il tasto destro** sul file e
   scegli **Esegui come amministratore**. Un doppio clic normale può non bastare: senza i permessi
   di amministratore Windows non lascia chiudere un Rhino avviato come amministratore e può
   impedire di scrivere nelle cartelle di Rhino.
3. Se Windows mostra l'avviso "Windows ha protetto il PC", premi **Ulteriori informazioni ›
   Esegui comunque**. Il file è uno script di testo leggibile con il Blocco note.
4. Se sul computer ci sono più versioni di Rhino, il programma le elenca e chiede quale usare:
   scrivi il numero e premi Invio.
5. Alla fine compare **"GearRack installato correttamente"**. Il programma chiede se avviare Rhino
   per provarlo e poi chiude da solo la finestra dopo 10 secondi. Se qualcosa non va, la finestra
   resta aperta con il messaggio di errore.

Che cosa fa il file .bat:

- trova il pacchetto `.yak` più recente nella sua cartella;
- cerca tutte le installazioni di Rhino (registro di Windows e cartelle abituali);
- rimuove le versioni precedenti di GearRack e installa la nuova con **Yak**, il gestore dei
  pacchetti di Rhino;
- crea l'avviatore, il menu e la barra degli strumenti **GearRack**.

Se Rhino è installato in una cartella insolita e non viene trovato, avvia il file da un prompt dei
comandi **aperto come amministratore**, indicando la cartella `System` di Rhino:

```bat
Installa_GearRack.bat "D:\Programmi\Rhino 8\System"
```

### 3. Primo avvio

Apri Rhino. Sono disponibili:

- i comandi **`GearRack`** e **`Ingranaggio`** (scrivili nella riga di comando di Rhino);
- il menu e la barra degli strumenti **GearRack**.

### Aggiornamento online

GearRack ti **avvisa quando c'è una nuova versione**:

- **Controllo automatico:** una volta al giorno, all'avvio del comando, GearRack controlla se qui è
  stata pubblicata una versione più recente. Se c'è, compare un avviso "nuovo aggiornamento" che
  chiede se installarla. Senza connessione il controllo viene saltato in silenzio.
- **Controllo manuale:** il pulsante **Aggiorna** nella finestra di GearRack fa lo stesso controllo
  subito.

Se accetti, GearRack scarica il pacchetto `.yak` dell'ultima release, lo installa con Yak e riapre
la finestra con la nuova versione, senza chiudere Rhino. Il controllo legge solo la pagina pubblica
delle release di questo progetto (`api.github.com/repos/Nervino666/GearRack-Rhinoceros/releases/latest`) e non
invia dati personali.

Se l'aggiornamento online non riesce, scarica la nuova versione dalla pagina **Releases** e ripeti
l'installazione con il file `.bat` (sempre con il tasto destro › **Esegui come amministratore**): le
versioni precedenti vengono rimosse da sole.

### Disinstallare

In Rhino apri **Strumenti › Package Manager**, cerca *GearRack* e premi **Disinstalla**.

---

## Come si usa

Avvia il comando `GearRack`: si apre la finestra con una **scheda per ogni tipo di pezzo**. La
finestra resta aperta mentre lavori in Rhino.

1. Scegli la scheda del pezzo che ti serve.
2. Imposta modulo, numero di denti e le altre misure. Sotto il titolo di alcune sezioni compaiono
   i valori calcolati (diametro primitivo, esterno, di fondo, interasse...).
3. Premi **Anteprima**: il pezzo compare in blu sul layer *GearRack_Anteprima*, mentre una
   **barra di avanzamento con la percentuale** mostra a che punto è il calcolo. L'anteprima sparisce
   da sola alla chiusura della finestra. La percentuale è una stima, che migliora alla seconda
   anteprima della stessa scheda.
4. Cambia i valori e ripremi **Anteprima** finché il risultato va bene.
5. Premi **OK** per creare i pezzi veri, sul layer *GearRack_Oggetti*.
6. Esporta in **STL** o **3MF** per la stampa.

### Il pulsante R

Accanto a ogni campo c'è un pulsante **R**: **riporta il campo al valore che aveva all'apertura
della finestra**. Diventa **arancione** quando il valore è diverso da quello iniziale, così vedi a
colpo d'occhio cosa hai cambiato.

### Le schede

| Scheda | Cosa crea |
|---|---|
| **Diritto** | Ingranaggio a denti diritti; anche **a gradini** (una seconda ruota sopra la prima, in un solo pezzo) e con **ruota accoppiata** in presa (pezzo separato, interasse e fase calcolati). |
| **Elicoidale** | Elica singola o **doppia a V** (spina di pesce), destra o sinistra, con l'eventuale ruota accoppiata in presa. |
| **Interno** | Corona a dentatura interna (con fondello se indichi un foro) e il pignone coniugato in presa. |
| **Conico** | Coppia conica con qualsiasi angolo tra gli assi, anche a spirale o a spina di pesce; pignone e ruota con foro, mozzo e grani propri. |
| **Planetario** | Sole, pianeti, corona e portatreno con i perni, tutti in fase. I denti del sole seguono corona e pianeti: sole = corona − 2 × pianeta. |
| **Vite senza fine** | Vite (1-4 principi, destra o sinistra) e ruota elicoidale; albero integrato con foro motore a D. Mostra rapporto, velocità di uscita e continuità dell'ingranamento. |
| **Differenziale** | Planetari, satelliti, perno a croce, contenitore in due metà con flangia e viti, e corona d'ingresso con il suo pignone (denti diritti, elicoidali, a spina di pesce, conica, oppure puleggia per cinghia dentata). |
| **Cremagliera** | Cremagliera semplice o doppia, con uno o due pignoni in presa. |

| Elicoidale (singola, sinistra, doppia a V) | Corona interna e pignone |
|---|---|
| ![Eliche destra, sinistra e doppia a V](immagini/gearrack-elicoidale.png) | ![Corona interna con il pignone](immagini/gearrack-interno.png) |

| Coppia conica | Vite senza fine e ruota |
|---|---|
| ![Coppia conica in sezione](immagini/gearrack-conico.png) | ![Vite senza fine e ruota](immagini/gearrack-vite.png) |

![Differenziale a ingranaggi conici in sezione](immagini/gearrack-differenziale.png)

In ogni pezzo, dove ha senso, puoi avere:

- **foro albero** tondo oppure **a D** (albero motore spianato: il "piano" è la misura dal piano
  al lato opposto);
- **mozzo** sotto o sopra la fascia, con **grani** radiali a 90 gradi;
- **cuscinetto** radiale (684, 623, 624, 695, 625, 626, 608, 6000, 6001, 6200, 6201): sedi alle due
  facce e foro passante con battuta;
- **gioco** tra i denti;
- **cerchi primitivi** come curve di riferimento, sul layer *GearRack_Riferimenti*.

### Stampa 3D

In fondo alla finestra, valide per tutte le schede:

| Campo | Significato |
|---|---|
| Smusso | Smussa il contorno (denti, fori, mozzo) della faccia sul piano di stampa e di quella superiore, contro la "zampa d'elefante". 0 = nessuno smusso. |
| Fori + | Aggiunge questi mm al diametro di ogni foro (alberi, sedi dei cuscinetti, grani, viti), per compensare il restringimento della stampa. |

### Planetario: portatreno e distanziali

Nel gruppo **Portatreno** della scheda Planetario:

| Campo | Significato |
|---|---|
| Crea portatreno con perni | Un disco sopra gli ingranaggi, con un perno per ogni pianeta che scende nel foro del pianeta. |
| Distanziali sui perni | Aggiunge, per ogni perno, un **anello distanziale** che riempie la distanza tra la faccia dei pianeti e il disco. Sono pezzi separati (rondelle), infilati sul perno, e non toccano i denti. |
| Spessore | Spessore del disco, in mm. |
| Distanza dai denti | Spazio tra i pianeti e il disco. Senza distanziali resta vuoto, con i perni scoperti. |
| Gioco perni | Gioco tra perno e foro del pianeta. |
| Foro centrale | Foro nel disco; se il mozzo del sole è sopra, si allarga da solo per lasciarlo passare. |

### Avvisi e correzioni

Se qualcosa non può essere creato (cuscinetto che non entra, denti sotto il minimo, pianeti che si
toccano...) compare una finestra con i motivi e, dove possibile, i **parametri da correggere**:
li modifichi lì e premi **Applica e rifai l'anteprima**. I pezzi con un problema vengono colorati di
**rosso**.

---

## Licenza

Apache License 2.0: vedi [LICENSE](LICENSE). Puoi usare, copiare, modificare e ridistribuire
GearRack, anche per scopi commerciali, mantenendo l'avviso di copyright e la licenza e indicando le
modifiche fatte. Il programma è fornito "così com'è", senza garanzia: verifica sempre le quote prima
di produrre o stampare.
