-- MARMELLATA (stella F, trappola): davanti a te spunta un barattolo gigante, il coperchio salta via
-- ("STAP!") e un coltello da burro enorme spalma una lunga striscia di marmellata fino al nemico (prima
-- si vede l'ombra della striscia: e' l'avviso). Chi ci sta sopra resta incollato. Ma il profumo dolce
-- richiama uno sciame di vespe ("BZZZ!") che arriva e punzecchia due volte chi e' rimasto appiccicato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JAM = Color3.fromRGB(200, 30, 60)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local YEL = Color3.fromRGB(255, 210, 40)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = item.colors[1] or JAM
			local W = 2.2 * sz
			dir = dir or S.dir(u)
			local J = S.ground(G.pos(u) + dir * 3)
			local jar = S.prop("container", "jar_big", { c, Color3.fromRGB(230, 240, 255) }, 2.6 * sz)
			S.place(jar, S.face(J, dir))
			S.remove(jar, 4)
			local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2 * sz, 2.2 * sz), cf = CFrame.new(J + UP * 2.8 * sz) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(240, 240, 240), life = 1.2 })
			S.seq({
				{ 0.15, function()
					S.say(J + UP * 4, "STAP!", c, 0.6)
					S.fly(lid, lid.Position, S.ground(J - dir * 4 + Vector3.new(dir.Z, 0, -dir.X) * 3) + UP * 0.3, 0.5, 5, nil, 2)
				end },
			})
			local st = { strip = {}, A = nil, B = nil, stuck = {} }
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local P = S.ground(e and G.pos(e) or (J + dir * 15))
				local d = G.flatDir(J, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(J + d * 2)
				local B = S.ground(P + d * 2.5)
				st.A, st.B = A, B
				local L = math.max(4, (B - A).Magnitude)
				-- l'ombra della striscia (avviso), poi il coltello la riempie
				for i = 1, N do
					local p = A + (B - A) * ((i - 0.5) / N)
					st.strip[i] = S.part({ size = Vector3.new(W, 0.12, L / N + 0.2), cf = S.face(S.ground(p) + UP * 0.07, d), color = c, mat = "Glass", transp = 0.75, life = 3.6 })
				end
				S.warn(P, 3, 0.85, c)
				local blade = S.part({ size = Vector3.new(W * 1.1, 0.12, 1.2), color = STEEL, mat = "Metal", life = 1 })
				local handle = S.part({ size = Vector3.new(0.4, 0.4, 2.2), color = Color3.fromRGB(150, 100, 60), life = 1 })
				S.anim(0.7, function(a)
					local p = A:Lerp(B, a) + UP * 0.35
					if blade.Parent then
						blade.CFrame = S.face(p, d) * CFrame.Angles(math.rad(-12), 0, 0)
						handle.CFrame = S.face(p + UP * 1.2 - d * 1.2, d) * CFrame.Angles(math.rad(40), 0, 0)
					end
					local lit = math.floor(a * N + 0.5)
					for i = 1, lit do
						if st.strip[i] and st.strip[i].Parent then
							st.strip[i].Transparency = 0.1
						end
					end
				end, function()
					S.remove(blade)
					S.remove(handle)
				end)
				-- chi e' sulla striscia resta incollato
				G.after(0.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SPALM!", c = c })
					local list = S.targets(u.team, (A + B) / 2, L / 2 + W + 2)
					for i = 1, #list do
						local t = list[i].u
						if G.hitDist(t, A, B) <= W + (t.radius or 1) then
							S.hitOne(u, t, 4 * k, { knock = 0, fx = item.fx, bag = rec })
							S.status(t, "glue", 1.8, 1, u)
							st.stuck[#st.stuck + 1] = { t = t, at = S.ground(G.pos(t)) }
							S.say(t.model, "APPICCICA!", c, 0.8)
						end
					end
				end, "marmellata")
			end, "marmellata")
			-- le vespe arrivano dal cielo sopra chi e' incollato
			G.after(1.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local spots = {}
				for i = 1, #st.stuck do
					if st.stuck[i].t.alive then
						spots[#spots + 1] = S.ground(G.pos(st.stuck[i].t))
					end
				end
				if #spots == 0 and st.A then
					spots[1] = S.ground((st.A + st.B) / 2)
				end
				for s = 1, math.min(2, #spots) do
					local at = spots[s]
					S.warn(at, 3, 1.3, YEL)
					S.say(at + UP * 6, "BZZZ!", YEL, 0.9)
					local bees = {}
					for b = 1, 4 do
						bees[b] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.45, 0.7), color = (b % 2 == 0) and YEL or Color3.fromRGB(40, 30, 20), neon = b % 2 == 0, life = 1.9 })
					end
					S.loop(function(dt, t)
						if t > 1.7 then
							for b = 1, 4 do
								S.remove(bees[b])
							end
							return false
						end
						local come = math.min(1, t / 0.5)
						for b = 1, 4 do
							local ang = t * 7 + b * math.pi / 2
							local p = at + UP * (2.5 + 10 * (1 - come) + math.sin(t * 13 + b) * 0.4) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.6 + (1 - come) * 6)
							if bees[b].Parent then
								bees[b].CFrame = CFrame.new(p)
							end
						end
						return true
					end, 2)
					for n = 1, 2 do
						G.after(0.9 + (n - 1) * 0.4, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", at + UP * (4 + n), { tx = "PIC!", c = YEL, size = 0.7 })
							S.hit(u, at, 3, 4 * k, { knock = 5, fx = item.fx, bag = rec })
						end, "marmellata")
					end
				end
			end, "marmellata")
			G.after(3.3, function()
				for i = 1, N do
					if st.strip[i] and st.strip[i].Parent then
						S.fade(st.strip[i], 0.3)
					end
				end
			end, "marmellata")
		end,
	}
end
