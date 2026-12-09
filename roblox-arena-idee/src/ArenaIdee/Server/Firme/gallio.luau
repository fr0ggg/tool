-- GALLIO (stella O, trap): le pozze argentate dove si scivola restano. In piu' sopra il nemico vola un
-- CUCCHIAINO d'argento gigante pronto a dargli una "CUCCHIAIATA!"... ma fa troppo caldo: "OH NO, MI
-- SCIOLGO!". Il manico si piega, gocciola "PLIP... PLOP..." e tutto il cucchiaio gli cola addosso in una
-- pozzanghera lucida dove si scivola (il cerchio e' l'avviso). Poi la pozza si raffredda, torna cucchiaio
-- di scatto sotto i suoi piedi e lo lancia in aria come una catapulta: "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local LIGHT = Color3.fromRGB(235, 238, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cS = item.colors[1] or SILVER
			local cL = item.colors[2] or LIGHT
			local c = G.fxColor(item.fx, cL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 4.5 * sz
				local L = 3.9
				local handle = S.part({ size = Vector3.new(0.6, 0.3, 6), color = cS, mat = "Metal", life = L })
				local bowl = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.8, 3.4), color = cS, mat = "Metal", life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cL, mat = "Metal", transp = 1, life = L })
				local drips = {}
				for i = 1, 3 do
					drips[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.6), color = cL, mat = "Metal", transp = 1, life = L })
				end
				-- at = dove sta il cucchiaio, bend = manico piegato, melt = squagliato (0..1), pr = raggio pozza, flip = catapulta
				local st = { at = G.pos(u) + UP * 5, bend = 0, melt = 0, pr = 0, flip = 0, solid = true }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					if not bowl.Parent then
						return false
					end
					if st.solid then
						local s = 1 - 0.85 * st.melt
						local base = CFrame.lookAt(st.at, st.at + d) * CFrame.Angles(-st.flip * 1.2, 0, 0)
						bowl.Size = Vector3.new(2.6 * (1 + st.melt), 0.8 * s, 3.4 * s)
						bowl.CFrame = base * CFrame.new(0, -st.melt * 1.5, -1.5)
						handle.Size = Vector3.new(0.6, 0.3, 6 * s + 0.2)
						handle.CFrame = base * CFrame.new(0, 0.2, 2.6 * s) * CFrame.Angles(-st.bend, 0, 0)
						if not st.leaving then
							bowl.Transparency = 0
							handle.Transparency = 0
						end
					else
						bowl.Transparency = 1
						handle.Transparency = 1
					end
					if st.pr > 0 then
						pool.Transparency = 0.1
						pool.Size = Vector3.new(0.2, st.pr * 2, st.pr * 2 * (1 + math.sin(t * 6) * 0.04))
						pool.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
					else
						pool.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				local from = st.at
				S.anim(0.4, function(a)
					st.at = from:Lerp(P + UP * 7, S.ease.out(a))
				end)
				S.say(P + UP * 6, "CUCCHIAIATA!", cS, 0.6)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, R, 1.4, c)
						S.say(P + UP * 7, "OH NO, MI SCIOLGO!", cL, 0.9)
						S.anim(1.1, function(a)
							st.bend = 0.9 * a
							st.melt = 0.5 * a
						end)
						for i = 1, 3 do
							G.after(0.25 * i, function()
								local dp = drips[i]
								if not dp.Parent then
									return
								end
								dp.Transparency = 0
								local s0 = st.at + Vector3.new(math.random() - 0.5, -1, math.random() - 0.5)
								S.fly(dp, s0, P + UP * 0.3, 0.35, 0, function()
									dp.Transparency = 1
									S.show("label", P + UP * 3, { tx = (i % 2 == 1) and "PLIP..." or "PLOP...", c = cL, size = 0.6 })
								end)
							end, "gallio goccia")
						end
					end },
					{ 1.6, function()
						local from2 = st.at
						S.anim(0.3, function(a)
							st.at = from2:Lerp(P + UP * 0.8, a * a)
							st.melt = 0.5 + 0.5 * a
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.solid = false
						st.pr = R
						S.show("label", P + UP * 5, { tx = "SPLOF!", c = cL, size = 1.3 })
						S.fx("pop", { c = cL, pos = P + UP * 0.5, r = R })
						S.hit(u, P, R, 7 * k, { knock = 4, slow = 1.6, fx = item.fx, bag = rec })
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 4, "SI RAFFREDDA...", cS, 0.6)
						S.warn(P, 3.5, 0.65, cS)
						S.anim(0.6, function(a)
							st.pr = R - (R - 1.5) * a
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.pr = 0
						st.solid = true
						st.melt = 0
						st.bend = 0
						st.at = P + UP * 0.6
						S.anim(0.2, function(a)
							st.flip = S.ease.back(a)
						end)
						S.show("label", P + UP * 6, { tx = "TAC!", c = cS, size = 1.4 })
						S.hit(u, P, 3.5, 6 * k, { knock = 14, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.3, function()
						st.leaving = true
						S.fade(handle, 0.4)
						S.fade(bowl, 0.4)
						S.remove(pool, 0.3)
					end },
				})
			end, "gallio")
		end,
	}
end
