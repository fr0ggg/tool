-- GABBIA DI FARADAY (stella O, shield): ti chiudi nella gabbia e i colpi restano fuori, come sempre. In piu'
-- sopra la gabbia di rame arriva un nuvolone che le tira due fulmini: "ZAP! ZAP!". Tu dentro non senti
-- niente, "QUI DENTRO SONO AL SICURO!": la scossa corre giu' per le sbarre e finisce nel cavo di messa a
-- terra, che serpeggia per il pavimento fino ai piedi del nemico. La scintilla corre lungo il filo (il
-- cerchio e' l'avviso) e gli scoppia sotto le scarpe: "MESSA A TERRA... DA TE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(200, 115, 60)
	local CLOUD = Color3.fromRGB(110, 115, 130)
	local ZAP = Color3.fromRGB(150, 220, 255)
	local NB = 8
	local NS = 6
	local CR = 3.2
	local CH = 7

	local function cage(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "TUTTO TRANQUILLO QUI DENTRO", COPPER, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COPPER
		local c = G.fxColor(item.fx, ZAP)
		local L = 2.8
		local bars = {}
		for i = 1, NB do
			bars[i] = S.part({ size = Vector3.new(0.25, CH, 0.25), color = cC, mat = "Metal", life = L })
		end
		local roof = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2 * CR + 0.4, 2 * CR + 0.4), color = cC, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cC, mat = "Metal", life = L })
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.4, 3.4), color = CLOUD, life = 1.6 })
		end
		local st = { drop = 1, base = S.ground(G.pos(u)) }
		S.loop(function(dt, t)
			if not roof.Parent then
				return false
			end
			if u.alive and u.root then
				st.base = S.ground(G.pos(u))
			end
			local b = st.base + UP * (st.drop * 12)
			for i = 1, NB do
				local a = i * 2 * math.pi / NB
				bars[i].CFrame = CFrame.new(b + Vector3.new(math.cos(a), 0, math.sin(a)) * CR + UP * (CH / 2))
			end
			roof.CFrame = CFrame.new(b + UP * CH) * CFrame.Angles(0, 0, math.pi / 2)
			knob.CFrame = CFrame.new(b + UP * (CH + 0.5))
			if puffs[1].Parent then
				for i = 1, 3 do
					puffs[i].CFrame = CFrame.new(st.base + UP * (CH + 6 + ((i == 2) and 0.6 or 0)) + Vector3.new((i - 2) * 2.4, 0, math.sin(t * 2 + i) * 0.4))
				end
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.drop = 1 - S.ease.bounce(a)
		end)
		local P = S.ground(G.pos(e))
		local A = st.base
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il cavo a zig-zag per terra, dalla gabbia al nemico
		local pts = {}
		for i = 0, NS do
			local f = i / NS
			local wig = (i > 0 and i < NS) and ((i % 2 == 0) and 1 or -1) * 1.1 or 0
			pts[i] = A + (P - A) * f + d * (CR * (1 - f)) + side * wig + UP * 0.15
		end
		local segs = {}
		for i = 1, NS do
			local a, b = pts[i - 1], pts[i]
			segs[i] = S.part({ size = Vector3.new(0.3, 0.3, (b - a).Magnitude + 0.3), color = cC, mat = "Metal", transp = 1, cf = CFrame.lookAt((a + b) / 2, b), life = L })
		end
		local spark = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c, neon = true, transp = 1, life = L })
		local function glow(on)
			for i = 1, NB do
				bars[i].Material = on and Enum.Material.Neon or Enum.Material.Metal
				bars[i].Color = on and c or cC
			end
		end
		S.seq({
			{ 0.35, function()
				S.say(u.model, "QUI DENTRO SONO AL SICURO!", cC, 0.8)
				for i = 1, NS do
					G.after(i * 0.06, function()
						segs[i].Transparency = 0
					end, "faraday cavo")
				end
			end },
			{ 0.55, function()
				S.fx("bolt", { big = true, c = c, from = st.base + UP * (CH + 6), to = st.base + UP * (CH + 0.5) })
				S.show("label", st.base + UP * (CH + 3), { tx = "ZAP!", c = c, size = 0.9 })
				glow(true)
				S.warn(P, 3.4, 1.4, c)
			end },
			{ 0.75, function()
				glow(false)
			end },
			{ 0.9, function()
				S.fx("bolt", { big = true, c = c, from = st.base + UP * (CH + 6), to = st.base + UP * (CH + 0.5) })
				S.show("label", st.base + UP * (CH + 4), { tx = "ZAP!", c = c, size = 1.1 })
				glow(true)
			end },
			{ 1.15, function()
				glow(false)
				S.show("label", A + UP * 2, { tx = "TUTTO A TERRA!", c = cC, size = 0.8 })
				spark.Transparency = 0
				S.anim(0.7, function(a)
					local x = a * NS
					local i = math.min(NS, math.floor(x) + 1)
					local f = x - (i - 1)
					spark.CFrame = CFrame.new(pts[i - 1]:Lerp(pts[i], math.min(1, f)) + UP * 0.4)
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				spark.Transparency = 1
				S.fx("bolt", { big = true, c = c, from = P, to = P + UP * 9 })
				S.show("label", P + UP * 7, { tx = "MESSA A TERRA... DA TE!", c = c, size = 1.1 })
				S.show("sparkle", P + UP, { c = c, n = 10 })
				S.hit(u, P, 3.4, 10 * k, { knock = 10, up = 8, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.35, function()
				for i = 1, NS do
					S.fade(segs[i], 0.3)
				end
				for i = 1, NB do
					S.fade(bars[i], 0.3)
				end
				S.fade(roof, 0.3)
				S.fade(knob, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				cage(ps, item)
			end, "gabbia_faraday")
		end,
	}
end
