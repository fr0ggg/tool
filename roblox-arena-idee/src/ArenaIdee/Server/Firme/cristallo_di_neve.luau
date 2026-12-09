-- CRISTALLO DI NEVE (stella P, throw): il fiocco tagliente lanciato come una stellina resta. In piu', non
-- piu' di una volta ogni pochi secondi, sopra il nemico si forma un CRISTALLO GIGANTE che cresce sotto gli
-- occhi di tutti: prima i sei bracci, poi da ogni braccio spuntano i rametti, "CRIC... CRIC...", ogni volta
-- diversi: "UNICO AL MONDO!". Finito, si mette piatto e cala sul nemico come uno stampino (il cerchio e'
-- l'avviso): "CLIC!", e lo chiude in un prisma di ghiaccio a sei facce, che poco dopo va in frantumi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local GAP = 3.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local ps = rec.ps
			if G.now() < (ps.cristalloT or 0) then
				rec.life = 0.5
				rec.expires = G.now() + 0.5
				return
			end
			ps.cristalloT = G.now() + GAP
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local k = S.mul(item)
			local cI = item.colors[1] or ICE
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cI)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local face = G.flatDir(P, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local L = 3.4
				-- rametti diversi a ogni cristallo (ma uguali sui sei bracci, come nei fiocchi veri)
				local bAt = { 0.35 + math.random() * 0.15, 0.6 + math.random() * 0.2 }
				local bLen = { 0.9 + math.random() * 0.6, 0.5 + math.random() * 0.5 }
				local bAng = math.rad(45 + math.random() * 20)
				local hub = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = cW, neon = true, life = L })
				local arms, br = {}, {}
				for i = 1, 6 do
					arms[i] = S.part({ size = Vector3.new(0.35, 3.6, 0.35) * sz, color = cI, mat = "Glass", transp = 0.15, life = L })
					for j = 1, 4 do
						br[#br + 1] = S.part({ size = Vector3.new(0.25, 1, 0.25) * sz, color = cW, mat = "Glass", transp = 0.1, life = L })
					end
				end
				-- grow = bracci, twig = rametti, flat = 0 in piedi / 1 piatto, y = altezza, spin = giro
				local st = { grow = 0, twig = 0, flat = 0, y = 9, spin = 0, C = P }
				S.loop(function(dt, t)
					if not hub.Parent then
						return false
					end
					st.spin = st.spin + dt * (1.2 + st.flat * 3)
					st.C = st.C:Lerp(P, math.min(1, dt * 8))
					local C = st.C + UP * (st.y + 1)
					local base = CFrame.lookAt(C, C + face) * CFrame.Angles(-st.flat * math.pi / 2, 0, 0) * CFrame.Angles(0, 0, st.spin)
					hub.CFrame = base
					local R = 3.6 * sz * st.grow
					for i = 1, 6 do
						local ac = base * CFrame.Angles(0, 0, i * math.pi / 3)
						arms[i].Size = Vector3.new(0.35 * sz, math.max(0.05, R), 0.35 * sz)
						arms[i].CFrame = ac * CFrame.new(0, R / 2, 0)
						for j = 1, 4 do
							local b = br[(i - 1) * 4 + j]
							local which = (j <= 2) and 1 or 2
							local sx = (j % 2 == 0) and 1 or -1
							local len = math.max(0.05, bLen[which] * 3.6 * sz * 0.4 * st.twig)
							b.Size = Vector3.new(0.25 * sz, len, 0.25 * sz)
							b.CFrame = ac * CFrame.new(0, R * bAt[which], 0) * CFrame.Angles(0, 0, sx * bAng) * CFrame.new(0, len / 2, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(P + UP * 14, "CRIC...", cW, 0.5)
				S.seq({
					{ 0.5, function()
						S.anim(0.5, function(a)
							st.twig = S.ease.out(a)
						end)
						S.say(P + UP * 14, "CRIC... CRIC...", cW, 0.5)
						S.show("sparkle", P + UP * 10, { c = cW, n = 8 })
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 14, { tx = "UNICO AL MONDO!", c = c, size = 1.1 })
						S.anim(0.4, function(a)
							st.flat = S.ease.inOut(a)
						end)
					end },
					{ 1.1, function()
						-- mira bloccata qui: da ora il cerchio resta fermo fino al colpo
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 4.5 * sz, 0.65, c)
					end },
					{ 1.55, function()
						S.anim(0.2, function(a)
							st.y = 9 * (1 - a * a) + 0.2 * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "CLIC!", c = c, size = 1.3 })
							S.fx("nova", { c = c, pos = P, r = 4.5 * sz })
							S.hit(u, P, 4.5 * sz, 8 * k, { knock = 0, freeze = 1.2, fx = item.fx, bag = rec })
							for i = 1, 6 do
								local a = i * math.pi / 3
								local wp = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 * sz + UP * 2.6
								S.part({ size = Vector3.new(3.2 * sz, 5.2, 0.3), cf = CFrame.lookAt(wp, P + UP * 2.6), color = cI, mat = "Glass", transp = 0.45, life = 1.3 })
							end
						end)
					end },
					{ 3.0, function()
						if not S.alive(rec) then
							return
						end
						S.show("props", P + UP * 2.5, { mode = "wedge", c = cI, c2 = cW, n = 12, size = 0.5 })
						S.show("label", P + UP * 5, { tx = "CRAC!", c = cW, size = 0.9 })
						S.fade(hub, 0.3)
						for i = 1, 6 do
							S.fade(arms[i], 0.3)
						end
						for i = 1, #br do
							S.fade(br[i], 0.3)
						end
					end },
				})
			end, "cristallo_di_neve")
		end,
	}
end
