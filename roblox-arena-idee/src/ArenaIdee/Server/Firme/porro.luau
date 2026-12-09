-- PORRO (stella J, melee): le girate a 360 gradi restano. Al primo colpo e poi ogni quarto alzi davanti a
-- te il porro gigante e, come col filo d'erba tra i pollici, ci soffi dentro: la foglia verde trema
-- ("FFFF...") e davanti si accende il ventaglio d'avviso... poi il fischio piu' acuto del mondo: "FIIIIII!"
-- spinge via e stordisce chi c'e' davanti. Per finire un fischiettino in piu': "FI-FI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 225)
	local GREEN = Color3.fromRGB(110, 190, 70)
	local SKIN = Color3.fromRGB(245, 205, 165)

	local function whistle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 40)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local M = G.pos(u) + d * 2 + UP * 1.5
		local L = 2.4
		local stalk = S.part({ shape = "Cylinder", size = Vector3.new(4 * sz, 1.2 * sz, 1.2 * sz), color = cW, life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(3 * sz, 1.1 * sz, 1.1 * sz), color = cG, life = L })
		local leaf = S.part({ size = Vector3.new(2.6 * sz, 2.4 * sz, 0.12), color = cG, life = L })
		local th1 = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.6, 1.1), color = SKIN, life = L })
		local th2 = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.6, 1.1), color = SKIN, life = L })
		local st = { buzz = 0, puff = 0 }
		S.loop(function(dt, t)
			if not stalk.Parent then
				return false
			end
			local cf = CFrame.lookAt(M, M + d)
			stalk.CFrame = cf * CFrame.new(0, -2.2 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			top.CFrame = cf * CFrame.new(0, 1.2 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local j = math.sin(t * 90) * 0.12 * st.buzz
			leaf.CFrame = cf * CFrame.new(0, 3.6 * sz, 0) * CFrame.Angles(j, 0, 0) * CFrame.new(0, 0, -st.puff * 0.4)
			th1.CFrame = cf * CFrame.new(-0.75, 3.4 * sz, 0)
			th2.CFrame = cf * CFrame.new(0.75, 3.4 * sz, 0)
			return true
		end, L)
		local from = M + UP * 2
		local range = 18 * sz
		S.say(top, "FFFF...", cG, 0.6)
		st.buzz = 0.4
		for i = 1, 3 do
			S.warn(S.ground(from + d * (range * i / 3.6)), 1.6 + i * 0.9, 0.65, c)
		end
		S.seq({
			{ 0.35, function()
				st.buzz = 1
			end },
			{ 0.65, function()
				if not u.alive then
					return
				end
				st.puff = 1
				S.show("label", from + d * 5 + UP * 2, { tx = "FIIIIII!", c = c, size = 1.4 })
				S.show("glyphs", from + d * 4, { tx = "~", c = cG, n = 8, mode = "swirl", dur = 0.8 })
				S.fx("cone", { c = c, dir = d, from = from, range = range })
				S.show("ring", from, { c = cG, r = 5 })
				S.cone(u, from, d, range, 50, 10 * k, { knock = 22, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 1.1, function()
				st.puff = 0
				st.buzz = 0.5
				S.warn(S.ground(from + d * (range * 0.55)), 3.2, 0.55, c)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				st.buzz = 1
				S.show("label", from + d * 8 + UP * 2, { tx = "FI-FI!", c = cW, size = 0.9 })
				local _, list = S.hit(u, S.ground(from + d * (range * 0.55)), 3.2, 4 * k, { knock = 10, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 1.9, function()
				for _, p in ipairs({ stalk, top, leaf, th1, th2 }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.porroT or -10) < 3 then
				return
			end
			w.porroT = G.now()
			whistle(ps, item, w)
		end,
	}
end
