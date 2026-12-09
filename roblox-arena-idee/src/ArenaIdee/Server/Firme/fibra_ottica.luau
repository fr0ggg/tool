-- FIBRA OTTICA (stella O, melee): la frusta di luce schiocca lontano come sempre. Al primo colpo e poi ogni
-- quattro il cavo si srotola per terra fino al nemico e gli fa un LACCIO tutto attorno: "INVIO DATI...".
-- Dentro il tubo di vetro parte una pallina di luce che rimbalza da una parete all'altra, zig-zag zig-zag,
-- corre lungo il cavo e fa il giro del laccio (il cerchio e' l'avviso). Arrivata: "CONNESSO!", tutto il
-- laccio si accende di colpo e il nemico resta fulminato dalla luce per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 230, 255)
	local CYAN = Color3.fromRGB(60, 240, 255)

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		p.Size = Vector3.new(len + 0.3, 1.2, 1.2)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function lasso(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.fibraT = G.now() + 2.4
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[2] or GLASS
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.5
		-- il percorso: tratto dritto per terra, poi il laccio attorno al nemico
		local pts = {}
		local A = S.ground(G.pos(u)) + d * 2 + UP * 0.6
		local B = P - d * R + UP * 0.6
		for i = 0, 4 do
			pts[#pts + 1] = A:Lerp(B, i / 4)
		end
		for i = 1, 8 do
			local f = i / 8 * math.pi * 2
			pts[#pts + 1] = P + UP * 0.6 + (-d * math.cos(f) + side * math.sin(f)) * R
		end
		local L = 2.4
		local segs, cum = {}, { 0 }
		for i = 1, #pts - 1 do
			local s = S.part({ shape = "Cylinder", color = cG, mat = "Glass", transp = 1, life = L })
			bar(s, pts[i], pts[i + 1])
			segs[i] = s
			cum[i + 1] = cum[i] + (pts[i + 1] - pts[i]).Magnitude
			G.after(i * 0.035, function()
				s.Transparency = 0.45
			end, "fibra stende")
		end
		S.say(u.model, "INVIO DATI...", c, 0.8)
		S.warn(P, R, 1.1, c)
		S.show("meter", P + UP * 5, { tx = "DATI", c = c, dur = 1 })
		local pulse = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, transp = 1, life = L })
		local total = cum[#cum]
		G.after(0.5, function()
			pulse.Transparency = 0
			local i = 1
			S.anim(0.95, function(a)
				local s = total * a * a
				while i < #segs and cum[i + 1] < s do
					i = i + 1
				end
				local f = math.clamp((s - cum[i]) / math.max(0.01, cum[i + 1] - cum[i]), 0, 1)
				local a0, a1 = pts[i], pts[i + 1]
				local perp = (a1 - a0):Cross(UP)
				perp = perp.Magnitude > 0.01 and perp.Unit or side
				-- rimbalza tra le pareti del tubo (riflessione totale!)
				local zz = math.abs((s * 1.4) % 2 - 1) * 2 - 1
				pulse.Position = a0:Lerp(a1, f) + perp * zz * 0.35
				segs[i].Color = c
			end)
		end, "fibra impulso")
		G.after(1.6, function()
			S.remove(pulse)
			if not u.alive then
				return
			end
			for i = 1, #segs do
				segs[i].Material = Enum.Material.Neon
				segs[i].Color = c
				segs[i].Transparency = 0.1
				S.fade(segs[i], 0.6)
			end
			S.show("label", P + UP * 6, { tx = "CONNESSO!", c = c, size = 1.3 })
			S.show("ring", P + UP * 1, { c = c, r = R + 1, n = 2 })
			S.flash(P, c, R + 3)
			local _, list = S.hit(u, P, R, 8 * k, { knock = 6, up = 4, fx = item.fx, bag = bag })
			for n = 1, #list do
				S.status(list[n].u, "stun", 0.6)
			end
		end, "fibra connesso")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.fibraT or 0) then
				return
			end
			lasso(ps, item, w)
		end,
	}
end
