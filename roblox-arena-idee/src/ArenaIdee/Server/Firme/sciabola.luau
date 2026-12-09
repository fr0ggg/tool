-- SCIABOLA (stella D, arma): i fendenti normali restano. Al 3o colpo e poi ogni 7 gridi "EN GARDE!":
-- un cerchio argentato davanti (0,6 s), poi tre affondi rapidi che lasciano scie a zig-zag. Subito
-- dopo un secondo cerchio largo (0,6 s) e un fendente a mezzaluna: a chi viene preso salta via il
-- cappello, che vola girando in aria, e resta impietrito dallo spavento per un attimo ("EEEK!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(220, 225, 240)
	local HAT = Color3.fromRGB(40, 35, 45)

	local function hatOff(o)
		local p = G.pos(o) + UP * 3
		local to = p + UP * 9 + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))
		local top = S.part({ size = Vector3.new(1.3, 1.2, 1.2), shape = "Cylinder", color = HAT, life = 2 })
		local brim = S.part({ size = Vector3.new(0.15, 2.2, 2.2), shape = "Cylinder", color = HAT, life = 2 })
		S.anim(1.2, function(a)
			if top.Parent then
				local q = p:Lerp(to, S.ease.out(a))
				local cf = CFrame.new(q) * CFrame.Angles(a * 9, a * 4, 0) * CFrame.Angles(0, 0, math.pi / 2)
				top.CFrame = cf * CFrame.new(0.6, 0, 0)
				brim.CFrame = cf
			end
		end, function()
			S.fade(top, 0.4)
			S.fade(brim, 0.4)
		end)
		S.say(p + UP, "EEEK!", Color3.new(1, 1, 1), 0.9)
	end

	local function enGarde(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SILVER)
		local look = S.dir(u, ps.aim)
		local side = Vector3.new(-look.Z, 0, look.X)
		local reach = 8 * math.max(1, math.sqrt(item.size or 1))
		item.ready = G.now() + 1.6
		S.say(u.model, "EN GARDE!", c, 0.9)
		S.warn(S.ground(G.pos(u) + look * reach * 0.6), reach * 0.45, 0.6, c)
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.15, function()
				if not (u.alive and u.root) then
					return
				end
				local a = G.pos(u)
				local zig = (i % 2 == 0) and 1 or -1
				local mid = a + look * reach * 0.5 + side * zig
				local b = a + look * reach - side * zig * 0.6
				S.fx("line", { from = a, to = mid, c = c, w = 0.12 })
				S.fx("line", { from = mid, to = b, c = c, w = 0.12 })
				S.line(u, a, b, 1.6, 4 * k, { knock = 8, fx = item.fx, bag = w })
				G.motion(u, "dash", look * 18, 0.1)
			end, "affondo")
		end
		G.after(0.85, function()
			if u.alive then
				S.warn(S.ground(G.pos(u) + look * reach * 0.4), reach, 0.6, c)
			end
		end, "avviso fendente")
		G.after(1.45, function()
			if not (u.alive and u.root) then
				return
			end
			local a = G.pos(u)
			S.fx("swing", { model = u.model, arc = 200, c = c, reach = reach, n = 1 })
			local list = S.targets(u.team, a, reach + 2)
			for i = 1, #list do
				local o = list[i].u
				if G.flatDir(a, G.pos(o)):Dot(look) > -0.2 then
					hatOff(o)
				end
			end
			S.cone(u, a, look, reach + 2, 200, 6 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = w })
			S.show("label", a + look * 4 + UP * 4, { tx = "ZAC!", c = c })
		end, "fendente")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 7 ~= 3 then
				return false
			end
			return enGarde(ps, item, w)
		end,
	}
end
