-- PUGILE (stella E, arma): l'uno-due normale resta. Al primo colpo e poi ogni quattro alzi la guardia
-- ("SU LA GUARDIA!"): due guantoni saltellano davanti al tuo viso e schivi a destra e a sinistra (intanto
-- incassi meno). Sotto il nemico si accende il cerchio e i guantoni si illuminano: passo avanti e "GANCIO!",
-- un gancio largo che lo fa girare e barcollare a zig-zag con le stelline in testa. Poi "DING DING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 35, 40)
	local GLOW = Color3.fromRGB(255, 230, 120)

	local function hook(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local gc = G.fxColor(item.fx, GLOW)
		local dir = S.dir(u, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local gloves = {}
		for i = 1, 2 do
			gloves[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.5), color = c, life = 2.2 })
		end
		local st = { glow = false, swing = -1 }
		S.loop(function(dt, t)
			if not (u.alive and u.root and gloves[1].Parent) or t > 2 then
				return false
			end
			local bob = math.sin(t * 14) * 0.25
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local cf = u.root.CFrame * CFrame.new(s * 0.8, 1 + bob * s, -1.3)
				if st.swing >= 0 and i == 2 then
					local a = st.swing
					cf = u.root.CFrame * CFrame.Angles(0, 1.6 - a * 3.2, 0) * CFrame.new(0, 1, -2.6)
				end
				gloves[i].CFrame = cf
				gloves[i].Color = (st.glow and math.sin(t * 40) > 0) and gc or c
			end
			return true
		end, 2.2)
		S.say(u.model, "SU LA GUARDIA!", c, 0.8)
		G.buff(u, "armor", 0.4, 1.1)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		G.motion(u, "dash", right * 22, 0.14)
		local lock
		S.seq({
			{ 0.25, function()
				if u.alive then
					G.motion(u, "dash", -right * 22, 0.14)
				end
			end },
			{ 0.45, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 18)
				lock = e and S.ground(G.pos(e)) or S.front(u, 5, ps.aim)
				st.glow = true
				S.warn(lock, 3.6, 0.7, gc)
				S.show("label", lock + UP * 5, { tx = "!", c = gc })
			end },
			{ 0.95, function()
				if not (u.alive and lock) then
					return
				end
				local d = G.flatDir(G.pos(u), lock)
				local goal = lock - d * 2.6
				local from = S.ground(G.pos(u))
				if (goal - from).Magnitude > 1 then
					G.motion(u, "dash", (goal - from) / 0.18, 0.18)
				end
			end },
			{ 1.15, function()
				if not (u.alive and lock) then
					return
				end
				S.anim(0.18, function(a)
					st.swing = a
				end)
				S.show("label", lock + UP * 4, { tx = "GANCIO!", c = c, size = 1.2 })
				S.fx("swing", { c = gc, model = u.model, reach = 5, arc = 160 })
				local _, list = S.hit(u, lock, 3.6, 10 * k, { knock = 35, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					local e = list[i].u
					S.status(e, "confuse", 2.2, 1, u)
					S.show("glyphs", e, { tx = "*", c = gc, n = 5, mode = "spin", dur = 2 })
					-- barcolla a zig-zag
					local side = Vector3.new(-dir.Z, 0, dir.X)
					S.anim(1.6, function(a, dt)
						if e.alive then
							G.pull(e, side * math.sin(a * 18) * 9 * dt + dir * 2 * dt)
						end
					end)
				end
			end },
			{ 1.7, function()
				st.glow = false
				if u.alive then
					S.show("label", G.pos(u) + UP * 5, { tx = "DING DING!", c = GLOW, size = 0.8 })
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return hook(ps, item, w)
		end,
	}
end
