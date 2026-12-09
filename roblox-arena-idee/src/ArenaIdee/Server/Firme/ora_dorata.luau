-- ORA DORATA (stella P, buff): ogni colpo tuo e degli amici cura, come sempre. In piu' arriva rasoterra il
-- sole del tardo pomeriggio, dorato e stanchissimo, con gli occhi a mezz'asta: "UFF... CHE GIORNATA...".
-- Cerca un posto per sedersi e sceglie... il nemico! (il cerchio e' l'avviso) "PLOF!": gli si siede sopra e
-- lo tiene fermo, "AAAH, L'ORA DORATA...", e mentre si gode il calduccio ti passa un po' di vita. Poi si
-- alza con una bella stiracchiata che spinge via tutti, "STIRACCHIATAAA!", e se ne va a tramontare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 195, 60)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local LID = Color3.fromRGB(230, 150, 40)

	local function sitDown(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4
		local R = 5
		local sun = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = cG, neon = true, life = L })
		local eyes, lids = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(50, 30, 10), life = L })
			lids[i] = S.part({ size = Vector3.new(1.1, 0.5, 0.3), color = item.colors[2] or LID, life = L })
		end
		local all = { sun, eyes[1], eyes[2], lids[1], lids[2] }
		-- pos = centro del sole, sq = schiacciato (seduto), sc = grandezza (stiracchiata)
		local st = { pos = P + d * 26 + UP * 3, sq = 0, sc = 1 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			local w = R * st.sc * (1 + st.sq * 0.35)
			local h = R * st.sc * (1 - st.sq * 0.35)
			sun.Size = Vector3.new(w, h, w)
			sun.CFrame = CFrame.new(st.pos)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local ep = st.pos - d * w * 0.46 + side * sx * 0.9 + UP * h * 0.12
				eyes[i].CFrame = CFrame.lookAt(ep, ep - d)
				lids[i].CFrame = CFrame.lookAt(ep + UP * 0.22, ep + UP * 0.22 - d) * CFrame.new(0, 0, -0.2)
			end
			return u.alive
		end, L)
		S.say(st.pos + UP * 4, "UFF... CHE GIORNATA...", cG, 0.9)
		S.anim(0.7, function(a)
			st.pos = (P + d * 26 + UP * 3):Lerp(P + UP * 9, S.ease.out(a))
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 14, { tx = "MI SIEDO UN ATTIMO...", c = cG, size = 0.8 })
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.5, function()
				S.anim(0.18, function(a)
					st.pos = (P + UP * 9):Lerp(P + UP * 3.6, a * a)
					st.sq = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "PLOF!", c = ORANGE, size = 1.3 })
					S.shake(P, 0.4)
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
					end
				end)
			end },
			{ 1.9, function()
				S.say(P + UP * 9, "AAAH, L'ORA DORATA...", cG, 0.9)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("tint", P + UP * 3, { c = cG, dur = 0.5 })
				local n = S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				if n > 0 then
					G.heal(u, 3 * k, u)
				end
				S.warn(P, 6.5, 0.6, c)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.sq = 1 - a
					st.sc = 1 + 0.35 * math.sin(a * math.pi)
					st.pos = P + UP * (3.6 + 2 * a)
				end)
				S.show("label", P + UP * 10, { tx = "STIRACCHIATAAA!", c = cG, size = 1.2 })
				S.show("ring", P + UP * 1, { c = cG, r = 6.5, n = 2, dur = 0.4 })
				S.hit(u, P, 6.5, 4 * k, { knock = 20, up = 6, fx = item.fx, bag = bag })
			end },
			{ 3.2, function()
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P - d * 4 + side * 18 - UP * 4, a)
				end)
			end },
			{ 3.6, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.25)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				sitDown(ps, item)
			end, "ora_dorata")
		end,
	}
end
