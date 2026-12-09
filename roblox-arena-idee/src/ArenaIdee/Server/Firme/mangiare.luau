-- MANGIARE (stella T, buff): una merenda al volo ti ridà vita e forza, come sempre. In piu' accanto a te
-- suona il TRIANGOLO DELLA CENA, "DLIN DLIN DLIN! A TAVOLA!", e da tutte le parti arrivano di corsa sei
-- PIATTI CON LE GAMBE affamati: corrono dritti verso il nemico, "PERMESSO! PERMESSO!", e lo urtano a ondate
-- (il cerchio e' l'avviso). Alla fine si mettono in cerchio, "PIATTO PULITO!", e saltano tutti insieme
-- sotto di lui facendolo volare in aria, poi scappano via tintinnando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLATE = Color3.fromRGB(245, 245, 240)
	local RIM = Color3.fromRGB(80, 170, 90)
	local LEG = Color3.fromRGB(230, 70, 60)
	local N, LL = 6, 1.6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RIM
		local cL = item.colors[3] or LEG
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		-- il triangolo della cena accanto a te
		local T0 = G.pos(u) + side * 2.5 + UP * 2
		local tri = {}
		for i = 1, 3 do
			tri[i] = S.part({ size = Vector3.new(0.25, 2.4, 0.25), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 1.6 })
		end
		local function placeTri(j)
			local a, b, cc = T0 + UP * 1.2, T0 - side * 1.1 - UP * 0.8, T0 + side * 1.1 - UP * 0.8
			local pts = { { a, b }, { b, cc }, { cc, a } }
			for i = 1, 3 do
				local m = (pts[i][1] + pts[i][2]) / 2 + d * j
				tri[i].CFrame = CFrame.lookAt(m, pts[i][2] + d * j) * CFrame.Angles(math.pi / 2, 0, 0)
				tri[i].Size = Vector3.new(0.25, (pts[i][1] - pts[i][2]).Magnitude, 0.25)
			end
		end
		placeTri(0)
		S.anim(0.9, function(a)
			placeTri(math.sin(a * math.pi * 16) * 0.15)
		end)
		S.say(T0 + UP * 3, "DLIN DLIN DLIN! A TAVOLA!", cR, 1)
		S.show("ring", T0, { c = cR, r = 3 })
		-- i piatti: disco + due gambe che corrono
		local pl = {}
		for i = 1, N do
			local an = (i - 0.5) * 2 * math.pi / N
			pl[i] = {
				dir = Vector3.new(math.cos(an), 0, math.sin(an)), r = 13, hop = 0, run = false,
				disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = item.colors[1] or PLATE, life = L }),
				legs = { S.part({ size = Vector3.new(0.3, LL, 0.3), color = cL, life = L }), S.part({ size = Vector3.new(0.3, LL, 0.3), color = cL, life = L }) },
			}
		end
		S.loop(function(dt, t)
			if not pl[1].disc.Parent then
				return false
			end
			for i = 1, N do
				local p = pl[i]
				local tan = Vector3.new(-p.dir.Z, 0, p.dir.X)
				local base = S.ground(P + p.dir * p.r)
				local top = base + UP * (LL + p.hop)
				p.disc.CFrame = CFrame.fromMatrix(top + UP * 0.2, UP, tan)
				for j = 1, 2 do
					local sw = p.run and math.sin(t * 22 + j * math.pi) * 0.7 or 0
					local hip = top + tan * (j == 1 and 0.5 or -0.5)
					local foot = hip - UP * LL + p.dir * sw
					p.legs[j].CFrame = CFrame.lookAt((hip + foot) / 2, foot) * CFrame.Angles(math.pi / 2, 0, 0)
				end
			end
			return u.alive
		end, L)
		-- un'ondata: i piatti scelti corrono al centro, urtano e tornano indietro
		local function wave(odd, t0)
			for i = 1, N do
				if (i % 2 == 1) == odd then
					local p = pl[i]
					p.run = true
					local from = p.r
					S.anim(t0, function(a)
						p.r = from + (1.6 - from) * a
					end, function()
						S.anim(0.3, function(a)
							p.r = 1.6 + 3.4 * S.ease.out(a)
						end, function()
							p.run = false
						end)
					end)
				end
			end
		end
		S.warn(P, 3.5, 1.3, c)
		S.seq({
			{ 0.5, function()
				S.say(P + UP * 6, "PERMESSO! PERMESSO!", cR, 0.8)
				wave(true, 0.8)
			end },
			{ 1.3, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "DLENG!", c = cR, size = 0.9 })
					S.hit(u, P, 3.2, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				end
				wave(false, 0.6)
			end },
			{ 1.9, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "DLONG!", c = cR, size = 1 })
					S.hit(u, P, 3.2, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				end
			end },
			{ 2.2, function()
				S.say(P + UP * 7, "PIATTO PULITO!", cR, 0.8)
				S.warn(P, 3.5, 0.65, c)
				for i = 1, N do
					local p = pl[i]
					p.run = true
					S.anim(0.6, function(a)
						p.r = 5 - 3.8 * a
					end)
				end
			end },
			{ 2.85, function()
				for i = 1, N do
					local p = pl[i]
					S.anim(0.5, function(a)
						p.hop = 4 * a * (1 - a) * 3
					end)
				end
				if u.alive then
					S.show("label", P + UP * 8, { tx = "GNAM!", c = cR, size = 1.4 })
					S.show("confetti", P + UP * 3, { c = cR, c2 = cL, n = 12 })
					S.hit(u, P, 3.5, 8 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
				end
			end },
			{ 3.35, function()
				for i = 1, N do
					local p = pl[i]
					S.anim(0.4, function(a)
						p.r = 1.2 + 10 * a
					end)
					S.fade(p.disc, 0.4)
					S.fade(p.legs[1], 0.4)
					S.fade(p.legs[2], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "mangiare")
		end,
	}
end
