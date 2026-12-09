-- BUSTINA DI SEMI (stella Q, trap): i semi che legano le gambe restano. In piu' accanto al nemico atterra una
-- bustina gigante con la foto di una CAROTA enorme. Si strappa, "STRAPP!", e ne esce un solo semino che si
-- pianta sotto di lui: spunta un ciuffetto minuscolo, "TUTTO QUI?", che gli pizzica le caviglie. Ma la terra
-- trema (il cerchio e' l'avviso) e "COME IN FOTO!": dal terreno schizza fuori la carota gigante e lo lancia
-- in aria. Poi la carota ricade di traverso, "TONF!", sulla striscia segnata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 235, 150)
	local ORANGE = Color3.fromRGB(250, 130, 30)
	local LEAF = Color3.fromRGB(70, 170, 60)
	local SEED = Color3.fromRGB(140, 100, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[2] or PAPER
			local cL = item.colors[1] or LEAF
			local c = G.fxColor(item.fx, ORANGE)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = S.ground(P + side * 4)
				local L = 4
				-- la bustina con la foto della carota
				local bag0 = S.part({ size = Vector3.new(3, 4, 0.3), color = cP, life = L })
				local pic = S.part({ size = Vector3.new(0.9, 2, 0.1), color = ORANGE, life = L })
				local picTop = S.part({ size = Vector3.new(1.2, 0.5, 0.1), color = cL, life = L })
				local tab = S.part({ size = Vector3.new(3, 0.5, 0.32), color = cP, life = L })
				local seed = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = SEED, transp = 1, life = L })
				local sprout = S.part({ size = Vector3.new(0.5, 0.15, 0.25), color = cL, transp = 1, life = L })
				-- la carota (larga in alto, punta in basso) con il ciuffo
				local car, tuft = {}, {}
				local sz = { 2.6, 2, 1.3, 0.6 }
				for i = 1, 4 do
					car[i] = S.part({ size = Vector3.new(sz[i], 1.6, sz[i]), color = ORANGE, life = L })
				end
				for i = 1, 3 do
					tuft[i] = S.part({ size = Vector3.new(0.35, 2.2, 0.35), color = cL, life = L })
				end
				local st = { bag = Q + UP * 20, tabOff = 0, carY = -8, tip = 0 }
				S.loop(function(dt, t)
					if not bag0.Parent then
						return false
					end
					local bcf = CFrame.lookAt(st.bag, st.bag - side) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.05)
					bag0.CFrame = bcf
					pic.CFrame = bcf * CFrame.new(0, -0.3, -0.2) * CFrame.Angles(0, 0, 0.25)
					picTop.CFrame = bcf * CFrame.new(-0.25, 0.9, -0.2)
					tab.CFrame = bcf * CFrame.new(st.tabOff, 2.25 + st.tabOff * 0.5, 0) * CFrame.Angles(0, 0, st.tabOff * 0.6)
					-- la carota: cresce dal basso e poi cade di lato (perno alla base)
					local F = CFrame.new(P + UP * st.carY) * CFrame.fromAxisAngle(side, -st.tip)
					for i = 1, 4 do
						car[i].CFrame = F * CFrame.new(0, 7 - i * 1.5, 0)
					end
					for i = 1, 3 do
						tuft[i].CFrame = F * CFrame.new(0, 8.3, 0) * CFrame.Angles(0, i * 2.1, 0.35 + math.sin(t * 8 + i) * 0.08)
					end
					return true
				end, L)
				local from = st.bag
				S.anim(0.4, function(a)
					st.bag = from:Lerp(Q + UP * 2.1, S.ease.out(a))
				end, function()
					S.fx("thud", { pos = Q, r = 2 })
				end)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "STRAPP!", c = cP, size = 1 })
						S.anim(0.4, function(a)
							st.tabOff = a * 3
						end, function()
							S.fade(tab, 0.3)
						end)
						seed.Transparency = 0
						local s0 = Q + UP * 4.3
						S.anim(0.4, function(a)
							seed.CFrame = CFrame.new(s0:Lerp(P + UP * 0.3, a) + UP * math.sin(a * math.pi) * 3)
						end)
						S.warn(P, 2.6, 0.6, c)
					end },
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						seed.Transparency = 1
						sprout.Transparency = 0
						sprout.CFrame = CFrame.new(P + UP * 0.4)
						S.show("label", P + UP * 4, { tx = "PIC!", c = cL, size = 0.8 })
						S.say(P + UP * 5, "TUTTO QUI?", cL, 0.6)
						S.hit(u, P, 2.6, 3 * k, { knock = 1, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.3, function() G.report("DBG1.3", tostring(rec.alive) .. tostring(u.alive))
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.4, 0.8, c)
						S.shake(P, 0.5)
						S.show("smoke", P, { c = SEED, n = 6 })
					end },
					{ 2.1, function() G.report("DBG2.1", tostring(rec.alive) .. tostring(u.alive))
						if not (S.alive(rec) and u.alive) then
							return
						end
						sprout.Transparency = 1
						S.anim(0.25, function(a)
							st.carY = -8 + 8.2 * S.ease.back(a)
						end)
						S.say(P + UP * 11, "COME IN FOTO!", ORANGE, 0.8)
						S.fx("uproot", { pos = P, r = 3 })
						S.hit(u, P, 3.4, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.warn(P + d * 4, 3.8, 0.6, c)
					end },
					{ 3.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.tip = (math.pi / 2) * a * a
						end, function()
							S.show("label", P + d * 5 + UP * 4, { tx = "TONF!", c = ORANGE, size = 1.2 })
							S.fx("thud", { pos = P + d * 5, r = 3 })
						end)
						S.line(u, P, P + d * 8.5, 2.4, 4 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.6, function()
						for _, p in ipairs({ bag0, pic, picTop, tab, seed, sprout }) do
							S.fade(p, 0.35)
						end
						for i = 1, 4 do
							S.fade(car[i], 0.35)
						end
						for i = 1, 3 do
							S.fade(tuft[i], 0.35)
						end
					end },
				})
			end, "bustina_semi")
		end,
	}
end
