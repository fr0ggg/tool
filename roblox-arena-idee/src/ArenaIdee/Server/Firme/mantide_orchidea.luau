-- MANTIDE ORCHIDEA (stella N, trap): sembra un fiore carino finche' non afferra chi passa, come sempre. In
-- piu' attorno al nemico sbocciano tre fiori per il CONCORSO DI FIORI: una margherita, un tulipano e
-- un'orchidea rosa. Dal cielo scende la coccarda blu: "PRIMO PREMIO... L'ORCHIDEA!". Ma l'orchidea apre
-- due occhioni: era una mantide! E' cosi' felice che deve abbracciare qualcuno: "CHE GIOIA!", salta sul
-- nemico (il cerchio e' l'avviso) e lo stritola d'affetto, "STRIZZ! STRIZZ!". Poi fa l'inchino e se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 190, 220)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local STEM = Color3.fromRGB(70, 150, 60)
	local BLUE = Color3.fromRGB(50, 90, 220)
	local YEL = Color3.fromRGB(250, 210, 60)
	local RED = Color3.fromRGB(230, 60, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local cP2 = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local L = 3.9
				local function at(a)
					return P + (d * math.cos(a) + Vector3.new(-d.Z, 0, d.X) * math.sin(a)) * 4.5
				end
				-- margherita e tulipano (solo scena)
				local D, T = at(math.rad(140)), at(math.rad(-140))
				local props = {}
				props[1] = S.part({ size = Vector3.new(0.2, 3, 0.2), color = STEM, life = L, cf = CFrame.new(D + UP * 1.5) })
				props[2] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = WHITE, life = L, cf = CFrame.new(D + UP * 3.1) * CFrame.Angles(0, 0, 1.2) })
				props[3] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = YEL, life = L, cf = CFrame.new(D + UP * 3.2) })
				props[4] = S.part({ size = Vector3.new(0.2, 3, 0.2), color = STEM, life = L, cf = CFrame.new(T + UP * 1.5) })
				props[5] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = RED, life = L, cf = CFrame.new(T + UP * 3.3) })
				S.fx("uproot", { pos = D, r = 1.5 })
				S.fx("uproot", { pos = T, r = 1.5 })
				-- l'orchidea-mantide
				local M0 = S.ground(at(0))
				local body = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, life = L })
				local petals, arms, eyes = {}, {}, {}
				for i = 1, 4 do
					petals[i] = S.part({ size = Vector3.new(1.4, 0.15, 0.8), color = (i % 2 == 0) and cP2 or cP, life = L })
				end
				for i = 1, 2 do
					arms[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = cP, life = L, transp = 1 })
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(40, 30, 60), life = L, transp = 1 })
				end
				local ribbon = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.2, 1.2), color = BLUE, life = L })
				local tails = {}
				for i = 1, 2 do
					tails[i] = S.part({ size = Vector3.new(0.35, 1, 0.08), color = BLUE, life = L })
				end
				-- mp = dove sta la mantide, hug = abbraccio (0..1), rp = coccarda
				local st = { mp = M0, hug = 0, open = 0, rp = P + UP * 14, bob = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local f = CFrame.lookAt(st.mp + UP * 2.6, st.mp + UP * 2.6 + G.flatDir(st.mp, P)) * CFrame.Angles(math.sin(t * 2) * 0.05 + st.bob, 0, 0)
					body.CFrame = f
					for i = 1, 4 do
						petals[i].CFrame = f * CFrame.Angles(0, 0, i * math.pi / 2 + 0.4) * CFrame.new(0.9, 0, 0) * CFrame.Angles(0, 0, 0.3)
					end
					local sq = math.sin(t * 16) * 0.3 * st.hug
					arms[1].CFrame = f * CFrame.new(-0.6, 0.2, -0.6) * CFrame.Angles(-1.2 * st.open, 0, 0.4 - st.hug * 1.2 + sq)
					arms[2].CFrame = f * CFrame.new(0.6, 0.2, -0.6) * CFrame.Angles(-1.2 * st.open, 0, -0.4 + st.hug * 1.2 - sq)
					eyes[1].CFrame = f * CFrame.new(-0.3, 0.35, -0.45)
					eyes[2].CFrame = f * CFrame.new(0.3, 0.35, -0.45)
					local rc = CFrame.new(st.rp) * CFrame.Angles(0, t * 2, 0)
					ribbon.CFrame = rc * CFrame.Angles(0, 0, 0)
					tails[1].CFrame = rc * CFrame.new(0.1, -0.7, -0.25) * CFrame.Angles(0, 0, 0.2)
					tails[2].CFrame = rc * CFrame.new(0.1, -0.7, 0.25) * CFrame.Angles(0, 0, -0.2)
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cP, pos = M0, r = 2 })
				S.show("label", P + UP * 8, { tx = "CONCORSO DI FIORI!", c = cP, size = 0.9 })
				-- la coccarda scende sull'orchidea
				G.after(0.35, function()
					local from = st.rp
					S.anim(0.6, function(a)
						st.rp = from:Lerp(st.mp + UP * 3.8, S.ease.out(a))
					end)
					S.say(P + UP * 7, "PRIMO PREMIO... L'ORCHIDEA!", BLUE, 0.8)
				end, "orchidea premio")
				-- era una mantide!
				G.after(1.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 2 do
						arms[i].Transparency = 0
						eyes[i].Transparency = 0
					end
					S.anim(0.25, function(a)
						st.open = a
					end)
					S.say(body, "CHE GIOIA! UN ABBRACCIO!", cP, 0.8)
					S.warn(P, 3.8, 0.9, c)
				end, "orchidea occhi")
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fade(ribbon, 0.2)
					S.fade(tails[1], 0.2)
					S.fade(tails[2], 0.2)
					local from = st.mp
					local to = P - d * 0.8
					S.anim(0.3, function(a)
						st.mp = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.hug = 1
						S.show("label", P + UP * 6, { tx = "ABBRACCIONE!", c = cP, size = 1.1 })
						S.show("confetti", P + UP * 4, { c = cP, c2 = cP2, n = 14, r = 2 })
						local n, list = S.hit(u, P, 3.8, 9 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
						local tg = (n > 0) and list[1].u or nil
						for i = 1, 2 do
							G.after(0.35 * i, function()
								if tg and tg.alive and S.alive(rec) then
									S.show("label", G.pos(tg) + UP * 4, { tx = "STRIZZ!", c = c, size = 0.8 })
									S.hitOne(u, tg, 3.5 * k, { knock = (i == 2) and 25 or 0, fx = item.fx, bag = rec })
								end
							end, "orchidea strizza")
						end
					end)
				end, "orchidea salta")
				-- inchino e via
				G.after(2.9, function()
					st.hug = 0
					st.open = 0.3
					S.anim(0.3, function(a)
						st.bob = 0.6 * math.sin(a * math.pi)
					end)
					S.say(body, "CHE BELL'ABBRACCIO!", cP, 0.6)
				end, "orchidea inchino")
				G.after(3.4, function()
					for _, p in ipairs({ body, petals[1], petals[2], petals[3], petals[4], arms[1], arms[2], eyes[1], eyes[2] }) do
						S.fade(p, 0.4)
					end
					for i = 1, 5 do
						S.fade(props[i], 0.4)
					end
				end, "orchidea via")
			end, "mantide_orchidea")
		end,
	}
end
