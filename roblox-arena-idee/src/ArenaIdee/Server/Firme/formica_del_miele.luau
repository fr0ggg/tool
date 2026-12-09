-- FORMICA DEL MIELE (stella R, buff): una leccata di miele e torni come nuovo, come sempre. In piu' la formica
-- col pancione si gonfia di miele come un PALLONCINO, "PANCIA PIENA!", e vola appesa al suo filo fino sopra
-- il nemico. Lascia cadere tre gocce dorate e appiccicose (il cerchio e' l'avviso), poi "BOING!": scende di
-- pancia e gli rimbalza in testa come una palla. Torna da te saltellando e ti offre un sorsetto: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HONEY = Color3.fromRGB(250, 180, 40)
	local BROWN = Color3.fromRGB(110, 65, 30)

	local function balloon(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or HONEY
		local cA = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, cH)
		local L = 3.6
		local O = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local ant = S.prop("bug", "ant", { cA, cA }, 1.4)
		S.remove(ant, L)
		local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cH, mat = "Glass", transp = 0.15, life = L })
		local shine = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.new(1, 1, 1), neon = true, life = L })
		local cord = S.part({ size = Vector3.new(0.08, 3, 0.08), color = Color3.fromRGB(240, 240, 240), life = L })
		-- pos = dove sta la pancia, r = quanto e' gonfia
		local st = { pos = O + side * 3 + UP * 1.5, r = 1 }
		S.loop(function(dt, t)
			if not (belly.Parent and u.alive) then
				return false
			end
			local bob = math.sin(t * 4) * 0.25
			local p = st.pos + UP * bob
			belly.Size = Vector3.new(st.r, st.r, st.r)
			belly.CFrame = CFrame.new(p)
			shine.CFrame = CFrame.new(p + (UP - d) * st.r * 0.3)
			cord.CFrame = CFrame.new(p - UP * (st.r * 0.5 + 1.5)) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.15)
			S.place(ant, CFrame.lookAt(p + d * (st.r * 0.5 + 0.6), p + d * 4))
			return true
		end, L)
		S.say(belly, "PANCIA PIENA!", cH, 0.7)
		S.anim(0.5, function(a)
			st.r = 1 + 2.6 * S.ease.back(a)
		end)
		-- vola come un palloncino sopra il nemico
		local top = P + UP * 9
		G.after(0.5, function()
			local from = st.pos
			S.anim(0.6, function(a)
				st.pos = from:Lerp(top, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 2
			end)
			S.warn(P, 3.6, 0.65, c)
		end, "formica vola")
		-- tre gocce appiccicose
		for i = 1, 3 do
			G.after(1 + (i - 1) * 0.25, function()
				if not u.alive then
					return
				end
				local Q = P + side * ((i - 2) * 1.6)
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cH, mat = "Glass", life = 0.5, cf = CFrame.new(top - UP * 2) })
				S.fly(drop, top - UP * 2, Q + UP * 0.4, 0.25, 0, function()
					S.remove(drop)
					S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.2, 2.2), color = cH, mat = "Glass", transp = 0.2, life = 2, cf = CFrame.new(Q + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
					S.show("label", Q + UP * 3, { tx = "PLIC!", c = cH, size = 0.6 })
					S.hit(u, Q, 2, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end)
			end, "formica goccia")
		end
		-- BOING: scende di pancia
		G.after(1.75, function()
			if not u.alive then
				return
			end
			P = e.alive and S.ground(G.pos(e)) or P
			S.warn(P, 3.8, 0.65, c)
			S.say(belly, "ATTENTI SOTTO!", cA, 0.5)
		end, "formica avviso")
		G.after(2.15, function()
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(P + UP * (st.r * 0.5), a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BOING!", c = cH, size = 1.3 })
				S.fx("pop", { c = cH, pos = P + UP, r = 3 })
				S.hit(u, P, 3.8, 8 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
				S.anim(0.55, function(a)
					st.r = 3.6 - 1.4 * a
					st.pos = (P + UP * 2):Lerp(G.pos(u) + side * 3 + UP * 1.5, a) + UP * math.sin(a * math.pi) * 6
				end)
			end)
		end, "formica boing")
		G.after(3, function()
			if not u.alive then
				return
			end
			S.say(u.model, "GNAM, MIELE!", cH, 0.6)
			G.heal(u, 6, u)
			S.fx("heal", { amt = 6, pos = G.pos(u) + UP * 2 })
			S.fade(belly, 0.4)
			S.fade(shine, 0.4)
			S.fade(cord, 0.4)
			S.fade(ant, 0.4)
		end, "formica gnam")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				balloon(ps, item)
			end, "formica_del_miele")
		end,
	}
end
