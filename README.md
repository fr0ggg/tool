# thumb.py — thumbnail e icone Roblox con fal.ai

Tool privato da riga di comando. Usa Nano Banana Pro su fal.ai.

## Installazione (Windows)

1. Installa Python 3.10 o più recente da https://www.python.org/downloads/ spuntando **Add python.exe to PATH**.
2. Apri PowerShell nella cartella del tool e installa la libreria:
   ```
   pip install -r requirements.txt
   ```
3. Crea una API key su https://fal.ai/dashboard/keys e salvala in un file `fal_key.txt` in questa cartella (solo la chiave, nient'altro). In alternativa imposta la variabile `FAL_KEY`.
4. Metti le immagini di reference in `refs/` (png, jpg, webp, massimo 14):
   - i file il cui nome inizia con `avatar` (es. `avatar.png`, `avatar_fronte.png`) sono il personaggio da riprodurre;
   - tutti gli altri sono solo guida di stile.

## Uso

```
python thumb.py "idea della scena" [--icon] [--res 2K] [--n 1] [--text "SCRITTA"]
```

- `--icon` icona quadrata 1:1 (senza: thumbnail 16:9)
- `--res` `1K`, `2K` (default) o `4K`
- `--n` numero di immagini, da 1 a 4
- `--text` scritta da riprodurre esattamente

Esempio:

```
python thumb.py "il mio avatar scappa da un tornado di lava" --text "SCAPPA!"
```

I PNG finiscono in `output/` con data e ora nel nome, con accanto un `.txt` che contiene il prompt usato.

Costo: $0,15 a immagine, $0,30 in 4K (stampato prima di generare).

Lo stile è nel file `style.md`: modificalo liberamente per cambiare il look.
