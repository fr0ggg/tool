-- INVOLTINO PRIMAVERA (stella S, throw): il lancio croccante che scoppia resta. In piu' accanto al nemico
-- atterra in piedi un INVOLTINO gigante che si apre come un fiore: le quattro falde di sfoglia si piegano
-- all'indietro a petalo, "SI SROTOLA...", e dentro il ripieno freme (il cerchio e' l'avviso). Poi
-- "PRIMAVERA!": un mazzo di bastoncini di carota, porro e germogli schizza su da sotto i suoi piedi come una
-- fontana e lo lancia in aria; le verdurine ricadono tutt'attorno, "CROC CROC!", e lo rallentano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(215, 160, 70)
	local CARROT = Color3.fromRGB(255, 140, 40)
	local LEEK = Color3.fromRGB(120, 200, 90)
	local SPROUT = Color3.fromRGB(245, 240, 210)
	local VEG = { CARROT, LEEK, SPROUT, CARROT, LEEK, SPROUT, CARROT, LEEK }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or GOLD
				local cG = item.colors[3] or LEEK
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Rr = P - d * 3.2
				local L = 3.8
				local core = S.part({ shape = "Cylinder", size = Vector3.new(5, 2, 2), color = Color3.fromRGB(230, 200, 120), life = L })
				local flaps = {}
				for i = 1, 4 do
					local an = i * math.pi / 2
					flaps[i] = { o = Vector3.new(math.cos(an), 0, math.sin(an)), p = S.part({ size = Vector3.new(1.9, 5.2, 0.25), color = cR, mat = "Fabric", life = L }) }
				end
				local st = { pos = G.pos(u) + UP * 4, open = 0, shake = 0 }
				S.loop(function(dt, tt)
					if not core.Parent then
						return false
					end
					local wob = Vector3.new(math.sin(tt * 40), 0, math.cos(tt * 37)) * 0.12 * st.shake
					core.CFrame = CFrame.new(st.pos + UP * 2.5 + wob) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						local f = flaps[i]
						local tg = Vector3.new(-f.o.Z, 0, f.o.X)
						local v = UP * math.cos(st.open) + f.o * math.sin(st.open)
						local hinge = st.pos + f.o * 1.05
						f.p.CFrame = CFrame.fromMatrix(hinge + v * 2.6, tg, v)
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.pos = (G.pos(u) + UP * 4):Lerp(Rr, a) + UP * (6 * a * (1 - a))
				end, function()
					S.fx("thud", { pos = Rr, r = 2 })
					S.say(Rr + UP * 7, "SI SROTOLA...", cR, 0.9)
					S.anim(0.4, function(a)
						st.open = 1.25 * S.ease.back(a)
					end)
					st.shake = 1
				end)
				S.warn(P, 3.5, 1.1, CARROT)
				S.seq({
					{ 1.2, function()
						st.shake = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRIMAVERA!", c = cG, size = 1.3 })
						S.show("confetti", P + UP * 6, { c = CARROT, c2 = cG, n = 12 })
						S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 22, bag = rec })
						for i = 1, #VEG do
							local an = i * math.pi * 2 / #VEG
							local o = Vector3.new(math.cos(an), 0, math.sin(an))
							local stick = S.part({ size = Vector3.new(0.35, 2.4, 0.35), color = VEG[i], life = 2 })
							local top = P + o * 1.5 + UP * (9 + (i % 3))
							local land = S.ground(P + o * 4.5) + UP * 0.3
							S.fly(stick, P + UP, top, 0.45, 0, function()
								S.fly(stick, top, land, 0.6, 1, nil, 1)
							end)
							S.fade(stick, 1.9)
						end
					end },
					{ 1.6, function()
						S.warn(P, 5, 0.65, cG)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CROC CROC!", c = CARROT, size = 0.9 })
						S.hit(u, P, 5, 3 * k, { knock = 0, slow = 1.5, bag = rec })
					end },
					{ 2.8, function()
						S.fade(core, 0.4)
						for i = 1, 4 do
							S.fade(flaps[i].p, 0.4)
						end
					end },
				})
			end, "involtino_primavera")
		end,
	}
end
