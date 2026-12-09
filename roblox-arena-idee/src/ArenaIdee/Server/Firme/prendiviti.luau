-- PRENDIVITI (stella Q, force): la calamita che attira tutto quello che e' di ferro resta. In piu' il
-- PRENDIVITI si allunga pezzo dopo pezzo fino sopra il nemico, "CLIC! CLIC! CLIC!", e attorno a lui per terra
-- spuntano viti e bulloni sparsi. "ACCESO!": la calamita ronza, le viti saltano su e si attaccano alla punta,
-- "TIN TIN TIN!", e tira su anche il nemico per un attimo. Poi il dito scivola sul bottone: "OPS, IL
-- BOTTONE!" (il cerchio e' l'avviso), la calamita si spegne e tutto il grappolo di viti gli piove in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local RED = Color3.fromRGB(210, 45, 40)
	local SCREW = Color3.fromRGB(150, 150, 160)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NS = 6

	local function pick(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.pickT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 60))
		local P = S.ground(G.pos(e))
		local L = 3.4
		local secs = {}
		for i = 1, 4 do
			local r = 0.75 - i * 0.12
			secs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, r, r), color = cS, mat = "Metal", life = L })
		end
		local mag = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.6, 1.6), color = cR, mat = "Metal", life = L })
		local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = c, neon = true, transp = 1, life = L })
		local screws = {}
		for i = 1, NS do
			local ang = i / NS * math.pi * 2
			local gp = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (2.5 + (i % 2) * 1.5)) + UP * 0.3
			screws[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.35, 0.35), color = SCREW, mat = "Metal", cf = CFrame.new(gp - UP * 2), life = L }), g = gp, stuck = false, off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 0.8 }
		end
		-- st.ext: allungamento (0..1); st.tip: punta della calamita; st.drop: grappolo che cade
		local st = { ext = 0, tip = P + UP * 7, drop = nil }
		S.loop(function(dt, t)
			if not mag.Parent then
				return false
			end
			local hand = G.pos(u) + UP * 1.5
			local tip = hand:Lerp(st.tip, st.ext)
			local len = (tip - hand).Magnitude
			local dirv = len > 0.05 and (tip - hand).Unit or UP
			for i = 1, 4 do
				local a = hand + dirv * (len * (i - 0.5) / 4)
				secs[i].Size = Vector3.new(math.max(0.2, len / 4 + 0.3), secs[i].Size.Y, secs[i].Size.Z)
				secs[i].CFrame = CFrame.lookAt(a, a + dirv) * CFrame.Angles(0, math.pi / 2, 0)
			end
			mag.CFrame = CFrame.new(tip + UP * 0.2) * ROT
			glow.CFrame = CFrame.new(tip - UP * 0.5) * ROT
			for i = 1, NS do
				local s = screws[i]
				if s.stuck then
					local base = st.drop or (tip - UP * 1.1)
					s.p.CFrame = CFrame.new(base + s.off + UP * math.sin(t * 20 + i) * 0.05) * CFrame.Angles(i, t * 3, 0)
				end
			end
			return u.alive
		end, L)
		S.say(mag, "CLIC! CLIC! CLIC!", cS, 0.6)
		S.anim(0.6, function(a)
			st.ext = S.ease.out(a)
		end)
		for i = 1, NS do
			local s = screws[i]
			S.fly(s.p, s.g - UP * 2, s.g, 0.25, 2)
		end
		S.show("props", P + UP, { mode = "cyl", c = SCREW, n = 6, size = 0.3 })
		S.warn(P, 3.5, 0.8, c)
		S.seq({
			{ 0.65, function()
				glow.Transparency = 0.2
				S.say(P + UP * 9, "ACCESO!", c, 0.5)
				S.show("ring", st.tip, { c = c, r = 3 })
			end },
		})
		for i = 1, NS do
			local s = screws[i]
			S.seq({
				{ 0.7 + i * 0.06, function()
					local to = st.tip - UP * 1.1 + s.off
					S.fly(s.p, s.g, to, 0.18, 0, function()
						s.stuck = true
					end)
				end },
			})
		end
		S.seq({
			{ 0.85, function()
				S.show("label", P + UP * 5, { tx = "TIN TIN TIN!", c = SCREW, size = 0.8 })
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 5, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				glow.Transparency = 1
				S.say(P + UP * 9, "OPS, IL BOTTONE!", cR, 0.6)
				S.warn(P, 3.5, 0.7, c)
				local from = st.tip - UP * 1.1
				st.drop = from
				S.anim(0.2, function(a)
					st.drop = from + UP * (0.4 * math.sin(a * math.pi))
				end)
			end },
			{ 2.05, function()
				local from = st.drop
				S.anim(0.25, function(a)
					st.drop = from:Lerp(P + UP * 3.2, a * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TINTINTIN-BONK!", c = c, size = 1.2 })
				S.show("props", P + UP * 3, { mode = "cyl", c = SCREW, n = 10, size = 0.35 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3.5, 9 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, NS do
					screws[i].stuck = false
					S.fade(screws[i].p, 0.4)
				end
				S.anim(0.4, function(a)
					st.ext = 1 - a
				end)
			end },
			{ 2.75, function()
				for _, p in ipairs({ secs[1], secs[2], secs[3], secs[4], mag, glow }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.pickT or 0) then
				return
			end
			pick(ps, item, w)
		end,
	}
end
