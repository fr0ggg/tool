-- TRAMONTO (stella J, movimento): sparisci nella luce del crepuscolo e ricompari piu' in la' come sempre.
-- In piu' il sole tramonta... proprio sul nemico! Una grossa palla arancione scende dal cielo alle sue
-- spalle e affonda nel terreno sotto i suoi piedi come una moneta rovente nell'acqua: "SFRIIII!". Cala la
-- sera viola, "ORA DI NANNA...", e lui si addormenta un attimo. Poi dal cielo gli cade in testa una
-- sveglia che squilla: "DRIIIN!", buongiorno a calci.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 130, 40)
	local DUSK = Color3.fromRGB(150, 80, 200)
	local BELL = Color3.fromRGB(220, 50, 50)

	local function sera(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or SUN)
		local violet = item.colors[2] or DUSK
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local sun = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = c, neon = true, life = 2 })
		local st = { lock = false }
		S.say(u.model, "CHE BEL TRAMONTO...", c, 0.9)
		-- il sole scende alle sue spalle seguendolo; a meta' discesa si ferma la mira (cerchio) e affonda li'
		S.anim(1.0, function(a)
			if not st.lock then
				if e.alive then
					P = S.ground(G.pos(e))
				end
				if a >= 0.42 then
					st.lock = true
					S.warn(P, 5, 0.58, c)
				end
			end
			local from = P + d * 8 + UP * 20
			if sun.Parent then
				sun.CFrame = CFrame.new(from:Lerp(P + UP * R * 0.6, S.ease.inOut(a)))
			end
		end)
		local hitList = {}
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SFRIIII!", c = c, size = 1.2 })
				S.show("smoke", P + UP * 1, { c = Color3.fromRGB(240, 240, 240), n = 8 })
				local n, list = S.hit(u, P, 5, 6 * k, { knock = 6, up = 4, burn = 1.5, fx = item.fx, bag = bag })
				hitList = list
				-- il sole affonda nel terreno
				local p0 = P + UP * R * 0.6
				S.anim(0.6, function(a)
					if sun.Parent then
						sun.CFrame = CFrame.new(p0 - UP * (R * 1.8 * a))
					end
				end, function()
					S.remove(sun)
				end)
				S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2.4, R * 2.4), color = violet, neon = true, transp = 0.5, life = 1.6,
					cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "ORA DI NANNA...", violet, 0.9)
				for i = 1, #hitList do
					local t = hitList[i].u
					if t.alive then
						S.status(t, "sleep", 1)
						S.show("tint", t, { c = violet, dur = 1 })
						S.show("glyphs", t, { tx = "Z", c = violet, n = 4 })
					end
				end
				S.show("sparkle", P + UP * 8, { c = Color3.fromRGB(255, 250, 200), n = 6 })
			end },
			-- la sveglia cade dal cielo (avviso)
			{ 1.9, function()
				if not (u.alive and e.alive) then
					return
				end
				local Q = S.ground(G.pos(e))
				S.warn(Q, 5, 0.6, BELL)
				local clock = S.prop("clock", "alarm", { BELL, Color3.fromRGB(250, 240, 220) }, 2.2)
				S.remove(clock, 1.6)
				S.fly(clock, Q + UP * 14, Q + UP * 3.2, 0.6, 0, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 7, { tx = "DRIIIN!", c = BELL, size = 1.3 })
					S.shake(Q, 0.7)
					S.hit(u, Q, 5, 6 * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
					if clock.Parent then
						S.spin(clock, 3, 0.5, "z")
						S.fade(clock, 0.7)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- il teletrasporto deve prima finire: il nemico si sceglie dopo un attimo
			G.after(0.3, function()
				sera(ps, item)
			end, "tramonto")
		end,
	}
end
