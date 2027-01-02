-- MULINO A VENTO (stella H, forza): le pale spazzano via tutti come sempre. In piu' alle tue spalle si
-- pianta il mulino con le pale che girano sempre piu' forte ("GIRA, GIRA!") e davanti si accende la pista.
-- La porticina si spalanca e ne esce rotolando la MACINA di pietra: corre lungo la pista e travolge chi
-- trova (proprio dove il vento li ha spinti). In fondo si rovescia: "FARINA!", nuvola bianca che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 140)
	local FLOUR = Color3.fromRGB(250, 248, 240)

	local function mill(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local d = S.dir(u, ps.aim)
		local side = d:Cross(UP).Unit
		local M = S.ground(G.pos(u) - d * 5)
		local H = 9
		local m = S.model(item, { height = H })
		S.remove(m, 3.6)
		local st = { rise = -H, spin = 0, speed = 2 }
		local door = S.lid(m, { size = Vector3.new(2, 2.8, 0.3), pos = Vector3.new(0, 1.4, -2.3), hinge = Vector3.new(-1, 0, 0), axis = "y", color = Color3.fromRGB(110, 70, 40) })
		local sails = {}
		for i = 1, 4 do
			sails[i] = S.part({ size = Vector3.new(1.2, 4.5, 0.2), color = item.colors[1] or FLOUR, mat = "Fabric", life = 3.6 })
		end
		S.loop(function(dt, t)
			if not m.Parent then
				return false
			end
			S.place(m, S.face(M + UP * st.rise, d))
			st.spin = st.spin + dt * st.speed
			local hub = S.face(M + UP * (st.rise + H * 0.72) + d * 2.8, d)
			for i = 1, 4 do
				sails[i].CFrame = hub * CFrame.Angles(0, 0, st.spin + i * math.pi / 2) * CFrame.new(0, 2.5, 0)
			end
			return true
		end, 3.6)
		S.anim(0.4, function(a)
			st.rise = -H * (1 - S.ease.out(a))
		end)
		S.anim(1.2, function(a)
			st.speed = 2 + a * 22
		end)
		S.say(G.pos(u) + UP * 5 - d * 4, "GIRA, GIRA!", FLOUR, 0.8)
		local A = S.ground(M + d * 2.6)
		local L = 28
		S.seq({
			{ 0.4, function()
				for i = 1, 3 do
					S.warn(S.ground(A + d * (5 + i * 6.5)), 3.5, 1.1, STONE)
				end
				S.show("meter", m, { tx = "MACINA", c = STONE })
			end },
			{ 0.9, function()
				if door.part.Parent then
					door:open(0.3, 100)
				end
				S.say(G.pos(u) + UP * 6 - d * 3, "FUORI LA MACINA!", STONE, 0.6)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				local stone = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 4, 4), color = item.colors[3] or STONE, mat = "Slate", life = 2.2 })
				local seen = {}
				local prev = A + UP * 2
				local puffs = 0
				S.anim(0.75, function(a)
					if not stone.Parent then
						return
					end
					local p = A + d * (L * a) + UP * 2
					stone.CFrame = CFrame.fromMatrix(p, side, UP) * CFrame.Angles(-L * a / 2, 0, 0)
					S.sweep(u, prev, p, 2.5, 11 * k, { knock = 30, up = 8, slow = 2, fx = item.fx, bag = bag }, seen)
					prev = p
					if a > puffs * 0.3 then
						puffs = puffs + 1
						S.show("smoke", p - UP * 1.5, { c = FLOUR, n = 2 })
					end
				end, function()
					local p = A + d * L
					S.show("label", p + UP * 6, { tx = "FARINA!", c = FLOUR, size = 1.3 })
					S.fx("cloud", { c = FLOUR, pos = p, r = 6, time = 2 })
					S.show("smoke", p + UP, { c = FLOUR, n = 6 })
					S.hit(u, p, 6, 0, { knock = 0, slow = 2, bag = bag })
					if stone.Parent then
						local base = stone.CFrame
						S.anim(0.3, function(t)
							stone.CFrame = CFrame.new(p + UP * (2 - 1.3 * t)) * CFrame.Angles(0, 0, t * math.pi / 2) * (base - base.Position)
						end, function()
							S.fade(stone, 0.4)
						end)
					end
				end)
			end },
			{ 2.8, function()
				S.anim(0.6, function(a)
					st.rise = -H * a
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
			mill(ps, item)
		end,
	}
end
