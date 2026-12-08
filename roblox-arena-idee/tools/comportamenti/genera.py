#!/usr/bin/env python3
"""Genera src/ArenaIdee/Shared/Comportamenti/*.luau: un comportamento unico per OGNI voce dell'archivio.

Uso:  python3 tools/comportamenti/genera.py [--check]

Da dove viene il comportamento di una voce (in ordine):
  1. tools/comportamenti/mano.txt      righe scritte a mano per id (vincono su tutto)
  2. tools/comportamenti/concetti.txt  concetti per parola chiave (rana, drago, distributore, ...)
  3. regole per comportamento (k) + ricetta del modello + elemento, con varianti scelte dall'id
Poi: l'elemento della voce (fx) colora e "infuoca" le azioni, e un controllo finale rende ogni
voce diversa da tutte le altre (movimento + azioni + parametri chiave): se due coincidono, la
seconda riceve una variante (azione in piu' dal suo gruppo, aspetto, movimento compatibile).

Formato delle righe (concetti e mano), campi separati da " ; ":
  chiave ; movimento ; azioni ; TITOLO ; etichette ; suono ; passive
  chiave   concetti: parole (regex) separate da |, cercate nei nomi it/en, nell'id e nella variante
           mano: l'id esatto
  azioni   "nome k=v k=v | nome k=v"  (vedi Server/Behaviors.luau, ACT)
  passive  come le azioni (trail, aura, dodge, tough, fast, death)
  un campo vuoto o "-" = scegli tu (regole)
"""
import hashlib
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ARCH = os.path.join(ROOT, "src", "ArenaIdee", "Shared", "Archivio", "Oggetti")
OUT = os.path.join(ROOT, "src", "ArenaIdee", "Shared", "Comportamenti")
HERE = os.path.dirname(os.path.abspath(__file__))
TSV = os.path.join(ROOT, "tools", "studio", "modelli-da-cercare.tsv")
MAXCHARS = 140000

# ------------------------------------------------------------------ archivio
FIELD = re.compile(r'(\w+)\s*=\s*("(?:[^"\\]|\\.)*"|\{[^{}]*\}|[-\d.]+|true|false)')


def parse_entry(line):
    m = re.search(r'\{\s*id\s*=', line)
    if not m:
        return None
    body = line[m.start() + 1:]
    e = {}
    for k, v in FIELD.findall(body):
        if k in e:
            continue
        if v.startswith('"'):
            e[k] = v[1:-1]
        elif v.startswith("{"):
            e[k] = v
        elif v in ("true", "false"):
            e[k] = v == "true"
        else:
            try:
                e[k] = float(v)
            except ValueError:
                pass
    return e if "id" in e else None


def load_archive():
    out = []
    for f in sorted(os.listdir(ARCH)):
        if not f.endswith(".luau"):
            continue
        txt = open(os.path.join(ARCH, f), encoding="utf-8").read()
        cat = re.search(r'cat\s*=\s*"([^"]*)"', txt).group(1)
        for line in txt.splitlines():
            if re.match(r'\s*\{\s*id\s*=', line):
                e = parse_entry(line)
                if e:
                    e["cat"] = cat
                    e["file"] = f
                    out.append(e)
    return out


def load_priority():
    pri = {}
    if os.path.exists(TSV):
        for i, line in enumerate(open(TSV, encoding="utf-8")):
            if i == 0:
                continue
            p = line.rstrip("\n").split("\t")
            if len(p) > 2:
                pri[p[1]] = int(p[0]) if p[0].isdigit() else 9
    return pri


# ------------------------------------------------------------------ righe DSL
def parse_val(v):
    if v in ("true", "false"):
        return v == "true"
    try:
        if re.fullmatch(r"-?\d+", v):
            return int(v)
        return float(v)
    except ValueError:
        return v


def parse_actions(s):
    acts = []
    if not s or s.strip() in ("", "-"):
        return None
    for chunk in s.split("|"):
        toks = chunk.split()
        if not toks:
            continue
        a = [toks[0], {}]
        for t in toks[1:]:
            if "=" in t:
                k, v = t.split("=", 1)
                # testi e colori restano testo ("01" non deve diventare 1, "000000" non deve diventare 0)
                a[1][k] = v if (k in ("tx", "c", "c2", "mode", "on", "an", "cs", "ws", "s") or (k == "k" and a[0] == "show")) else parse_val(v)
        acts.append(a)
    return acts


def parse_line(line):
    line = line.split("#", 1)[0].rstrip() if not line.lstrip().startswith("#") else ""
    if not line.strip():
        return None
    parts = [p.strip() for p in line.split(" ; ")]
    while len(parts) < 8:
        parts.append("")
    key, mv, acts, title, tags, snd, pas, voice = parts[:8]
    d = {"key": key}
    if mv and mv != "-":
        d["mv"] = mv
    a = parse_actions(acts)
    if a:
        d["a"] = a
    if title and title != "-":
        d["t"] = title
    if tags and tags != "-":
        d["g"] = tags
    if voice and voice != "-":
        d["vo"] = voice  # voce: "slap@1.9" o a strati "pop@1.4+ding@2"
    if snd and "+" in snd:
        d["s"] = snd  # suono a strati, ogni strato con la sua intonazione
    elif snd and snd != "-":
        sp = snd.split("@")
        d["s"] = sp[0]
        if len(sp) > 1:
            d["sp"] = float(sp[1])
    p = parse_actions(pas)
    if p:
        d["p"] = p
    return d


def load_lines(name):
    path = os.path.join(HERE, name)
    out = []
    if not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8"):
        d = parse_line(line)
        if d:
            out.append(d)
    return out


# ------------------------------------------------------------------ utilita'
def h(s, n=1 << 30):
    return int(hashlib.md5(s.encode()).hexdigest()[:8], 16) % n


def pick(seq, key, salt=""):
    return seq[h(key + salt) % len(seq)]


def names(e):
    n = e.get("n", "")
    it, _, en = n.partition("|")
    its = [x.strip() for x in it.split(",") if x.strip()]
    ens = [x.strip() for x in en.split(",") if x.strip()]
    return its, ens


def recipe(e):
    m = e.get("m", "")
    r, _, v = m.partition(":")
    return r, v


def fxs(e):
    return set(x.strip() for x in e.get("fx", "").split(",") if x.strip())


def xparams(e):
    x = e.get("x", "")
    out = {}
    if isinstance(x, str):
        for k, v in re.findall(r'(\w+)\s*=\s*("[^"]*"|[-\d.]+|true|false)', x):
            out[k] = v.strip('"')
    return out


# ------------------------------------------------------------------ elementi e colori
ELEMS = ["fire", "ice", "poison", "shock", "water", "dark", "holy", "love", "sound", "wind", "earth", "gold", "gravity", "sleep", "confuse", "sticky", "drain"]
ELEM_COLOR = {
    "fire": "ff7a1e", "ice": "9fe1ff", "poison": "7ee83c", "shock": "fff05a", "water": "4aa0ff",
    "dark": "7a2aaa", "holy": "fff3c0", "love": "ff78be", "sound": "c8aaff", "wind": "dcf4ff",
    "earth": "8c6946", "gold": "ffcd32", "gravity": "5a3cc8", "sleep": "b4a0ff", "confuse": "e678ff",
    "sticky": "f0aa3c", "drain": "c81428",
}
ELEM_ZONE = {"fire": "fire", "ice": "ice", "poison": "poison", "shock": "shock", "water": "water", "dark": "dark",
             "holy": "holy", "love": "love", "sound": "sound", "wind": "wind", "earth": "mud", "gold": "coin",
             "gravity": "gravity", "sleep": "sleep", "confuse": "confuse", "sticky": "sticky"}
ELEM_WORDS = {
    "fire": r"fire|flame|lava|magma|inferno|blaze|burn|hot|chili|pepper|torch|ember|volcan|phoenix|fuoco|fiamm|lava|infuocat",
    "ice": r"ice|frost|snow|frozen|freez|cold|glacier|icicle|penguin|polar|ghiaccio|neve|gelo|gelat",
    "poison": r"poison|toxic|venom|acid|slime|skunk|sewer|radioactive|veleno|tossic|acido",
    "shock": r"electric|lightning|thunder|zap|volt|battery|spark|tesla|plasma|fulmine|elettric|scossa",
    "water": r"water|wave|ocean|rain|splash|aqua|tsunami|river|acqua|onda|pioggia",
    "dark": r"dark|shadow|night|void|curse|demon|evil|vampire|ombra|oscur|buio|demon",
    "holy": r"holy|angel|divine|halo|saint|heaven|light|blessed|sacro|angel|divin",
    "love": r"love|heart|cupid|kiss|romance|cute|amore|cuore|bacio",
    "sound": r"sound|loud|music|song|sing|scream|siren|speaker|drum|suono|music|urlo",
    "wind": r"wind|air|tornado|hurricane|storm|breeze|feather|fan|vento|uragano|ventil",
    "earth": r"earth|rock|stone|mountain|dirt|mud|sand|quake|terra|roccia|pietra|fango|sabbia",
    "gold": r"gold|money|coin|treasure|cash|rich|jackpot|oro|soldi|moneta|tesoro",
}


def element(e, text):
    f = fxs(e)
    for el in ELEMS:
        if el in f:
            return el
    for el, pat in ELEM_WORDS.items():
        if re.search(r"\b(" + pat + r")", text):
            return el
    return None


# ------------------------------------------------------------------ etichette per le combo
TAG_WORDS = [
    ("wood", r"wood|wooden|tree|log|plank|chair|table|door|cabinet|bed|crate|barrel|ladder|fence|cabin|boat|raft|branch|stick|broom|pencil|paper|book|legno|albero|tavol|sedia|porta|scopa|libro|carta|matita|bush|cespuglio|hay|paglia|straw|basket|cesto"),
    ("metal", r"metal|iron|steel|robot|car|truck|train|tank|sword|knife|axe|hammer|pan|pot|can|key|coin|anvil|chain|nail|screw|magnet|armor|armour|helmet|shield|gun|pistol|rifle|cannon|bell|spoon|fork|wrench|ferro|acciaio|metallo|lattina|chiave|martello|spada|pentola|padella|catena|chiodo|robot|macchina|auto"),
    ("electric", r"robot|computer|phone|tv|television|laptop|lamp|battery|tesla|drone|console|tablet|server|microwave|fridge|toaster|radio|speaker|lightning|electric|fulmine|elettric|telefono|lampada"),
    ("water", r"water|fish|shark|whale|dolphin|octopus|wave|rain|ocean|sea|river|bubble|squid|crab|jellyfish|aqua|acqua|pesce|squalo|balena|delfino|polpo|onda|pioggia|mare|bolla|granchio|medusa"),
    ("plant", r"tree|flower|plant|grass|bush|leaf|vine|cactus|rose|mushroom|seed|albero|fiore|pianta|erba|foglia|fungo|seme|cactus|rosa"),
    ("food", r"food|apple|banana|pizza|cake|bread|cheese|burger|candy|cookie|donut|egg|meat|fruit|soup|ice cream|chocolate|pasta|sushi|taco|cibo|mela|torta|pane|formaggio|caramell|biscott|uovo|carne|frutta|zuppa|gelato|cioccolat|panino"),
    ("sweet", r"cake|candy|cookie|donut|chocolate|honey|sugar|lollipop|cupcake|ice cream|pie|torta|caramell|biscott|ciambella|cioccolat|miele|zucchero|lecca|gelato"),
    ("cheese", r"cheese|formaggio|mozzarella|parmesan"),
    ("egg", r"\begg|\buov[oa]|\buova\b"),
    ("coin", r"coin|money|cash|gold|treasure|jackpot|piggy|wallet|moneta|soldi|oro|tesoro|salvadanaio|portafoglio"),
    ("animal", r"__animal__"),
    ("cat", r"\bcat\b|kitten|kitty|gatt|micio|tiger|lion|leopard|panther|cheetah|lynx|tigre|leone|leopardo|pantera|ghepardo"),
    ("mouse", r"\bmouse\b|\bmice\b|\brat\b|topo|ratto|cheese"),
    ("dog", r"\bdog\b|puppy|wolf|hound|husky|fox|cane|cucciol|lupo|volpe"),
    ("bird", r"bird|chicken|duck|eagle|owl|parrot|penguin|pigeon|crow|hen|uccell|gallin|anatra|aquila|gufo|pappagall|pinguin|piccion|corvo"),
    ("bug", r"bug|insect|bee|ant|spider|fly|mosquito|beetle|butterfly|wasp|worm|insett|ape|formica|ragno|mosca|zanzara|scarab|farfall|vespa|verme"),
    ("monster", r"monster|zombie|skeleton|ghost|vampire|werewolf|demon|goblin|troll|ogre|mummy|witch|mostro|zombi|scheletr|fantasma|vampir|lupo mannaro|demon|strega|mummia|orco"),
    ("undead", r"zombie|skeleton|ghost|vampire|mummy|lich|grave|zombi|scheletr|fantasma|vampir|mummia|tomba"),
    ("dragon", r"dragon|drake|wyvern|drago|draghetto|viverna"),
    ("magnet", r"magnet|calamita|magnete"),
    ("vending", r"vending|distributore"),
    ("ball", r"\bball\b|balloon|football|soccer|basketball|baseball|bowling|palla|pallone|palloncino"),
    ("music", r"music|guitar|drum|piano|violin|trumpet|flute|sax|speaker|microphone|song|music|chitarra|tamburo|batteria|violino|tromba|flauto|microfono|canzone"),
    ("glass", r"glass|mirror|window|bottle|vetro|specchio|finestra|bottiglia|bicchiere"),
    ("paper", r"paper|book|card|letter|newspaper|map|carta|libro|lettera|giornale|mappa"),
    ("light", r"lamp|light|torch|candle|sun|star|bulb|lantern|flashlight|lampada|luce|torcia|candela|sole|stella|lanterna"),
    ("vehicle", r"__vehicle__"),
    ("robot", r"robot|android|cyborg|mech|droid|automa"),
    ("ghost", r"ghost|spirit|phantom|spectre|fantasma|spirito|spettro"),
    ("cold", r"ice|snow|frost|frozen|fridge|freezer|penguin|polar|ghiaccio|neve|gelo|frigo"),
    ("hot", r"fire|lava|sun|volcano|oven|stove|chili|pepper|fuoco|lava|sole|vulcano|forno|peperoncino"),
    ("baby", r"baby|cub|puppy|kitten|chick|small|tiny|mini|piccol|cucciol|pulcin|bebe|neonat"),
    ("king", r"king|queen|prince|princess|crown|throne|royal|emperor|re\b|regina|principe|principessa|corona|trono|imperatore"),
    ("knight", r"knight|soldier|warrior|samurai|viking|gladiator|cavaliere|soldato|guerriero|samurai|vichingo|gladiatore"),
    ("ninja", r"ninja|assassin|thief|shinobi|ladro|assassino"),
    ("pirate", r"pirate|treasure|parrot|ship|pirata|tesoro|nave"),
    ("wizard", r"wizard|mage|witch|sorcerer|warlock|mago|strega|stregone"),
    ("bomb", r"bomb|dynamite|tnt|grenade|mine|bomba|dinamite|granata|mina"),
    ("toilet", r"toilet|wc|water closet|gabinetto|water\b"),
    ("rock", r"rock|stone|boulder|pebble|roccia|pietra|sasso|macigno"),
    ("seed", r"seed|seme|semi"),
    ("milk", r"milk|latte"),
    ("cookie", r"cookie|biscott"),
    ("santa", r"santa|babbo natale|christmas|natale|gift|present|regalo"),
    ("moon", r"moon|luna"),
    ("sun", r"\bsun\b|sole"),
    ("star", r"\bstar\b|stella"),
    ("balloon", r"balloon|palloncino"),
    ("pin", r"needle|pin|cactus|thorn|ago|spillo|spina"),
    ("rain", r"rain|cloud|storm|pioggia|nuvola|temporale"),
    ("seedling", r"sprout|germoglio"),
    ("honey", r"honey|miele|beehive|alveare"),
    ("bee", r"\bbee\b|bees|ape\b|api\b|vespa|wasp"),
    ("bear", r"\bbear\b|orso"),
    ("spider", r"spider|ragno|tarantula"),
    ("snake", r"snake|serpent|cobra|python|viper|serpente|cobra|pitone|vipera"),
    ("frog", r"frog|toad|rana|rospo"),
    ("fly", r"\bfly\b|mosca|flies"),
    ("carrot", r"carrot|carota"),
    ("rabbit", r"rabbit|bunny|coniglio"),
    ("bone", r"\bbone|osso|ossa"),
    ("banana", r"banana"),
    ("monkey", r"monkey|ape\b|gorilla|chimp|scimmi"),
    ("shark", r"shark|squalo"),
    ("cow", r"\bcow\b|mucca|vacca"),
    ("grass", r"grass|erba|prato|lawn"),
    ("sheep", r"sheep|pecora"),
    ("wolf", r"wolf|lupo"),
    ("hammer", r"hammer|martello"),
    ("nail", r"\bnail|chiodo"),
    ("ink", r"ink|inchiostro|octopus|squid|polpo|calamaro"),
    ("knife", r"knife|coltello"),
    ("pumpkin", r"pumpkin|zucca"),
    ("witchbroom", r"broom|scopa"),
    ("mirror", r"mirror|specchio"),
    ("candle", r"candle|candela"),
    ("cake", r"cake|torta"),
    ("phone", r"phone|telefono|smartphone"),
    ("wifi", r"wifi|router|internet|signal|segnale"),
    ("sword", r"sword|katana|spada|blade|lama"),
    ("shield", r"shield|scudo"),
    ("lightning", r"lightning|thunder|fulmine|tuono"),
    ("tornado", r"tornado|hurricane|twister|uragano"),
    ("volcano", r"volcano|vulcano"),
    ("cloud", r"cloud|nuvola|nube"),
    ("sand", r"sand|desert|sabbia|deserto"),
    ("oil", r"oil|petrol|gasoline|olio|petrolio|benzina"),
    ("soap", r"soap|sapone|bubble|bolla|shampoo"),
    ("vacuum", r"vacuum|aspirapolvere"),
    ("fan", r"\bfan\b|ventilatore"),
    ("umbrella", r"umbrella|ombrello"),
    ("plunger", r"plunger|sturalavandini"),
]
ANIMAL_RECIPES = {"quad", "bird", "bug", "fish", "sea", "snake", "reptile", "dino", "beast", "dragon"}
VEHICLE_RECIPES = {"car", "truck", "train", "tank", "bike", "boat", "aircraft"}


def tags_for(e, text, el):
    r, v = recipe(e)
    tags = []
    for tag, pat in TAG_WORDS:
        if pat == "__animal__":
            if r in ANIMAL_RECIPES:
                tags.append(tag)
            continue
        if pat == "__vehicle__":
            if r in VEHICLE_RECIPES or e.get("k") == "mount":
                tags.append(tag)
            continue
        if re.search(r"\b(" + pat + r")", text):
            tags.append(tag)
    if el:
        tags.append(el)
    return tags


# ------------------------------------------------------------------ movimento
MV_BY_RECIPE = {
    "quad": ["gallop", "march", "pounce", "stomp", "strut"], "biped": ["march", "strut", "dance", "stomp", "creep"],
    "bird": ["flap", "glide", "peck", "strut"], "bug": ["scuttle", "crawl", "flap", "zigzag"], "fish": ["swim"],
    "sea": ["swim", "crawl", "drift"], "snake": ["slither"], "reptile": ["crawl", "slither", "creep"], "dino": ["stomp"],
    "dragon": ["flap", "glide"], "golem": ["stomp"], "giant": ["stomp"], "mech": ["stomp", "march", "jitter"],
    "robot": ["march", "jitter"], "monster": ["stomp", "creep"], "beast": ["stomp", "pounce"], "hero": ["hover", "strut"],
    "blob": ["bounce", "boil", "pulse"], "slime_puddle": ["boil", "pulse", "sink"], "ghost": ["drift", "levitate"],
    "car": ["roll"], "truck": ["roll"], "bike": ["roll"], "tank": ["roll"], "train": ["roll"], "boat": ["rock"],
    "aircraft": ["glide"], "orb": ["float", "orbit", "pulse", "levitate"], "gem": ["twirl", "float"],
    "crystal_cluster": ["pulse", "vibrate"], "planet": ["orbit", "float"], "symbol": ["pulse", "twirl", "float", "levitate"],
    "portal": ["spin", "pulse"], "cloud": ["drift"], "flame": ["boil", "pulse"], "torch": ["sway"], "candle": ["sway"],
    "plant": ["sway"], "tree": ["sway"], "bush": ["sway"], "mushroom": ["bounce", "sway"], "food_dish": ["wobble", "tilt"],
    "food_round": ["bounce", "wobble", "tumble"], "food_long": ["wobble", "rock"], "drink": ["wobble", "shake"],
    "container": ["shake", "hop", "wobble"], "box": ["hop", "shake"], "chest": ["hop", "shake"], "barrel": ["tumble", "rock"],
    "can": ["hop", "shake"], "bottle": ["wobble", "spin"], "appliance": ["vibrate", "jitter", "shake"],
    "tech": ["jitter", "vibrate", "hover"], "gadget": ["jitter", "hover", "twirl"], "screen": ["jitter", "tilt"],
    "toy": ["bounce", "dance", "hop"], "ball": ["bounce", "tumble"], "sports": ["bounce", "spin"], "tire": ["tumble", "bounce"],
    "instrument": ["dance", "sway"], "music": ["dance", "pulse"], "bell": ["rock", "sway"], "clothes": ["float", "dance", "twirl"],
    "shoe": ["hop", "march"], "hat": ["twirl", "hop"], "glove": ["float", "hover"], "hair": ["sway", "float"],
    "structure": ["vibrate", "bob"], "building": ["vibrate", "bob"], "house": ["bob", "vibrate"], "castle": ["bob"],
    "tower": ["sway", "bob"], "street": ["bob"], "terrain": ["sink", "bob"], "paper": ["glide", "flip"], "book": ["flip", "float"],
    "art": ["float", "tilt"], "sign_held": ["sway", "tilt"], "chair": ["rock", "hop", "waddle"], "table": ["hop", "waddle"],
    "sofa": ["waddle", "rock"], "bed": ["rock", "hop"], "cabinet": ["waddle", "hop"], "door": ["rock", "tilt"],
    "toilet": ["hop", "waddle"], "clock": ["tilt", "twirl"], "bomb": ["shake"], "magnet": ["hover"], "umbrella": ["float"],
    "rock": ["tumble", "roll"], "boulder": ["tumble", "roll"], "stone": ["tumble"], "coin": ["spin"], "key": ["twirl"],
    "crown": ["levitate"], "bone": ["tumble"], "wand": ["levitate"], "staff": ["levitate"], "trap_obj": ["crawl"],
    "hook": ["sway"], "whip": ["sway"], "rod": ["sway"], "medical": ["pulse"], "weight": ["stomp"], "lamp": ["sway"],
    "liquid": ["boil"], "grave": ["sink"], "tiny": ["hop"], "tool": ["twirl", "spin"], "weapon": ["twirl"], "jetpack": ["hover"],
}
WEAPON_RECIPES = {"sword", "katana", "greatsword", "energysword", "dagger", "axe", "mace", "club", "hammer", "spear", "scythe",
                  "nunchaku", "shuriken", "boomerang", "bow", "slingshot", "pistol", "rifle", "minigun", "blaster", "launcher",
                  "flamethrower", "chainsaw", "watergun", "missile"}
for r in WEAPON_RECIPES:
    MV_BY_RECIPE.setdefault(r, ["twirl", "spin", "levitate"])


def motion_for(e, key):
    r, v = recipe(e)
    pool = MV_BY_RECIPE.get(r, ["bob", "wobble", "hop", "float", "tilt"])
    vv = v or ""
    if re.search(r"frog|toad|rabbit|bunny|kangaroo|grasshopper|cricket|flea", vv):
        return "hop"
    if re.search(r"horse|deer|zebra|unicorn|pony|camel|giraffe", vv):
        return "gallop"
    if re.search(r"cat|tiger|lion|leopard|panther|fox|lynx|cheetah", vv):
        return "pounce"
    if re.search(r"elephant|rhino|hippo|bear|bull|gorilla|ox|mammoth|bison", vv):
        return "stomp"
    if re.search(r"penguin|duck|goose", vv):
        return "waddle"
    if re.search(r"chicken|hen|turkey|pigeon", vv):
        return "peck"
    if re.search(r"crab|spider|scorpion|lobster|ant|beetle|cockroach", vv):
        return "scuttle"
    if re.search(r"bee|butterfly|fly|moth|wasp|mosquito|dragonfly|bat|firefly", vv):
        return "flap"
    if re.search(r"ghost|spirit|wisp", vv):
        return "drift"
    if re.search(r"snail|slug|worm|caterpillar", vv):
        return "crawl"
    if re.search(r"jelly|slime", vv):
        return "bounce"
    if re.search(r"ninja|thief|spy|assassin", vv):
        return "creep"
    if re.search(r"dancer|disco|pop|idol|clown", vv):
        return "dance"
    return pick(pool, key, "mv")


# ------------------------------------------------------------------ azioni per comportamento
LOOK_BY_ELEM = {"fire": "flame", "ice": "ice", "poison": "goo", "shock": "bolt", "water": "water", "dark": "ball", "holy": "star",
                "love": "star", "sound": "note", "wind": "bubble", "earth": "ball", "gold": "coin", "sleep": "bubble",
                "sticky": "goo", "confuse": "star", "gravity": "ball", "drain": "ball"}
STATUS_BY_ELEM = {"ice": "freeze", "shock": "stun", "poison": None, "sleep": "sleep", "love": "charm", "confuse": "confuse",
                  "sticky": "glue", "dark": "blind", "sound": "stun", "wind": "lift", "earth": "slow", "water": "slow"}

# gruppi di azioni per comportamento: (azione, parametri)  — da qui escono le varianti
POOL = {
    "summon": [("leap", {"d": 10, "r": 6}), ("dash", {"d": 12}), ("roar", {"r": 9}), ("nova", {"d": 10, "r": 7}),
               ("bounce", {"d": 6, "n": 3}), ("pull", {"d": 6, "rg": 16}), ("proj", {"d": 6, "n": 3}),
               ("blink", {"d": 10}), ("spin", {"d": 9, "r": 6}), ("rage", {"amt": 1.4, "t": 4}), ("lob", {"d": 9, "r": 5}),
               ("vanish", {"t": 1.2, "d": 8, "r": 6}), ("summon", {"n": 2}), ("breath", {"d": 8, "rg": 14}), ("wave", {"d": 9, "n": 4})],
    "mount": [("dash", {"d": 14, "t": 0.7}), ("nova", {"d": 12, "r": 8}), ("push", {"d": 4, "rg": 14}), ("wave", {"d": 10, "n": 5}),
              ("leap", {"d": 12, "r": 7}), ("spin", {"d": 10, "r": 7}), ("proj", {"d": 6, "n": 2}), ("mine", {"d": 10, "n": 2})],
    "shoot": [("proj", {"d": 8, "n": 3, "spr": 30}), ("proj", {"d": 5, "n": 4, "burst": True}), ("ring", {"d": 5, "n": 8}),
              ("boomerang", {"d": 8}), ("lob", {"d": 10, "r": 6}), ("spray", {"d": 12, "n": 6}), ("chain", {"d": 9, "n": 3}),
              ("proj", {"d": 9, "pierce": True, "sp": 120}), ("proj", {"d": 7, "bounce": 2}), ("rain", {"d": 4, "n": 6})],
    "melee": [("wave", {"d": 12, "n": 5}), ("spin", {"d": 10, "r": 6}), ("proj", {"d": 10, "look": "laser", "pierce": True, "sp": 70}),
              ("nova", {"d": 10, "r": 7}), ("pull", {"d": 6, "rg": 14}), ("beam", {"d": 12, "rg": 22}), ("geyser", {"d": 10, "r": 5}),
              ("strike", {"d": 10, "r": 5}), ("drain", {"d": 8}), ("push", {"d": 5, "rg": 12})],
    "throw": [("lob", {"d": 10, "n": 3, "r": 4}), ("boomerang", {"d": 9}), ("proj", {"d": 8, "bounce": 3, "arc": True}),
              ("spew", {"d": 5, "n": 5}), ("lob", {"d": 14, "r": 7}), ("ring", {"d": 5, "n": 6}), ("proj", {"d": 7, "n": 3, "arc": True})],
    "bomb": [("lob", {"d": 8, "n": 3, "r": 5}), ("mine", {"d": 12, "n": 3}), ("meteor", {"d": 18, "r": 10}), ("vortex", {"d": 3, "r": 9}),
             ("nova", {"d": 12, "r": 9}), ("ring", {"d": 6, "n": 10}), ("strike", {"d": 10, "n": 3})],
    "shield": [("shield", {"amt": 1.8, "t": 4}), ("push", {"d": 6, "rg": 12}), ("heal", {"amt": 10}), ("nova", {"d": 8, "r": 6, "kb": 70}),
               ("aura", {"z": "heal", "r": 6, "t": 4}), ("roar", {"r": 7, "st": "slow"}), ("orbit", {"d": 4, "n": 3})],
    "buff": [("buff", {"stat": "speed", "amt": 1.3}), ("heal", {"amt": 14}), ("drop", {"n": 2, "amt": 10}), ("aura", {"z": "heal", "r": 7}),
             ("shield", {"amt": 1.5}), ("buff", {"stat": "power", "amt": 1.25}), ("buff", {"stat": "jump", "amt": 1.6}),
             ("buff", {"stat": "regen", "amt": 3}), ("orbit", {"d": 4, "n": 3})],
    "aura": [("aura", {"r": 7, "t": 4}), ("nova", {"d": 10, "r": 9}), ("roar", {"r": 9}), ("vortex", {"d": 3, "r": 8}),
             ("zone", {"r": 6, "t": 4}), ("ring", {"d": 5, "n": 8}), ("chain", {"d": 7, "n": 3}), ("orbit", {"d": 4, "n": 4})],
    "strike": [("strike", {"d": 14, "r": 6}), ("strike", {"d": 8, "r": 4, "n": 3}), ("meteor", {"d": 18, "r": 10}), ("rain", {"d": 4, "n": 7}),
               ("geyser", {"d": 12, "r": 5}), ("wave", {"d": 11, "n": 5}), ("chain", {"d": 9, "n": 3}), ("drop_on", {"d": 12})],
    "beam": [("beam", {"d": 14, "rg": 35}), ("chain", {"d": 9, "n": 4}), ("spray", {"d": 12, "n": 7}), ("breath", {"d": 10, "rg": 16}),
             ("beam", {"d": 10, "rg": 25, "wd": 2.5}), ("proj", {"d": 9, "pierce": True, "look": "laser", "sp": 140}), ("lift", {"d": 8})],
    "force": [("vortex", {"d": 3, "r": 10}), ("pull", {"d": 6, "rg": 20}), ("push", {"d": 5, "rg": 18}), ("lift", {"d": 9}),
              ("nova", {"d": 8, "r": 9, "kb": 80}), ("aura", {"z": "gravity", "r": 8})],
    "trap": [("mine", {"d": 12, "n": 3}), ("zone", {"r": 5, "t": 5}), ("geyser", {"d": 12, "r": 4, "look": "spikes"}),
             ("drop_on", {"d": 12}), ("hex", {"st": "glue", "stt": 1.5}), ("mine", {"d": 8, "n": 5, "r": 8})],
    "build": [("proj", {"d": 7, "n": 2}), ("ring", {"d": 5, "n": 8}), ("nova", {"d": 9, "r": 8}), ("heal", {"amt": 8}),
              ("rain", {"d": 4, "n": 5}), ("mine", {"d": 10, "n": 2}), ("beam", {"d": 10, "rg": 30}), ("lob", {"d": 9, "r": 5})],
    "move": [("nova", {"d": 9, "r": 7}), ("zone", {"r": 4, "t": 3, "self": True}), ("buff", {"stat": "speed", "amt": 1.4, "t": 3}),
             ("wave", {"d": 9, "n": 4}), ("push", {"d": 4, "rg": 12}), ("ring", {"d": 4, "n": 6})],
    "transform": [("nova", {"d": 12, "r": 9}), ("aura", {"r": 7, "t": 5}), ("roar", {"r": 9}), ("buff", {"stat": "power", "amt": 1.3}),
                  ("spin", {"d": 10, "r": 6}), ("shield", {"amt": 1.6}), ("wave", {"d": 10, "n": 5})],
    "uproot": [("wave", {"d": 12, "n": 5}), ("nova", {"d": 12, "r": 10}), ("lob", {"d": 10, "n": 3, "r": 5}), ("meteor", {"d": 16, "r": 9}),
               ("roar", {"r": 10}), ("drop", {"n": 2, "amt": 8})],
}
BASE_D = {"melee": 18, "shoot": 9, "throw": 22, "uproot": 55, "bomb": 45, "summon": 10, "mount": 30, "build": 12, "trap": 30,
          "beam": 30, "aura": 14, "strike": 40, "transform": 20, "force": 8}

VERB = {"leap": "POUNCE", "dash": "CHARGE", "roar": "ROAR", "nova": "BURST", "bounce": "BOUNCE", "pull": "GRAB", "proj": "VOLLEY",
        "blink": "AMBUSH", "spin": "WHIRL", "rage": "FRENZY", "lob": "LOB", "vanish": "VANISH", "summon": "SWARM", "breath": "BREATH",
        "wave": "QUAKE", "push": "GUST", "ring": "RING", "boomerang": "RETURN", "spray": "JET", "chain": "CHAIN", "beam": "BEAM",
        "geyser": "ERUPT", "strike": "STRIKE", "drain": "DRAIN", "mine": "TRAPS", "meteor": "METEOR", "vortex": "VORTEX",
        "shield": "GUARD", "heal": "MEND", "aura": "AURA", "orbit": "ORBIT", "buff": "BOOST", "drop": "GIFTS", "hex": "HEX",
        "zone": "POOL", "rain": "RAIN", "lift": "LIFT", "drop_on": "DROP", "spew": "SPEW", "mimic": "MIRROR"}
ELEM_ADJ = {"fire": "BLAZING", "ice": "FROST", "poison": "TOXIC", "shock": "VOLT", "water": "TIDAL", "dark": "SHADOW", "holy": "HOLY",
            "love": "LOVELY", "sound": "SONIC", "wind": "GALE", "earth": "STONE", "gold": "GOLDEN", "gravity": "GRAVITY",
            "sleep": "DREAMY", "confuse": "DIZZY", "sticky": "STICKY", "drain": "VAMPIRIC"}
SND_BY_ACT = {"leap": "land", "dash": "dash", "roar": "bigExplosion", "nova": "explosion", "proj": "shoot", "spin": "spin",
              "breath": "fire", "wave": "quake", "push": "dash", "ring": "spin", "beam": "laser", "strike": "thunder",
              "chain": "zap", "spray": "splash", "lob": "swing", "meteor": "bigExplosion", "vortex": "portal", "shield": "shield",
              "heal": "heal", "buff": "unlock", "orbit": "orb", "drop": "coin", "spew": "can", "geyser": "splash", "mine": "clank"}
SND_BY_ELEM = {"fire": "fire", "ice": "ice", "shock": "zap", "water": "splash", "sound": "bass", "holy": "ding", "gold": "coin",
               "love": "ding2", "wind": "whoosh", "earth": "quake", "dark": "shimmer", "poison": "pop"}


def clamp(v, a, b):
    return max(a, min(b, v))


def dscale(e):
    base = BASE_D.get(e.get("k"), 12)
    d = e.get("d") or base
    return clamp(d / base, 0.7, 1.45)


# ------------------------------------------------------------------ costruzione
def build_from_rules(e, key, el, text):
    k = e.get("k", "summon")
    pool = POOL.get(k, POOL["summon"])
    n = 2 if k not in ("buff", "move") else 2
    i1 = h(key, len(pool))
    i2 = (i1 + 1 + h(key + "b", len(pool) - 1)) % len(pool)
    acts = [[pool[i1][0], dict(pool[i1][1])], [pool[i2][0], dict(pool[i2][1])]][:n]
    return {"a": acts}


def apply_element(b, e, el, key):
    if not el:
        return
    st = STATUS_BY_ELEM.get(el)
    for a in b.get("a", []):
        name, p = a
        if name in ("heal", "buff", "shield", "drop", "summon", "rage", "vanish", "orbit", "show"):
            continue
        if name in ("aura", "zone", "trail") and "z" not in p and el in ELEM_ZONE:
            p["z"] = ELEM_ZONE[el]
            continue
        if "fx" not in p and el in ("fire", "ice", "poison", "shock", "water", "dark", "holy", "love", "sound", "wind", "earth",
                                    "gold", "gravity", "sleep", "confuse", "sticky", "drain"):
            p["fx"] = el
        if name in ("proj", "ring", "boomerang", "spray", "rain") and "look" not in p and el in LOOK_BY_ELEM:
            p["look"] = LOOK_BY_ELEM[el]
    # creature che si muovono: scia del loro elemento (la rana di fuoco lascia fuoco)
    if e.get("k") in ("summon", "mount") and el in ("fire", "ice", "poison", "shock", "sticky", "love", "holy", "dark", "water", "gold"):
        if not any(p[0] == "trail" for p in b.get("p", [])) and h(key + "trail", 3) != 0:
            b.setdefault("p", []).append(["trail", {"z": ELEM_ZONE.get(el, "fire")}])


def title_for(b, e, el):
    if b.get("t"):
        return b["t"]
    acts = b.get("a") or [["nova", {}]]
    verb = VERB.get(acts[0][0], "STRIKE")
    its, ens = names(e)
    word = (ens[0] if ens else its[0] if its else e["id"]).upper()
    word = word.split()[-1] if len(word) + len(verb) + 1 > 16 else word
    adj = ELEM_ADJ.get(el) if el else None
    for cand in ([adj + " " + verb] if adj else []) + [word + " " + verb, verb]:
        if len(cand) <= 16:
            return cand
    return verb[:16]


LOOKED = {"proj", "ring", "boomerang", "spray", "rain", "orbit", "spew"}
ZONED = {"lob", "leap", "strike", "meteor", "dash", "breath"}
COUNTED = {"proj", "ring", "wave", "chain", "mine", "summon", "bounce", "strike", "lob", "spew", "orbit", "rain", "spray", "drop"}
STATUSED = {"pull", "push", "hex", "roar", "geyser", "nova", "strike", "mine", "drop_on", "lift", "blink", "spin", "drain", "mimic", "vortex", "wave", "chain"}


def signature(b):
    """quello che il giocatore VEDE: movimento, azioni, aspetto, zone, numeri, stati"""
    parts = [b.get("mv", "-")]
    for a in b.get("a", []):
        name, p = a
        keys = ["fx", "z", "st", "stat", "bounce", "pierce", "arc", "burst", "back", "flip"]
        if name in LOOKED or name == "lob":
            keys.append("look")
        if name in COUNTED:
            keys.append("n")
        parts.append(name + ":" + ",".join("%s=%s" % (k, p[k]) for k in sorted(p) if k in keys))
    for a in b.get("p", []):
        parts.append("p" + a[0] + ":" + str(a[1].get("z", a[1].get("act", ""))))
    return "|".join(parts)


EXTRA_LOOKS = ["ball", "star", "seed", "note", "bubble", "card", "coin", "dart", "nail", "goo", "laser", "arrow", "bolt", "ice", "flame", "water"]
LOB_LOOKS = ["ball", "seed", "bubble", "coin", "goo", "ice", "flame", "water", "star"]
EXTRA_ZONES = ["fire", "ice", "poison", "slip", "glue", "mud", "heal", "coin", "shock", "water", "sleep", "confuse", "sticky", "sound", "love"]
STATUSES = ["slow", "stun", "confuse", "glue", "blind", "charm", "sleep"]
ALL_MV = ["bob", "hop", "bounce", "spin", "twirl", "wobble", "pulse", "sway", "waddle", "scuttle", "gallop", "stomp", "flap",
          "hover", "drift", "float", "tilt", "jitter", "march", "pounce", "shake", "tumble", "flip", "glide", "crawl", "rock",
          "orbit", "peck", "strut", "vibrate", "levitate", "dance", "creep", "zigzag", "boil", "sink"]


def tweak_action(a, key, salt):
    """una modifica che si vede sull'azione"""
    name, p = a
    if name in LOOKED:
        p["look"] = pick(EXTRA_LOOKS, key, "lk" + salt)
    elif name == "lob":
        p["look"] = pick(LOB_LOOKS, key, "lk" + salt)
        if h(key + salt, 2):
            p["z"] = pick(EXTRA_ZONES, key, "lz" + salt)
    elif name in ("zone", "aura"):
        p["z"] = pick(EXTRA_ZONES, key, "zn" + salt)
    elif name in ZONED:
        p["z"] = pick(EXTRA_ZONES, key, "zz" + salt)
    elif name in STATUSED:
        p["st"] = pick(STATUSES, key, "st" + salt)
    elif name == "buff":
        p["stat"] = pick(["speed", "power", "jump", "regen", "armor", "lifesteal", "reflect"], key, "bs" + salt)
    elif name in COUNTED:
        p["n"] = int(p.get("n", 1)) + 1 + h(key + salt, 3)
    elif name in ("heal", "shield", "rage", "vanish", "drop", "mimic", "orbit"):
        # azioni senza elemento: diventano un'altra azione di supporto, ben diversa
        alt = pick([["aura", {"z": pick(["heal", "holy", "love", "sleep"], key, "az" + salt), "r": 7, "t": 4}],
                    ["drop", {"n": 2, "amt": 10}], ["orbit", {"look": pick(EXTRA_LOOKS, key, "ol" + salt), "n": 3, "d": 4}],
                    ["shield", {"amt": 1.7, "t": 4}], ["buff", {"stat": pick(["speed", "power", "jump", "regen"], key, "bb" + salt), "amt": 1.3}]],
                   key, "alt" + salt)
        a[0], a[1] = alt[0], alt[1]
    else:
        p["fx"] = pick(["fire", "ice", "poison", "shock", "water", "dark", "holy", "love", "wind", "earth"], key, "fx" + salt)


def vary(b, e, key, attempt):
    """rende la voce diversa: ogni tentativo cambia qualcosa di visibile"""
    k = e.get("k", "summon")
    pool = POOL.get(k, POOL["summon"])
    # prima si AGGIUNGE (passiva, terza azione), solo dopo si cambiano i parametri scelti nel concetto
    step = (3, 1, 0, 2)[attempt % 4]
    acts = b.setdefault("a", [])
    salt = "%d" % attempt
    if step == 0 and acts:
        tweak_action(acts[-1], key, salt)
    elif step == 1:
        cand = pool[h(key + "x" + salt, len(pool))]
        if len(acts) < 3:
            acts.append([cand[0], dict(cand[1])])
        else:
            acts[2] = [cand[0], dict(cand[1])]
    elif step == 2:
        if acts:
            tweak_action(acts[0], key, salt + "f")
        if attempt >= 6:
            b["mv"] = pick(ALL_MV, key, "mv" + salt)
    else:
        b.setdefault("p", [])
        pas = pick([["trail", {"z": pick(EXTRA_ZONES, key, "pz" + salt)}], ["dodge", {"n": 1}], ["tough", {"k": 1.25}],
                    ["fast", {"k": 1.25}], ["death", {"act": pick(["nova", "spew", "ring", "zone", "summon"], key, "da" + salt), "d": 8, "r": 6, "n": 6}]], key, "pp" + salt)
        if not any(x[0] == pas[0] for x in b["p"]):
            b["p"].append(pas)
        elif acts:
            tweak_action(acts[0], key, salt + "g")


def best_concept(e, concepts):
    """il concetto che combacia meglio: nome inglese principale e id contano piu' dei sinonimi"""
    its, ens = names(e)
    r, v = recipe(e)
    fields = []
    if ens:
        fields.append((ens[0].lower(), 6))
    fields.append((e["id"].replace("_", " ").lower(), 5))
    if its:
        fields.append((its[0].lower(), 4))
    if len(ens) > 1:
        fields.append((" , ".join(ens[1:]).lower(), 3))
    if len(its) > 1:
        fields.append((" , ".join(its[1:]).lower(), 2))
    if v:
        fields.append((v.lower().replace("_", " "), 1))
    best, bs = None, None
    for i, c in enumerate(concepts):
        for text, w in fields:
            m = c["re"].search(text)
            if m:
                # piu' peso al campo, poi a quanto e' lunga la parola trovata, poi all'ordine nel file
                sc = (w, len(m.group(0)), -i)
                if bs is None or sc > bs:
                    best, bs = c, sc
                break
    MATCH[e["id"]] = bs[0] if bs else 0
    return best


MATCH = {}  # id -> peso del campo che ha trovato il concetto (6 = nome inglese principale)


def build(e, concepts, manual, pri):
    its, ens = names(e)
    r, v = recipe(e)
    key = e["id"]
    name_text = " ".join(ens + its + [key.replace("_", " "), v or ""]).lower()
    full_text = (name_text + " " + e.get("desc", "")).lower()
    el = element(e, name_text)
    b = {}
    src = "regole"
    m = manual.get(key)
    if m:
        b = {k2: (v2 if not isinstance(v2, list) else [[x[0], dict(x[1])] for x in v2]) for k2, v2 in m.items() if k2 != "key"}
        src = "mano"
    else:
        c = best_concept(e, concepts)
        if c:
            b = {k2: (v2 if not isinstance(v2, list) else [[x[0], dict(x[1])] for x in v2]) for k2, v2 in c.items() if k2 not in ("key", "re")}
            src = "concetto:" + c["key"].split("|")[0]
    if "a" not in b:
        b.update({k2: v2 for k2, v2 in build_from_rules(e, key, el, full_text).items() if k2 not in b})
    if "mv" not in b:
        b["mv"] = motion_for(e, key)
    apply_element(b, e, el, key)
    # numeri: danno scalato sulla forza della voce (tetto finale nel motore: 70 per idea)
    f = dscale(e)
    for a in b.get("a", []):
        if "d" in a[1] and isinstance(a[1]["d"], (int, float)):
            a[1]["d"] = round(clamp(a[1]["d"] * f, 2, 22), 1)
    # ritmo: le voci con ricarica lunga fanno la mossa piu' di rado ma piu' forte
    cd = e.get("cd") or 0
    b.setdefault("e", round(clamp(3.0 + (h(key + "e", 9) / 10.0) + (cd / 20.0), 2.8, 5.5), 1))
    if e.get("k") in ("shoot", "melee", "throw"):
        b.setdefault("w", 3 if e.get("k") != "throw" else 2)
    color = ELEM_COLOR.get(el) if el else None
    if not color:
        color = "%06x" % (h(key + "c", 0xFFFFFF) | 0x404040)
    b.setdefault("c", color)
    if "s" not in b:
        b["s"] = SND_BY_ELEM.get(el) or SND_BY_ACT.get(b["a"][0][0], "hit")
        b["sp"] = round(0.8 + h(key + "sp", 50) / 100.0, 2)
    tags = tags_for(e, name_text, el)
    if b.get("g"):
        tags = [t for t in b["g"].split(",") if t] + tags
    seen = []
    for t in tags:
        if t not in seen:
            seen.append(t)
    b["g"] = ",".join(seen)
    b["t"] = title_for(b, e, el)
    b["_src"] = src
    b["_pri"] = pri.get(key, 9)
    return b


ZONES = {"fire", "ice", "poison", "slip", "glue", "mud", "heal", "coin", "shock", "water", "dark", "holy", "sleep", "love", "confuse",
         "sticky", "wind", "sound", "lava", "gravity"}


def lua_val(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        if isinstance(v, float) and v.is_integer():
            return str(int(v))
        return repr(v)
    return '"' + str(v).replace("\\", "\\\\").replace('"', '\\"') + '"'


def lua_acts(acts):
    out = []
    for name, p in acts:
        s = '{"%s"' % name
        for k in sorted(p):
            s += ",%s=%s" % (k, lua_val(p[k]))
        out.append(s + "}")
    return "{" + ",".join(out) + "}"


def lua_entry(id_, b):
    fields = []
    for k in ("mv", "e", "rg", "w", "life"):
        if k in b:
            fields.append("%s=%s" % (k, lua_val(b[k])))
    if b.get("a"):
        fields.append("a=" + lua_acts(b["a"]))
    if b.get("p"):
        fields.append("p=" + lua_acts(b["p"]))
    for k in ("c", "s", "sp", "vo", "t", "g"):
        if k in b:
            fields.append("%s=%s" % (k, lua_val(b[k])))
    return '\t["%s"] = {%s},' % (id_, ",".join(fields))


FILE_OF = {
    "Base": "Base", "Armi": "Armi", "Animali": "Animali", "Insetti e bestiole": "Animali", "Mare e avventura": "Mare",
    "Veicoli": "Veicoli", "Viaggi e vacanze": "Veicoli", "Cibo": "Cibo", "Piatti del mondo": "Cibo",
    "Horror e feste": "Mostri", "Fantasy": "Mostri", "Fiabe e leggende": "Fiabe", "Storia e miti": "Fiabe",
    "Meteo ed elementi": "Elementi", "Natura": "Elementi", "Poteri": "Elementi",
    "Edifici": "Edifici", "Città e mestieri": "Edifici", "Casa": "Casa",
    "Attrezzi e fai da te": "Strumenti", "Pulizie e bagno": "Strumenti", "Giardino e orto": "Strumenti", "Lavoro e fattoria": "Strumenti",
    "Meme e leggende del web": "Meme", "Corpo e cose buffe": "Meme", "Parole e azioni": "Parole",
    "Persone": "Persone", "Supereroi e cattivi": "Persone",
    "Sport e tech": "Tech", "Computer e internet": "Tech", "Robot e macchine": "Tech", "Scienza e laboratorio": "Tech",
    "Spazio e fantascienza": "Spazio", "Musica e arte": "Oggetti", "Giochi e luna park": "Oggetti", "Scuola e negozi": "Oggetti",
    "Moda e vestiti": "Moda", "Oggetti": "Oggetti",
}


def main():
    check = "--check" in sys.argv
    entries = load_archive()
    pri = load_priority()
    concepts = load_lines("concetti.txt")
    for c in concepts:
        c["re"] = re.compile(r"\b(" + c["key"] + r")\b")
    # mano.txt e mano_*.txt: righe per id esatto (vincono su tutto)
    manual = {}
    for f in sorted(os.listdir(HERE)):
        if f.startswith("mano") and f.endswith(".txt"):
            for m in load_lines(f):
                manual[m["key"]] = m
    built = {}
    sigs = {}
    # chi corrisponde meglio al concetto (nome inglese principale / id) tiene la versione pulita
    for e in entries:
        best_concept(e, concepts)
    order = sorted(entries, key=lambda e: (0 if e["id"] in manual else 1, -min(MATCH.get(e["id"], 0), 5), pri.get(e["id"], 9), e["file"], e["id"]))
    collisions = 0
    for e in order:
        b = build(e, concepts, manual, pri)
        attempt = 0
        s = signature(b)
        while s in sigs and attempt < 40:
            vary(b, e, e["id"], attempt)
            attempt += 1
            s = signature(b)
        if attempt:
            collisions += 1
        if s in sigs:
            print("ancora uguale:", e["id"], sigs[s])
        sigs[s] = e["id"]
        built[e["id"]] = (e, b)
    # controllo: azioni, passive, suoni, movimenti esistono nel motore
    ACTS = set(re.findall(r"^ACT\.(\w+) = function", open(os.path.join(ROOT, "src", "ArenaIdee", "Server", "Behaviors.luau"), encoding="utf-8").read(), re.M))
    PASS = set(re.findall(r"^PASSIVE\.(\w+) = function", open(os.path.join(ROOT, "src", "ArenaIdee", "Server", "Behaviors.luau"), encoding="utf-8").read(), re.M))
    MOVES = set(re.findall(r"^MOTION\.(\w+) = function", open(os.path.join(ROOT, "src", "ArenaIdee", "Server", "Behaviors.luau"), encoding="utf-8").read(), re.M))
    SOUNDS = set(re.findall(r"^\t(\w+) = \{", open(os.path.join(ROOT, "src", "ArenaIdee", "Shared", "Suoni.luau"), encoding="utf-8").read(), re.M))
    SOUNDS |= set(re.findall(r"^\t\t\t(\w+) = \{ \d", open(os.path.join(ROOT, "src", "ArenaIdee", "Client", "ArenaIdeeClient", "Fx3.luau"), encoding="utf-8").read(), re.M))
    LOOKS = set(re.findall(r"^\t(\w+) = \{ shape", open(os.path.join(ROOT, "src", "ArenaIdee", "Server", "Projectiles.luau"), encoding="utf-8").read(), re.M))
    ANS = set(re.findall(r"^\t(\w+) = function\(u, k, h\)", open(os.path.join(ROOT, "src", "ArenaIdee", "Server", "Behaviors.luau"), encoding="utf-8").read(), re.M))

    SCENES = set(re.findall(r"^H\.(\w+) = function", open(os.path.join(ROOT, "src", "ArenaIdee", "Client", "ArenaIdeeClient", "Scena.luau"), encoding="utf-8").read(), re.M))

    ATKS = {"bite", "shoot", "fly", "tank", "cast", "decoy", "swarm", "heal"}
    # nomi di azione usati per sbaglio come attacco degli aiutanti -> il tipo di aiutante piu' vicino
    ATK_MAP = {}
    for k in ("beam", "proj", "bounce", "meteor", "geyser", "drop_on", "lob", "rain", "strike", "breath", "spew", "chain", "orbit", "wave", "spit", "spray"):
        ATK_MAP[k] = "shoot"
    for k in ("dash", "charge", "leap", "punch", "kick", "grab", "block", "push", "pull", "slam", "spin", "stomp", "bite", "slash"):
        ATK_MAP[k] = "tank" if k != "bite" else "bite"
    for k in ("hex", "charm", "drain", "roar", "nova", "mine", "zone", "aura", "vortex", "freeze", "buff", "blink", "vanish"):
        ATK_MAP[k] = "cast"
    ATK_MAP["shield"] = "tank"
    ATK_MAP["heal"] = "heal"

    def bad_sound(v):
        if not isinstance(v, str):
            return True
        for layer in v.split("+"):
            k = layer.split("@")[0].strip()
            if k not in SOUNDS:
                return True
        return False
    bad = []
    for id_, (e, b) in built.items():
        if "vo" in b and bad_sound(b["vo"]):
            bad.append("%s: voce %s" % (id_, b["vo"]))
        for a in b.get("a", []):
            if "an" in a[1] and a[1]["an"] not in ANS:
                bad.append("%s: animazione %s" % (id_, a[1]["an"]))
            if a[0] == "show" and a[1].get("k", "glyphs") not in SCENES:
                bad.append("%s: scena %s" % (id_, a[1].get("k")))
            if "cs" in a[1] and bad_sound(a[1]["cs"]):
                bad.append("%s: suono di lancio %s" % (id_, a[1]["cs"]))
            if a[0] not in ACTS:
                bad.append("%s: azione %s" % (id_, a[0]))
            if "look" in a[1] and a[1]["look"] not in LOOKS and a[1]["look"] != "spikes":
                bad.append("%s: aspetto %s" % (id_, a[1]["look"]))
            if "atk" in a[1] and a[1]["atk"] in ATK_MAP:
                a[1]["atk"] = ATK_MAP[a[1]["atk"]]
            if "atk" in a[1] and a[1]["atk"] not in ATKS:
                bad.append("%s: attacco aiutante %s" % (id_, a[1]["atk"]))
            if "z" in a[1] and a[1]["z"] not in ZONES:
                bad.append("%s: zona %s" % (id_, a[1]["z"]))
        for a in b.get("p", []):
            if a[0] not in PASS:
                bad.append("%s: passiva %s" % (id_, a[0]))
        if b.get("mv") not in MOVES:
            bad.append("%s: movimento %s" % (id_, b.get("mv")))
        if bad_sound(b.get("s")):
            bad.append("%s: suono %s" % (id_, b.get("s")))
    if bad:
        print("PROBLEMI (%d):" % len(bad))
        for x in sorted(set(x.split(": ", 1)[1] for x in bad)):
            print("  ", x, [y.split(":")[0] for y in bad if y.endswith(": " + x)][:5])
    # file per gruppo
    groups = {}
    for e in entries:
        g = FILE_OF.get(e["cat"], "Oggetti")
        groups.setdefault(g, []).append(e["id"])
    os.makedirs(OUT, exist_ok=True)
    written = []
    for g, ids in sorted(groups.items()):
        chunks = [[]]
        size = 0
        for id_ in ids:
            line = lua_entry(id_, built[id_][1])
            if size + len(line) > MAXCHARS:
                chunks.append([])
                size = 0
            chunks[-1].append(line)
            size += len(line) + 1
        for i, ch in enumerate(chunks):
            name = g if len(chunks) == 1 else "%s%d" % (g, i + 1)
            head = "-- Comportamenti: %s (%d voci). GENERATO da tools/comportamenti/genera.py: modifica\n" % (g, len(ch))
            head += "-- concetti.txt / mano.txt e rigenera. Formato: vedi Server/Behaviors.luau.\nreturn {\n"
            txt = head + "\n".join(ch) + "\n}\n"
            if len(txt) >= 150000:
                raise SystemExit("file troppo grande: " + name)
            written.append((name, len(ch), len(txt)))
            if not check:
                open(os.path.join(OUT, name + ".luau"), "w", encoding="utf-8").write(txt)
    if not check:
        keep = set(n + ".luau" for n, _, _ in written)
        for f in os.listdir(OUT):
            if f.endswith(".luau") and f not in keep:
                os.remove(os.path.join(OUT, f))
    src = {}
    for id_, (e, b) in built.items():
        k = b["_src"].split(":")[0]
        src[k] = src.get(k, 0) + 1
    print("voci: %d  (varianti per unicita': %d)  da: %s" % (len(built), collisions, src))
    for n, c, sz in written:
        print("  %-12s %4d voci  %6d caratteri" % (n, c, sz))
    if "--report" in sys.argv:
        for id_ in sys.argv[sys.argv.index("--report") + 1].split(","):
            if id_ in built:
                print(lua_entry(id_, built[id_][1]), built[id_][1]["_src"])


if __name__ == "__main__":
    main()
