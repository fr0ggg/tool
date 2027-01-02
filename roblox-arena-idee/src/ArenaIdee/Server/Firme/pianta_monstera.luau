-- MONSTERA (stella Q, summon): la pianta del salotto e' cresciuta troppo e vuole uscire! Davanti a te salta
-- fuori una MONSTERA gigante nel suo vaso con gli occhietti, "SALOTTO TROPPO STRETTO!", che arriva saltellando dal nemico.
-- Apre le foglione sopra di lui come un ombrellone: per terra si accendono le macchie di sole che passano
-- dai buchi delle foglie (sono l'avviso). "SCROLLATINA!": le foglie si scuotono e le gocce d'acqua gli
-- piovono addosso. Poi un saltello di gioia proprio su di lui, "TUMP!", e saluta con una foglia: "CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POT = Color3.fromRGB(205, 110, 70)
	local LEAF = Color3.fromRGB(40, 130, 60)
	local VEIN = Color3.fromRGB(130, 200, 110)
	local SUN = Color3.fromRGB(255, 240, 150)
	local NL = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cL = item.colors[1] or LEAF
			local cV = item.colors[2] or VEIN
			local c = G.fxColor(item.fx, SUN)
			local L = 4.4
			local pot = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3.2, 3.2), color = POT, life = L })
			local soil = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.9, 2.9), color = Color3.fromRGB(90, 60, 40), life = L })
			local eyes, leaves, veins = {}, {}, {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(30, 30, 30), life = L })
			end
			for i = 1, NL do
				leaves[i] = S.part({ size = Vector3.new(2.8, 0.15, 3.6), color = cL, life = L })
				veins[i] = S.part({ size = Vector3.new(0.25, 0.18, 3), color = cV, life = L })
			end
			local f = S.dir(u)
			if f.Magnitude < 0.1 then
				f = dir
			end
			local st = { pos = S.ground(G.pos(u) + f * 5), f = f, hop = 0, s = 0.2, open = 0, shake = 0, wave = 0 }
			S.loop(function(dt, t)
				if not pot.Parent then
					return false
				end
				local s = st.s
				local B = CFrame.lookAt(st.pos, st.pos + st.f) * CFrame.new(0, st.hop, 0)
				pot.Size = Vector3.new(2.6 * s, 3.2 * s, 3.2 * s)
				pot.CFrame = B * CFrame.new(0, 1.3 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
				soil.CFrame = B * CFrame.new(0, 2.55 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 2 do
					eyes[i].CFrame = B * CFrame.new((i - 1.5) * 1.1 * s, 1.6 * s, -1.55 * s)
				end
				local T = B * CFrame.new(0, (2.6 + 1.5 * st.open) * s, 0)
				for i = 1, NL do
					local yaw = (i - 3) * (1.1 - 0.75 * st.open)
					local pitch = 0.8 - 0.85 * st.open + math.sin(t * 28 + i) * 0.15 * st.shake
					if i == NL then
						pitch = pitch + st.wave * math.sin(t * 9) * 0.6
					end
					local len = (3.6 + 1.6 * st.open) * s
					local cf = T * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, -len / 2 - 0.4)
					leaves[i].Size = Vector3.new(2.8 * s * (1 + 0.3 * st.open), 0.15, len)
					leaves[i].CFrame = cf
					veins[i].Size = Vector3.new(0.25, 0.18, len * 0.85)
					veins[i].CFrame = cf * CFrame.new(0, 0.03, 0)
				end
				return S.alive(rec)
			end, L)
			S.anim(0.3, function(a)
				st.s = 0.2 + 0.8 * S.ease.back(a)
			end)
			S.say(st.pos + UP * 7, "SALOTTO TROPPO STRETTO!", cL, 0.6)
			-- saltella fino al nemico
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (st.pos + f * 12))
				local d = G.flatDir(st.pos, P)
				if d.Magnitude < 0.1 then
					d = f
				end
				st.f = d
				local from = st.pos
				local to = S.ground(P - d * 3.5)
				for j = 1, 3 do
					G.after((j - 1) * 0.28, function()
						local a0, a1 = from:Lerp(to, (j - 1) / 3), from:Lerp(to, j / 3)
						S.anim(0.26, function(a)
							st.pos = a0:Lerp(a1, a)
							st.hop = 1.6 * math.sin(a * math.pi)
						end, function()
							S.fx("thud", { pos = st.pos, r = 1.5 })
						end)
					end, "monstera salto")
				end
				-- l'ombrellone con le macchie di sole
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = S.ground((e and e.alive) and G.pos(e) or P)
					S.say(st.pos + UP * 9, "CHE BELL'OMBRA!", cL, 0.6)
					S.anim(0.3, function(a)
						st.open = S.ease.out(a)
					end)
					S.warn(P, 4, 0.8, c)
					for j = 1, 5 do
						local a = j * 2 * math.pi / 5 + 0.4
						local r = (j % 2 == 0) and 2.6 or 1.2
						local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * 0.12
						S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.6, 1.6), cf = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2), color = SUN, neon = true, transp = 0.35, life = 1 })
					end
				end, "monstera ombrellone")
				G.after(1.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.shake = 1
					S.show("label", P + UP * 8, { tx = "SCROLLATINA!", c = cV, size = 1 })
					for j = 1, 6 do
						local q = P + Vector3.new(math.cos(j), 0, math.sin(j)) * (j % 3) * 1.2
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = Color3.fromRGB(110, 190, 255), mat = "Glass", cf = CFrame.new(q + UP * 6), life = 0.5 })
						S.fly(drop, q + UP * 6, q + UP * 0.3, 0.25, 0)
					end
					S.hit(u, P, 4, 5 * k, { slow = 1.2, fx = item.fx, bag = rec })
				end, "monstera gocce")
				G.after(2.0, function()
					st.shake = 0
					P = S.ground((e and e.alive) and G.pos(e) or P)
					S.warn(P, 4, 0.75, c)
					S.say(st.pos + UP * 9, "SALTELLO DI GIOIA!", cL, 0.6)
					local a0 = st.pos
					S.anim(0.7, function(a)
						st.open = 1 - a
						st.pos = a0:Lerp(P, a)
						st.hop = 5 * math.sin(a * math.pi)
					end)
				end, "monstera salta")
				G.after(2.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TUMP!", c = POT, size = 1.3 })
					S.fx("quake", { pos = P, r = 4 })
					S.hit(u, P, 4, 8 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
				end, "monstera tump")
				G.after(3.1, function()
					st.wave = 1
					S.say(st.pos + UP * 8, "CIAO!", cL, 0.6)
				end, "monstera ciao")
				G.after(3.7, function()
					S.anim(0.4, function(a)
						st.s = 1 - 0.8 * a
					end, function()
						S.remove(pot)
						S.remove(soil)
						for i = 1, 2 do
							S.remove(eyes[i])
						end
						for i = 1, NL do
							S.remove(leaves[i])
							S.remove(veins[i])
						end
					end)
					S.show("sparkle", st.pos + UP * 3, { c = cV, n = 6 })
				end, "monstera via")
			end, "monstera")
		end,
	}
end
