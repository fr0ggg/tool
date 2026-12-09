-- SCUDO A CUPOLA (stella H, shield): la cupola che protegge te e gli amici vicini resta. In piu' in cima
-- alla cupola spunta una torretta da OSSERVATORIO: lo sportello si apre di lato, esce un telescopio che
-- si gira verso il nemico e punta in alto ("AVVISTATO!"). Sul nemico si accende il cerchio, poi "PUM!":
-- dal telescopio parte una cometa che sale ad arco e ricade proprio li', "SBAM!". Due comete, poi il
-- telescopio rientra e lo sportello si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOME = Color3.fromRGB(235, 240, 250)
	local BRASS = Color3.fromRGB(200, 160, 70)
	local STAR = Color3.fromRGB(255, 240, 150)

	local function observatory(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(80, 230, 255))
		local center = G.pos(u) - UP * 2.5
		local top = center + UP * (11 * math.sqrt(item.size or 1) - 1)
		local st = { aim = S.dir(u, ps.aim), open = 0, ext = 0 }
		local turret = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = DOME, mat = "Metal", life = 5 })
		turret.CFrame = CFrame.new(top)
		local door = S.part({ size = Vector3.new(1.6, 3.2, 0.3), color = c, neon = true, life = 5 })
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.9, 0.9), color = BRASS, mat = "Metal", life = 5 })
		local function draw()
			local look = (st.aim + UP * 1.1).Unit
			local fl = S.face(top, st.aim)
			if door.Parent then
				door.CFrame = fl * CFrame.new(st.open * 1.8, 0.4, -2)
			end
			if tube.Parent then
				local base = top + look * (st.ext * 2.4 - 0.6)
				tube.CFrame = CFrame.lookAt(base, base + look) * CFrame.Angles(0, math.pi / 2, 0)
				tube.Transparency = (st.ext < 0.05) and 1 or 0
			end
		end
		draw()
		S.show("label", top + UP * 3, { tx = "OSSERVATORIO", c = c, size = 0.8 })
		S.anim(0.5, function(a)
			st.open = a
			draw()
		end, function()
			S.anim(0.4, function(a)
				st.ext = a
				draw()
			end)
		end)
		local function comet(n)
			if not (u.alive and turret.Parent) then
				return
			end
			local e = S.enemy(u, 60)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(top, P)
			if d.Magnitude > 0.5 then
				local from = st.aim
				S.anim(0.25, function(a)
					st.aim = from:Lerp(d, a)
					if st.aim.Magnitude > 0.01 then
						st.aim = st.aim.Unit
					end
					draw()
				end)
			end
			S.say(turret, n == 1 and "AVVISTATO!" or "ANCORA UNA!", c, 0.6)
			S.warn(P, 5, 1.05, STAR)
			S.show("spot", P, { c = STAR, r = 5, dur = 1 })
			G.after(0.35, function()
				if not (u.alive and tube.Parent) then
					return
				end
				local mouth = tube.Position + (st.aim + UP * 1.1).Unit * 2
				S.show("label", mouth + UP * 2, { tx = "PUM!", c = BRASS, size = 0.9 })
				S.fx("muzzle", { c = STAR, pos = mouth })
				st.ext = 0.75
				draw()
				S.anim(0.2, function(a)
					st.ext = 0.75 + 0.25 * a
					draw()
				end)
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = STAR, neon = true, life = 0.8 })
				S.fly(ball, mouth, P + UP * 0.8, 0.7, 14, function()
					S.remove(ball)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SBAM!", c = STAR, size = 1.2 })
					S.show("sparkle", P + UP * 2, { c = STAR, n = 12 })
					S.boom(u, P, 5, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = bag, c = STAR })
				end)
			end, "cupola")
		end
		G.after(0.9, function()
			comet(1)
		end, "cupola")
		G.after(2.5, function()
			comet(2)
		end, "cupola")
		G.after(4, function()
			S.anim(0.4, function(a)
				st.ext = 1 - a
				st.open = 1 - a
				draw()
			end, function()
				S.fade(turret, 0.4)
				S.fade(door, 0.4)
				S.remove(tube)
			end)
		end, "cupola")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			observatory(ps, item)
		end,
	}
end
