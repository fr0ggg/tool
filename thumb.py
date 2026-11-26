#!/usr/bin/env python3
"""Genera thumbnail e icone Roblox con fal.ai (Nano Banana Pro).

Uso:
    python thumb.py "idea della scena" [--icon] [--res 2K] [--n 1] [--text "SCRITTA"]
"""

import argparse
import os
import sys
import urllib.request
from datetime import datetime
from pathlib import Path

BASE = Path(__file__).resolve().parent
REFS_DIR = BASE / "refs"
OUTPUT_DIR = BASE / "output"
STYLE_FILE = BASE / "style.md"
KEY_FILE = BASE / "fal_key.txt"

MODEL_TEXT = "fal-ai/nano-banana-pro"
MODEL_EDIT = "fal-ai/nano-banana-pro/edit"
MAX_REFS = 14
IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp"}
PRICE = {"1K": 0.15, "2K": 0.15, "4K": 0.30}  # dollari a immagine


class ErroreUtente(Exception):
    """Errore da mostrare all'utente senza traceback."""


def _res(v):
    v = v.upper()
    if v not in PRICE:
        raise ErroreUtente(f"Risoluzione '{v}' non valida: usa 1K, 2K oppure 4K.")
    return v


def _n(v):
    if v not in ("1", "2", "3", "4"):
        raise ErroreUtente(f"Numero di immagini '{v}' non valido: usa un numero da 1 a 4.")
    return int(v)


class Parser(argparse.ArgumentParser):
    def error(self, message):
        raise ErroreUtente(
            "Comando non valido.\n"
            'Uso: python thumb.py "idea della scena" [--icon] [--res 2K] [--n 1] '
            '[--text "SCRITTA"]\n'
            f"Dettaglio: {message}"
        )


def parse_args():
    p = Parser(
        description="Genera thumbnail e icone Roblox con fal.ai (Nano Banana Pro)."
    )
    p.add_argument("idea", help="idea della scena, tra virgolette")
    p.add_argument("--icon", action="store_true",
                   help="genera un'icona quadrata 1:1 invece della thumbnail 16:9")
    p.add_argument("--res", default="2K", type=_res,
                   help="risoluzione (default: 2K)")
    p.add_argument("--n", default=1, type=_n,
                   help="numero di immagini, da 1 a 4 (default: 1)")
    p.add_argument("--text", default="",
                   help="scritta da mettere nell'immagine, riprodotta esattamente")
    args = p.parse_args()
    args.idea = args.idea.strip()
    args.text = args.text.strip()
    if not args.idea:
        raise ErroreUtente("L'idea della scena è vuota. Esempio:\n"
                           '  python thumb.py "il mio avatar scappa da un tornado di lava"')
    return args


def load_key():
    key = os.environ.get("FAL_KEY", "").strip()
    if not key and KEY_FILE.is_file():
        key = KEY_FILE.read_text(encoding="utf-8-sig").strip()
    if not key:
        raise ErroreUtente(
            "API key di fal.ai non trovata.\n"
            f"Crea il file {KEY_FILE} con dentro solo la tua chiave,\n"
            "oppure imposta la variabile d'ambiente FAL_KEY.\n"
            "La chiave si crea su https://fal.ai/dashboard/keys"
        )
    os.environ["FAL_KEY"] = key


def load_style():
    if not STYLE_FILE.is_file():
        raise ErroreUtente(f"Manca il file di stile {STYLE_FILE}.")
    style = STYLE_FILE.read_text(encoding="utf-8-sig").strip()
    if not style:
        raise ErroreUtente(f"Il file di stile {STYLE_FILE} è vuoto.")
    return style


def find_refs():
    """Ritorna (avatar, stile): i file il cui nome inizia con 'avatar' sono il personaggio."""
    if not REFS_DIR.is_dir():
        return [], []
    files = sorted(
        (f for f in REFS_DIR.iterdir() if f.is_file() and f.suffix.lower() in IMAGE_EXTS),
        key=lambda f: f.name.lower(),
    )
    if len(files) > MAX_REFS:
        raise ErroreUtente(
            f"Nella cartella refs/ ci sono {len(files)} immagini, ma il modello ne accetta "
            f"al massimo {MAX_REFS}. Toglierne {len(files) - MAX_REFS}."
        )
    avatar = [f for f in files if f.name.lower().startswith("avatar")]
    stile = [f for f in files if f not in avatar]
    return avatar, stile


def _range(start, count):
    if count == 1:
        return f"Image {start}"
    return f"Images {start}-{start + count - 1}"


def build_prompt(idea, text, icon, n_avatar, n_stile):
    if icon:
        parts = [
            "FORMAT: Roblox game icon, square 1:1. One bold central subject, extremely "
            "simple composition that stays readable at tiny sizes."
        ]
    else:
        parts = [
            "FORMAT: Roblox game thumbnail, widescreen 16:9. Cinematic composition with "
            "the main subject large in the foreground."
        ]
    parts.append(f"SCENE: {idea}")
    if text:
        parts.append(
            f'TEXT: the image contains exactly this text, spelled exactly like this and '
            f'nothing else: "{text}". Render it as huge 3D cartoon lettering with a thick '
            f"outline and glow."
        )
    else:
        parts.append("TEXT: no text anywhere in the image.")
    if n_avatar or n_stile:
        ref = []
        if n_avatar:
            ref.append(
                f"{_range(1, n_avatar)}: the avatar. Reproduce this exact character "
                f"(face, hair, accessories, outfit, colors) as the main subject."
            )
        if n_stile:
            verb = "is a style reference" if n_stile == 1 else "are style references"
            ref.append(
                f"{_range(n_avatar + 1, n_stile)} {verb} only: match the rendering "
                f"quality and energy, but do not copy the composition, characters or "
                f"text. The composition must be new."
            )
        parts.append("REFERENCES: " + " ".join(ref))
    return "\n\n".join(parts)


def spiega_errore(exc):
    """Traduce gli errori di fal.ai / rete in un messaggio leggibile."""
    status = getattr(exc, "status_code", None)
    dettaglio = str(getattr(exc, "message", "") or exc).strip()
    if status in (401, 403):
        msg = ("fal.ai ha rifiutato la API key (o il saldo è esaurito). Controlla la chiave "
               "in fal_key.txt / FAL_KEY e il credito su https://fal.ai/dashboard/billing")
    elif status == 422:
        msg = ("fal.ai non ha accettato la richiesta: parametri non validi oppure contenuto "
               "bloccato dai filtri. Prova a riformulare l'idea.")
    elif status == 429:
        msg = "Troppe richieste a fal.ai. Aspetta un minuto e riprova."
    elif status and status >= 500:
        msg = "fal.ai ha un problema temporaneo. Riprova tra poco."
    elif status:
        msg = f"fal.ai ha risposto con l'errore {status}."
    elif type(exc).__name__ == "FalClientTimeoutError" or "Timeout" in type(exc).__name__:
        msg = "fal.ai non ha risposto in tempo. Riprova."
    else:
        msg = "Impossibile contattare fal.ai. Controlla la connessione a internet."
    return f"{msg}\nDettaglio: {dettaglio or type(exc).__name__}"


def main():
    args = parse_args()
    style = load_style()
    load_key()
    avatar, stile = find_refs()
    refs = avatar + stile

    try:
        import fal_client
        import httpx
    except ImportError:
        raise ErroreUtente(
            "Manca la libreria fal-client. Installala con:\n  pip install fal-client"
        )
    errori_fal = (fal_client.FalClientError, httpx.HTTPError, OSError)

    prompt = build_prompt(args.idea, args.text, args.icon, len(avatar), len(stile))
    model = MODEL_EDIT if refs else MODEL_TEXT
    aspect = "1:1" if args.icon else "16:9"
    costo = PRICE[args.res] * args.n

    print(f"Formato:    {'icona 1:1' if args.icon else 'thumbnail 16:9'}, {args.res}, "
          f"{args.n} immagin{'e' if args.n == 1 else 'i'}")
    if refs:
        print(f"Reference:  {len(avatar)} avatar, {len(stile)} di stile")
        if not avatar:
            print("            (nessun file inizia con 'avatar': tutte usate come stile)")
    else:
        print("Reference:  nessuna (refs/ è vuota)")
    print(f"Modello:    {model}")
    print(f"Costo stimato: ${costo:.2f}".replace(".", ","))

    image_urls = []
    for i, f in enumerate(refs, 1):
        print(f"Carico reference {i}/{len(refs)}: {f.name}")
        try:
            image_urls.append(fal_client.upload_file(f))
        except errori_fal as e:
            raise ErroreUtente(f"Caricamento di {f.name} fallito.\n{spiega_errore(e)}")

    arguments = {
        "prompt": prompt,
        "system_prompt": style,
        "aspect_ratio": aspect,
        "resolution": args.res,
        "num_images": args.n,
        "output_format": "png",
    }
    if image_urls:
        arguments["image_urls"] = image_urls

    print("Genero... (può volerci un minuto o due)")
    try:
        result = fal_client.subscribe(model, arguments=arguments)
    except errori_fal as e:
        raise ErroreUtente(f"Generazione fallita.\n{spiega_errore(e)}")

    images = (result or {}).get("images") or []
    if not images:
        raise ErroreUtente(
            "fal.ai non ha restituito nessuna immagine (probabilmente bloccata dai filtri). "
            "Prova a riformulare l'idea."
        )

    OUTPUT_DIR.mkdir(exist_ok=True)
    stamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    nome = f"{stamp}_{'icon' if args.icon else 'thumb'}"
    salvati = []
    for i, img in enumerate(images, 1):
        dest = OUTPUT_DIR / (f"{nome}.png" if len(images) == 1 else f"{nome}_{i}.png")
        try:
            req = urllib.request.Request(img["url"], headers={"User-Agent": "thumb.py"})
            with urllib.request.urlopen(req, timeout=120) as r:
                dest.write_bytes(r.read())
        except (OSError, KeyError) as e:
            raise ErroreUtente(
                f"Immagine generata ma download fallito: {e}\n"
                f"Puoi scaricarla a mano da: {img.get('url', '(url mancante)')}"
            )
        salvati.append(dest)

    txt = OUTPUT_DIR / f"{nome}.txt"
    txt.write_text(
        f"Idea: {args.idea}\n"
        f"Scritta: {args.text or '(nessuna)'}\n"
        f"Modello: {model}\n"
        f"Formato: {aspect}, {args.res}, {args.n} immagini\n"
        f"Reference: {', '.join(f.name for f in refs) or '(nessuna)'}\n"
        f"\n--- PROMPT ---\n{prompt}\n"
        f"\n--- SYSTEM PROMPT (style.md) ---\n{style}\n",
        encoding="utf-8",
    )

    print("Fatto! Salvato in:")
    for f in salvati:
        print(f"  {f}")
    print(f"  {txt}")


if __name__ == "__main__":
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass
    try:
        main()
    except ErroreUtente as e:
        print(f"\nERRORE: {e}", file=sys.stderr)
        sys.exit(1)
    except KeyboardInterrupt:
        print("\nInterrotto.", file=sys.stderr)
        sys.exit(130)
