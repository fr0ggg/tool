-- SPUTACCHINI (stella G, sparo): la raffica di palline bagnate resta. Al primo tiro e poi ogni
-- quindicesimo ti fermi a masticare ("CIAF... CIAF... CIAF...") e in punta alla penna cresce una
-- pallina enorme e gocciolante. Sul nemico si accende il cerchio, poi "PTUH!": il pallone di carta
-- vola ad arco e gli si spiaccica addosso, "CHE SCHIFO!", lasciandolo incollato in una pozza appiccicosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 240, 230)
	local WET = Color3.fromRGB(190, 210, 230)

	local function bigOne(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or PAPER
		local fxc = G.fxColor(item.fx, WET)
		item.ready = math.max(item.ready or 0, G.now() + 1.5)
		local e = S.enemy(u, 60)
		local at = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local dir = G.flatDir(G.pos(u), at)
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = c, mat = "Fabric", life = 2.4 })
		S.warn(at, 3.5, 0.9, fxc)
		local chews = { "CIAF...", "CIAF...", "CIAF!" }
		for i = 1, 3 do
			G.after((i - 1) * 0.28, function()
				if u.alive then
					S.say(u.model, chews[i], WET, 0.3)
				end
			end, "sputacchini ciaf " .. i)
		end
		S.anim(0.85, function(a)
			if ball.Parent and u.root then
				local s = 0.3 + 2 * a + math.sin(a * 25) * 0.1
				ball.Size = Vector3.new(s, s, s)
				ball.CFrame = CFrame.new(u.root.Position + UP * 1.2 + dir * (1.8 + s / 2))
			end
		end)
		G.after(0.9, function()
			if not (u.alive and ball.Parent) then
				return
			end
			S.show("label", ball.Position + UP * 2, { tx = "PTUH!", c = WET, size = 0.8 })
			S.fly(ball, ball.Position, at + UP * 1.2, 0.35, 5, nil, 2)
		end, "sputacchini tiro")
		G.after(1.25, function()
			S.remove(ball)
			local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), cf = CFrame.new(at + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Fabric", life = 2 })
			S.fade(puddle, 1.5)
			if not u.alive then
				return
			end
			S.show("label", at + UP * 5, { tx = "CHE SCHIFO!", c = c, size = 1.1 })
			S.show("props", at + UP, { c = c, n = 8, mode = "ball" })
			local _, list = S.hit(u, at, 3.5, 7 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.2, 1, u)
			end
		end, "sputacchini splat")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 then
				return false
			end
			return bigOne(ps, item, w)
		end,
	}
end
