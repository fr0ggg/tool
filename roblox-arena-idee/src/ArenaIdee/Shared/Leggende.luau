--[[
	LEGGENDE: parole rare e speciali ("god", "ban hammer", "sun"...). Non passano dal parser:
	se il testo e' esattamente uno di questi nomi diventa una leggenda, con un'abilita' unica
	(Server/Legends.luau), un'entrata enorme e un costo alto. Una volta per turno a testa.
	Nomi "english,synonyms|italiano,sinonimi" come nell'archivio. Solo dati, nessun marchio.
	  Leggende.match(text) -> voce o nil
]]

local Normalize = require(script.Parent.Normalize)

local Leggende = {}

Leggende.COST = 75

Leggende.LIST = {
	{ id = "divine_blade", label = "Divine Blade", n = "god,divine,deity,godly,divine sword,god sword|dio,divino,divinita,spada divina", base = "spada", mods = { "luce", "super" }, c = Color3.fromRGB(255, 230, 140), desc = "Every swing calls a pillar of light; the third is JUDGMENT" },
	{ id = "ban_hammer", label = "Ban Hammer", n = "ban hammer,banhammer,admin,admin hammer,ban|martello del ban,martello admin", base = "martello", mods = { "oro" }, c = Color3.fromRGB(255, 70, 70), desc = "One hit sends enemies flying to the sky: BANNED!" },
	{ id = "pocket_sun", label = "Pocket Sun", n = "sun,the sun,pocket sun,small sun|sole,il sole,sole tascabile", c = Color3.fromRGB(255, 190, 60), desc = "A tiny sun follows you and burns everyone near, then goes supernova" },
	{ id = "hourglass", label = "Hourglass of Time", n = "time,stop time,time stop,hourglass,hourglass of time|tempo,ferma il tempo,clessidra,clessidra del tempo", c = Color3.fromRGB(190, 200, 255), desc = "Time stops for every enemy around you" },
	{ id = "crown", label = "Crown of Kings", n = "king,crown,the king,royal crown,crown of kings|re,corona,il re,corona del re", c = Color3.fromRGB(255, 210, 70), desc = "Three knights appear to guard their king" },
	{ id = "omega_beam", label = "Omega Beam", n = "omega,omega beam,ultimate beam,final beam|raggio omega,raggio finale", c = Color3.fromRGB(150, 220, 255), desc = "Charges for a second, then a giant beam" },
	{ id = "chaos_orb", label = "Chaos Orb", n = "chaos,chaos orb,random,randomness|caos,sfera del caos,a caso", c = Color3.fromRGB(220, 90, 255), desc = "Every click does something different" },
	{ id = "everything", label = "Everything", n = "everything,all of it,everything everywhere|tutto,ogni cosa,tutto quanto", c = Color3.fromRGB(255, 255, 255), desc = "Three random ideas at once" },
	{ id = "nothing", label = "Nothing", n = "nothing,nothingness,nada|niente,nulla", c = Color3.fromRGB(120, 120, 140), desc = "You become nothing: invisible and fast" },
}

local byKey = nil

local function index()
	byKey = {}
	for _, e in ipairs(Leggende.LIST) do
		for name in string.gmatch(string.gsub(e.n, "|", ","), "[^,]+") do
			local k = Normalize.key(name)
			if k ~= "" and not byKey[k] then
				byKey[k] = e
			end
		end
	end
end

function Leggende.match(text)
	if type(text) ~= "string" then
		return nil
	end
	if not byKey then
		index()
	end
	return byKey[Normalize.key(text)]
end

return Leggende
