-- BUDINO A CERVELLO (stella L, trap): i budini tremolanti su cui si scivola restano. In piu' accanto al
-- nemico salta fuori un cervellone di gelatina che si mette a PENSARE: "HMMM...". Dalla sua testa salgono
-- le bollicine del pensiero e sopra il nemico si gonfia una nuvola rosa (il cerchio e' l'avviso) che fa
-- piovere gocce di gelatina e punti di domanda. Poi nella nuvola si accende la LAMPADINA: "IDEA!", e
-- "DING!": una scossa di genio colpisce il nemico, che resta tutto confuso. Il budino: "GENIALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BULB = Color3.fromRGB(255, 235, 90)
	local METAL = Color3.fromRGB(150, 150, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(255, 140, 180)
			local cL = item.colors[2] or Color3.fromRGB(255, 200, 215)
			local c = G.fxColor(item.fx, cP)
			local L = 4.2
			local st = {}
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.P = P
				local B = S.ground(P - d * 4 + Vector3.new(-d.Z, 0, d.X) * 4)
				local ok, brain = pcall(S.model, item, { height = 2.6 })
				if not ok or not brain then
					brain = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cP, mat = "Glass" })
				end
				S.remove(brain, L)
				st.brain = brain
				S.fx("spawn", { c = cP, pos = B, r = 2 })
				S.say(brain, "HMMM...", cP, 1)
				-- la nuvola del pensiero sopra il nemico
				local C = P + UP * 8
				st.cloud = {}
				for i = 1, 5 do
					local a = i * math.pi * 2 / 5
					local off = (i == 5) and Vector3.new(0, 0.6, 0) or Vector3.new(math.cos(a) * 1.6, 0, math.sin(a) * 1.6)
					st.cloud[i] = { off = off, p = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cL, mat = "Glass", transp = 1, life = L }) }
				end
				-- le bollicine del pensiero, dal budino alla nuvola
				for i = 1, 3 do
					local b = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * i, color = cL, mat = "Glass", transp = 0.2, life = 2.4 })
					local from = B + UP * 2.5
					S.fly(b, from, from:Lerp(C, i / 4) + UP * i, 0.3 + i * 0.1, 1, nil)
				end
				S.warn(P, 3.5, 1.05, c)
				S.loop(function(dt, t)
					if not (S.alive(rec) and brain.Parent) then
						return false
					end
					local wob = math.sin(t * 13) * 0.12
					S.place(brain, S.face(B + UP * (1.3 + math.abs(math.sin(t * 6)) * 0.3), d) * CFrame.Angles(wob, 0, -wob))
					local show = math.min(1, t * 2.5)
					for i = 1, 5 do
						local cl = st.cloud[i]
						if cl.p.Parent then
							cl.p.Transparency = math.max(cl.p.Transparency > 0.95 and 1 - show * 0.85 or cl.p.Transparency, 1 - show * 0.85)
							cl.p.CFrame = CFrame.new(C + cl.off + UP * math.sin(t * 3 + i) * 0.2)
						end
					end
					if st.bulb and st.bulb.Parent then
						st.bulb.CFrame = CFrame.new(C + UP * (2.2 + math.sin(t * 8) * 0.15))
						st.base.CFrame = CFrame.new(C + UP * 1.3)
					end
					return true
				end, L)
			end, "budino pensa")
			G.after(0.75, function()
				if not (st.P and S.alive(rec)) then
					return
				end
				local P = st.P
				S.say(st.brain, "PENSO... PENSO...", cP, 0.9)
				S.show("glyphs", P + UP * 6, { tx = "???", c = cP, n = 6 })
				for i = 1, 4 do
					local a = i * math.pi / 2
					local drop = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = cP, mat = "Glass", transp = 0.2, life = 1.2 })
					local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5
					S.fly(drop, P + UP * 7 + off, P + off + UP * 0.3, 0.5, 0, function()
						S.fade(drop, 0.2)
					end, 1)
				end
			end, "budino gocce")
			G.after(1.3, function()
				if st.P and S.alive(rec) and u.alive then
					S.fx("pop", { c = cP, pos = st.P, r = 3 })
					S.hit(u, st.P, 3.5, 3 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = rec })
				end
			end, "budino pioggia")
			G.after(1.45, function()
				if not (st.P and S.alive(rec)) then
					return
				end
				st.bulb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = BULB, neon = true, life = 2.4 })
				st.base = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.9, 0.9), color = METAL, mat = "Metal", life = 2.4, cf = CFrame.Angles(0, 0, math.pi / 2) })
				S.show("label", st.P + UP * 12, { tx = "IDEA!", c = BULB, size = 1.2 })
				S.warn(st.P, 4, 0.7, BULB)
			end, "budino idea")
			G.after(2.15, function()
				if not (st.P and S.alive(rec) and u.alive) then
					return
				end
				local P = st.P
				S.fx("bolt", { big = true, c = BULB, from = P + UP * 9, to = P })
				S.show("label", P + UP * 5, { tx = "DING!", c = BULB, size = 1.3 })
				local n, list = S.hit(u, P, 4, 7 * k, { knock = 12, up = 8, stun = 0.5, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 2)
				end
				S.show("glyphs", P + UP * 4, { tx = "?!", c = cL, n = 8, mode = "spin", dur = 2 })
			end, "budino ding")
			G.after(3.1, function()
				if st.brain and st.brain.Parent then
					S.say(st.brain, "GENIALE!", cP, 0.8)
				end
				for i = 1, #(st.cloud or {}) do
					if st.cloud[i].p.Parent then
						S.fade(st.cloud[i].p, 0.5)
					end
				end
			end, "budino fine")
			G.after(3.9, function()
				if st.brain and st.brain.Parent then
					S.fx("poof", { c = cP, pos = S.cf(st.brain).Position, r = 2 })
					S.fade(st.brain, 0.3)
				end
			end, "budino via")
		end,
	}
end
