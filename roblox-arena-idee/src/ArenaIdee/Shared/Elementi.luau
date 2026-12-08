--[[
	ELEMENTI: il minimo che serve per la contromossa (design: fuoco, acqua, ghiaccio, elettrico).
	Vengono dagli effetti dell'oggetto (fx): "fire", "water", "ice", "shock".
	  Elementi.of(fxSet)            -> "fire" | "water" | "ice" | "shock" | nil
	  Elementi.mult(attacco, difesa) -> 1.5 se l'elemento di chi colpisce batte quello di chi subisce
	Ciclo: acqua > fuoco > ghiaccio > elettrico > acqua.
]]

local Elementi = {}

Elementi.BEATS = { water = "fire", fire = "ice", ice = "shock", shock = "water" }
Elementi.BONUS = 1.5
Elementi.ORDER = { "fire", "water", "ice", "shock" }
Elementi.COLOR = {
	fire = Color3.fromRGB(255, 120, 40),
	water = Color3.fromRGB(60, 150, 255),
	ice = Color3.fromRGB(170, 230, 255),
	shock = Color3.fromRGB(255, 240, 80),
}

function Elementi.of(fx)
	if type(fx) ~= "table" then
		return nil
	end
	for i = 1, #Elementi.ORDER do
		local e = Elementi.ORDER[i]
		if fx[e] then
			return e
		end
	end
	return nil
end

function Elementi.mult(atk, def)
	if atk and def and Elementi.BEATS[atk] == def then
		return Elementi.BONUS
	end
	return 1
end

return Elementi
