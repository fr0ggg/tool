-- MATERIA OSCURA (stella G, aura): la nube che ruba la vita resta. In piu' attorno a te girano sei grumi
-- quasi invisibili, si vedono solo come vetro che storce la luce. Volano dal nemico e gli girano attorno
-- stringendo il cerchio ("C'E' QUALCOSA QUI...?"), poi "COLLASSO!": si schiacciano tutti su di lui, lo
-- rallentano e la vita rubata torna da te in tre puntini viola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOID = Color3.fromRGB(40, 20, 60)
	local VIOLET = Color3.fromRGB(150, 70, 230)

	local function collapse(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local N = 6
		local lumps = {}
		for i = 1, N do
			lumps[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = VOID, mat = "Glass", transp = 0.7, life = 2.6 })
		end
		-- stato: centro, raggio e altezza dell'orbita (si spostano dal giocatore al nemico)
		local st = { center = G.pos(u), r = 3.5, y = 1.5, follow = true }
		S.loop(function(dt, t)
			if not lumps[1].Parent or t > 2.4 then
				return false
			end
			if st.follow and u.alive then
				st.center = G.pos(u)
			end
			for i = 1, N do
				local a = t * 5 + i * (2 * math.pi / N)
				if lumps[i].Parent then
					lumps[i].CFrame = CFrame.new(st.center + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (st.y + math.sin(t * 7 + i) * 0.4))
				end
			end
			return true
		end, 2.6)
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
				st.follow = false
				local from = st.center
				S.anim(0.35, function(a)
					st.center = from:Lerp(P, S.ease.inOut(a))
					st.r = 3.5 + 2.5 * a
				end, function()
					-- il cerchio si stringe: e' l'avviso
					S.warn(P, 5, 0.8, c)
					S.say(P + UP * 3, "C'E' QUALCOSA QUI...?", Color3.new(1, 1, 1), 0.8)
					S.fx("pulse", { pos = P, r = 5, c = c })
					S.anim(0.8, function(a)
						st.r = 6 - 4.8 * a * a
						st.y = 1.5 + a
					end)
				end)
				S.seq({ { 1.5, function()
					if not u.alive then
						return
					end
					for i = 1, N do
						S.remove(lumps[i])
					end
					S.show("label", P + UP * 5, { tx = "COLLASSO!", c = c, size = 1.2 })
					S.fx("vortex", { pos = P, r = 4, c = VOID, time = 0.6 })
					S.shake(P, 0.8)
					local before = bag.sceneDmg or 0
					S.hit(u, P, 5, 11 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
					local stolen = (bag.sceneDmg or 0) - before
					if stolen <= 0 then
						return
					end
					-- la vita rubata torna indietro in tre puntini
					for i = 1, 3 do
						local dot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1 })
						S.fly(dot, P + UP * 2, G.pos(u), 0.45 + i * 0.08, 4, function()
							S.remove(dot)
							if i == 3 and u.alive then
								G.heal(u, stolen * 0.6, u)
							end
						end)
					end
				end } })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			collapse(ps, item)
		end,
	}
end
