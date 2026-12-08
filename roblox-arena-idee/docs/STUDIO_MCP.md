# Portare Arena delle Idee in Roblox Studio (con l'MCP di Studio)

Questo file serve a una sessione di Claude che gira **sul computer dove è aperto Roblox Studio**
(Claude Desktop o Claude Code locale con l'MCP di Roblox Studio collegato). Una sessione cloud non
raggiunge Studio: questo lavoro va fatto lì.

## 1. Mettere il gioco in Studio (2 minuti, a mano)

1. Prendi `dist/ArenaIdee.rbxmx` da questo branch (`claude/roblox-sword-animation-vfx-pjxfqm`).
2. In Studio: tasto destro su **ServerScriptService** → *Insert from File...* → scegli il file.
   Deve finire dentro ServerScriptService.
3. Premi **Play**. Il gioco crea da solo arena, remote, interfaccia e ondate.
   Se in Output compaiono righe `[ArenaIdee]` con errori, sono la prima cosa da sistemare.

In alternativa con Rojo: `rojo serve` nella cartella `roblox-arena-idee` e plugin Rojo in Studio.

## 2. Sostituire i modelli fatti col codice con modelli low poly della Toolbox

Il gioco usa un modello della Toolbox al posto della ricetta se trova
`ServerStorage/ArenaIdeeModelli/<id>` (un `Model` che si chiama come l'id della voce).
Lo centra, lo appoggia a terra, lo scala all'altezza giusta e **toglie da solo** script,
ModuleScript, suoni e Humanoid (i modelli gratuiti a volte contengono script pericolosi).
Se il davanti del modello non guarda verso -Z, metti sul Model l'attributo numerico `Yaw` (gradi).

La lista di cosa cercare è `tools/studio/modelli-da-cercare.tsv`
(colonne: priorità, id, nome, categoria, comportamento, altezza in studs, testo da cercare).
È già ordinata: prima le voci base, poi quelle che si vedono di più (cose sradicate, cavalcature,
creature evocate), poi costruzioni, poi armi e oggetti tenuti in mano.

### Istruzioni per la sessione con l'MCP di Studio

Per ogni riga della lista, in ordine:

1. Cerca nella Toolbox / Creator Store (con lo strumento dell'MCP che inserisce modelli, per esempio
   `insert_model`) il testo della colonna `cerca_nella_toolbox`. Preferisci modelli **low poly**,
   pubblici e gratuiti, con pochi pezzi (sotto ~300 parti), senza marchi o personaggi famosi.
2. Con `run_code` (o equivalente):
   - crea, se manca, `ServerStorage.ArenaIdeeModelli` (Folder);
   - sposta il modello inserito lì dentro e rinominalo con l'**id** della riga;
   - togli tutti gli script (`LuaSourceContainer`) e controlla che non resti niente di strano;
   - se il modello è un `Folder` o una `Part` sola, mettilo dentro un `Model`.
3. Se il modello è orientato male, imposta l'attributo `Yaw` (90, 180 o -90).
4. Se nessun risultato somiglia davvero alla voce, **salta**: resta il modello fatto col codice.
5. Ogni ~25 modelli: Play, scrivi in gioco 3-4 di quelle parole, guarda che appaiano giusti,
   poi Stop e salva il luogo (Ctrl+S).

Esempio di codice per il punto 2 (da adattare al nome con cui l'MCP inserisce il modello):

```lua
local SS = game:GetService("ServerStorage")
local folder = SS:FindFirstChild("ArenaIdeeModelli") or Instance.new("Folder")
folder.Name = "ArenaIdeeModelli"
folder.Parent = SS
local m = workspace:FindFirstChild("NOME_INSERITO")   -- il modello appena inserito
if m and not m:IsA("Model") then
	local w = Instance.new("Model")
	m.Parent = w
	m = w
end
for _, d in ipairs(m:GetDescendants()) do
	if d:IsA("LuaSourceContainer") then d:Destroy() end
end
m.Name = "casa"                                       -- id della riga
m.Parent = folder
```

## 3. Cosa non serve rifare

- L'archivio (oltre 4000 voci, ~26.000 parole), il riconoscimento delle parole, i 17 comportamenti,
  le ultimate, le ondate, l'interfaccia e gli effetti sono già nel file `.rbxmx`.
- Le voci senza modello Toolbox restano col modello fatto col codice: il gioco funziona anche
  con zero modelli Toolbox.
- Per vedere com'è fatto ogni oggetto senza Studio c'è la pagina "Laboratorio delle idee"
  (`tools/web/laboratorio/`).
