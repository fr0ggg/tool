-- PISTA NERA (stella P, move): ti butti a uovo giu' per la pista nera e chi trovi vola via, come sempre.
-- Ma in fondo arriva il CAPITOMBOLO DA CARTONE: "WAAAH!", fai una ruzzolata buffa dentro un cumulo di neve
-- e la tua attrezzatura schizza in cielo. Uno dopo l'altro sci, bastoncino e berretto col pompon piovono
-- sul nemico, ognuno col suo cerchio: "SCI!", "BASTONCINO!", "BERRETTO!". Poi sbuchi dalla neve con le
-- stelline intorno alla testa: "TUTTO OK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function yard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or Color3.fromRGB(30, 30, 35)
		local cR = item.colors[2] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local A = S.ground(G.pos(u))
		local d = e and G.flatDir(A, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local drift = S.part({ shape = "Ball", size = Vector3.new(5, 3, 5), color = SNOW, mat = "Snow", life = L, cf = CFrame.new(A + UP * 0.3) })
		S.say(A + UP * 5, "WAAAH!", cR, 0.6)
		S.show("smoke", A + UP, { c = SNOW, n = 8 })
		S.show("glyphs", A + UP * 4, { tx = "*", c = Color3.fromRGB(255, 230, 80), mode = "spin", n = 5 })
		-- l'attrezzatura: forma, dimensioni, colore, testo, danno
		local gear = {
			{ nil, Vector3.new(0.4, 0.2, 7), cK, "SCI!", 4 },
			{ "Cylinder", Vector3.new(5, 0.3, 0.3), STEEL, "BASTONCINO!", 4 },
			{ "Ball", Vector3.new(2, 1.6, 2), cR, "BERRETTO!", 7 },
		}
		for i = 1, 3 do
			local g = gear[i]
			local t0 = 0.15 + (i - 1) * 0.5
			G.after(t0, function()
				if not u.alive then
					return
				end
				local tgt = S.enemy(u, 50)
				local P = S.ground(tgt and G.pos(tgt) or (A + d * 12)) + side * (i - 2) * 0.6
				local p = S.part({ shape = g[1], size = g[2], color = g[3], life = 2 })
				local pom
				if i == 3 then
					pom = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SNOW, life = 2 })
				end
				S.warn(P, 3.5 + (i == 3 and 1 or 0), 0.85, c)
				local from = A + UP * 2
				S.anim(0.85, function(a)
					local pos = from:Lerp(P + UP * 1, a) + UP * math.sin(a * math.pi) * 14
					p.CFrame = CFrame.new(pos) * CFrame.Angles(a * 9, a * 5, 0)
					if pom then
						pom.CFrame = CFrame.new(pos + UP * 1.1)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + i * 0.5), { tx = g[4], c = g[3], size = 0.8 + i * 0.15 })
					S.fx("thud", { pos = P, r = 2.5 })
					local r = 3.5 + (i == 3 and 1 or 0)
					local _, list = S.hit(u, P, r, g[5] * k, { knock = 6 + i * 4, up = (i == 3) and 12 or 4, fx = item.fx, bag = bag })
					if i == 3 then
						for n = 1, #list do
							S.status(list[n].u, "stun", 0.7)
						end
						S.show("props", P + UP, { mode = "ball", c = SNOW, n = 8 })
					end
					S.fade(p, 0.4)
					if pom then
						S.fade(pom, 0.4)
					end
				end)
			end, "pista attrezzo")
		end
		G.after(2.4, function()
			S.show("smoke", A + UP, { c = SNOW, n = 6 })
			S.say(G.pos(u) + UP * 5, "TUTTO OK!", SNOW, 0.7)
			S.fade(drift, 0.4)
		end, "pista ok")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.8, function()
				yard(ps, item)
			end, "pista_nera")
		end,
	}
end
