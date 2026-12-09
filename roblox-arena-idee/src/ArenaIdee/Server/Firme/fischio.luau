-- FISCHIO (stella K, force): il fischio acutissimo che spazza via resta. Al primo colpo e poi ogni quattro
-- davanti al nemico si pianta per terra una GIRANDOLA gigante bianca e azzurra. Tu fischi "FIUUU!", le
-- note volano verso di lei e la girandola gira sempre piu' forte ("FRRRR!", folata che spinge; il cerchio
-- e' l'avviso). Al fischio piu' acuto si stacca dal bastoncino e vola girando addosso al nemico: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(110, 190, 255)
	local STICK = Color3.fromRGB(200, 160, 100)

	local function pinwheel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or SKY
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local Q = P - d * 5
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.3, 0.3), color = STICK, mat = "Wood", life = 2.6, cf = CFrame.new(Q + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2) })
		local hub = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c2, life = 2.6 })
		local blades = {}
		for i = 1, 4 do
			blades[i] = S.part({ size = Vector3.new(0.15, 2.4, 1.3), color = (i % 2 == 0) and c2 or c1, life = 2.6 })
		end
		local st = { pos = Q + UP * 5, rot = 0, spd = 0, g = 0.1 }
		S.loop(function(dt)
			if not hub.Parent then
				return false
			end
			st.rot = st.rot + st.spd * (dt or 0.03)
			local base = CFrame.lookAt(st.pos, st.pos + d)
			hub.CFrame = base
			for i = 1, 4 do
				blades[i].Size = Vector3.new(0.15, 2.4 * st.g, 1.3 * st.g)
				blades[i].CFrame = base * CFrame.Angles(0, 0, st.rot + i * math.pi / 2) * CFrame.new(0, 1.2 * st.g, 0) * CFrame.Angles(0, 0.5, 0)
			end
			return true
		end, 2.6)
		S.anim(0.3, function(a)
			st.g = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.say(u.model, "FIUUU!", c, 0.8)
		S.show("glyphs", u.model, { tx = "♪", c = c, n = 8 })
		S.warn(P, 3.5, 1.4, c)
		S.anim(1.2, function(a)
			st.spd = 2 + 26 * a
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRRRR!", c = c1, size = 0.9 })
				S.fx("cone", { c = c1, dir = d, from = Q + UP * 4, range = 8 })
				S.hit(u, P - d * 1.5, 4, 3 * k, { knock = 8, fx = item.fx, bag = w })
			end },
			{ 1.2, function()
				S.say(u.model, "FIIIIII!", c, 0.5)
				local from = st.pos
				local to = P + UP * 2.5
				S.anim(0.25, function(a)
					st.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 1.5
					st.spd = 40
				end)
				S.fade(stick, 0.4)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = c2, size = 1.4 })
				S.show("ring", P + UP, { c = c2, r = 4, dur = 0.3 })
				S.hit(u, P - d * 1.5, 4.5, 9 * k, { knock = 32, up = 8, stun = 0.5, fx = item.fx, bag = w })
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from + d * 2 * a + UP * (1.5 * math.sin(a * math.pi) - 2 * a)
					st.spd = 40 * (1 - a)
				end, function()
					S.fade(hub, 0.3)
					for i = 1, 4 do
						S.fade(blades[i], 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			pinwheel(ps, item, w)
		end,
	}
end
