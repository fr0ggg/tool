--[[
	ARENA DELLE IDEE - script del server.

	INSTALLAZIONE: metti questo Script (con tutto quello che contiene) in ServerScriptService
	e premi Play. Fa tutto da solo:
	  - sposta i moduli condivisi in ReplicatedStorage.ArenaIdee
	  - crea i RemoteEvent
	  - consegna lo script del giocatore a tutti
	  - costruisce arena e lobby e fa partire i turni PvP (con bot se si e' in pochi)

	Come si gioca: scrivi una parola in chat o nella barra "Scrivi un'idea" e la ottieni:
	"casa" = strappi una casa dal terreno e la lanci, "drago" = un drago che combatte per te,
	"spada di fuoco gigante", "tre bombe", "ulti tsunami" (cambia l'ultimate)...

	Modelli tuoi: crea in ServerStorage una cartella "ArenaIdeeModelli" e mettici dei Model che si
	chiamano come l'id di una voce (es. "casa", "drago"): verranno usati al posto di quelli fatti dal kit.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

---------------------------------------------------------------------
-- installazione
---------------------------------------------------------------------
local sharedFolder = script:WaitForChild("Shared")
local serverFolder = script:WaitForChild("Server")
local clientFolder = script:WaitForChild("Client")
local clientScript = clientFolder:WaitForChild("ArenaIdeeClient")

local root = ReplicatedStorage:FindFirstChild("ArenaIdee")
if not root then
	root = Instance.new("Folder")
	root.Name = "ArenaIdee"
	root.Parent = ReplicatedStorage
end
sharedFolder.Parent = root

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = root
local REMOTE_NAMES = { "Idea", "Use", "Select", "Ulti", "Aim", "Steer", "State", "Notify", "Fx", "Motion", "Event", "Shop", "Ability" }
local R = {}
for i = 1, #REMOTE_NAMES do
	local ev = Instance.new("RemoteEvent")
	ev.Name = REMOTE_NAMES[i]
	ev.Parent = remotes
	R[REMOTE_NAMES[i]] = ev
end

local Config = require(sharedFolder:WaitForChild("Config"))
Players.RespawnTime = Config.RespawnTime

-- lo script del giocatore: a chi entra da adesso (StarterPlayerScripts) e a chi e' gia' dentro
local starterScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")
if not starterScripts:FindFirstChild(clientScript.Name) then
	clientScript:Clone().Parent = starterScripts
end
local function deliver(player)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui or playerGui:FindFirstChild("ArenaIdeeLoader") then
		return
	end
	local holder = Instance.new("ScreenGui")
	holder.Name = "ArenaIdeeLoader"
	holder.ResetOnSpawn = false
	clientScript:Clone().Parent = holder
	holder.Parent = playerGui
end
local existing = Players:GetPlayers()
for i = 1, #existing do
	deliver(existing[i])
end

---------------------------------------------------------------------
-- avvio dei moduli
---------------------------------------------------------------------
local G = require(serverFolder:WaitForChild("Core"))
G.init(sharedFolder, R, Config)

local Stats = require(serverFolder.Stats)
local Models = require(serverFolder.Models)
local Projectiles = require(serverFolder.Projectiles)
local Npc = require(serverFolder.Npc)
local Ultimates = require(serverFolder.Ultimates)
local Ideas = require(serverFolder.Ideas)
local Arena = require(serverFolder.Arena)
local Round = require(serverFolder.Round)
local Bots = require(serverFolder.Bots)
local Scena = require(serverFolder.Scena)
local Conteggi = require(serverFolder.Conteggi)

G.Stats = Stats
G.Models = Models
G.PlayerColors = Arena.PlayerColors
Stats.init(G)
Models.init(G)
Projectiles.init(G)
Npc.init(G)
Ultimates.init(G)
Arena.build(G)
-- attrezzi delle mosse firma (Server/Firme, caricate da Signatures) e contatore delle idee piu' scritte
Scena.init(G)
G.Scena = Scena
Conteggi.init(G)
G.Conteggi = Conteggi
-- moduli facoltativi (se ci sono): aspetto dei modificatori, firme, mossa finale, progressi,
-- comportamenti unici per voce (Behaviors + Shared/Comportamenti), combinazioni (Combos + CombosPlus), abilita' dei livelli,
-- tutorial, missioni, eventi
for _, name in ipairs({ "ModVisual", "Signatures", "Progress", "Finisher", "Legends", "Behaviors", "Combos", "CombosPlus", "Abilities", "Tutorial", "Missions", "Events", "Shop", "Teams", "KillCam" }) do
	local m = serverFolder:FindFirstChild(name)
	if m then
		local ok, mod = pcall(require, m)
		if ok and type(mod) == "table" and mod.init then
			local ok2, err = pcall(mod.init, G)
			if ok2 then
				G[name] = mod
			else
				G.report(name, err)
			end
		elseif not ok then
			G.report(name, mod)
		end
	end
end
Round.init(G, Arena)
Ideas.init(G, serverFolder.Kinds)
Bots.init(G)

print(string.format("[ArenaIdee] pronto: %d voci nell'archivio, %d modificatori, %d ultimate, %d mosse firma", #G.Archivio.Items, #G.Archivio.Mods, #G.Archivio.Ults, G.FirmeCount or 0))
