--[[
	Ricette dei modelli: ARMI (cose da tenere in mano).
	Convenzione: il Root e' dove la mano impugna, la punta va verso +Y, il davanti (filo) verso -Z.
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
]]

local R = {}

function R.sword(k, p)
	k:box({ 0.28, 1.1, 0.28 }, { 0, 0.05, 0 }, nil, 3, "Fabric") -- impugnatura
	k:ball(0.45, { 0, -0.6, 0 }, 2, "Metal") -- pomolo
	k:box({ 1.4, 0.22, 0.36 }, { 0, 0.68, 0 }, nil, 2, "Metal") -- guardia
	k:box({ 0.4, 3.0, 0.1 }, { 0, 2.3, 0 }, nil, 1, "Metal") -- lama
	-- punta: due cunei girati sull'asse Y, con le pareti verticali che si toccano al centro
	k:wedge({ 0.1, 0.55, 0.2 }, { -0.1, 4.07, 0 }, { 0, 90, 0 }, 1, "Metal")
	k:wedge({ 0.1, 0.55, 0.2 }, { 0.1, 4.07, 0 }, { 0, -90, 0 }, 1, "Metal")
	k:box({ 0.08, 2.6, 0.12 }, { 0, 2.2, 0 }, nil, "bianco", "Metal") -- filo lucido
	k:mark("Tip", { 0, 4.3, 0 })
end

return R
