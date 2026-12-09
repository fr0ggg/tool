-- RUGGINE (stella I, aura): l'aura che fa scricchiolare e rallentare i nemici resta. In piu' davanti al
-- nemico spunta un vecchio cancello di ferro tutto arrugginito: si apre da solo a scatti, cigolando cosi'
-- forte ("IIIIIEEEEK!") che chi e' vicino resta stordito (cerchio d'avviso). Poi i cardini, mangiati dalla
-- ruggine, cedono: "CRAC!", il cancello gli crolla addosso e si sbriciola in scaglie arancioni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(165, 80, 35)
	local DARK = Color3.fromRGB(90, 50, 30)

	local function gate(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RUST)
		local st = { ang = 0, fall = 0, rise = -5 }
		S.seq({
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local G0 = S.ground(P - d * 2.5)
				st.P, st.d, st.C = P, d, S.ground(G0 + d * 2.2)
				local H = G0 - side * 2
				-- due pilastri, poi l'anta: quattro sbarre e due traverse
				st.parts = {
					S.part({ size = Vector3.new(0.6, 5, 0.6), color = DARK, mat = "CorrodedMetal", life = 3.2, cf = CFrame.new(H + UP * 2.5) }),
					S.part({ size = Vector3.new(0.6, 5, 0.6), color = DARK, mat = "CorrodedMetal", life = 3.2, cf = CFrame.new(H + side * 4 + UP * 2.5) }),
				}
				local leaf, offs = {}, {}
				for i = 1, 4 do
					leaf[i] = S.part({ size = Vector3.new(0.25, 4.2, 0.25), color = c, mat = "CorrodedMetal", life = 3.2 })
					offs[i] = CFrame.new(0.4 + i * 0.75, 2.3, 0)
				end
				for i = 1, 2 do
					leaf[4 + i] = S.part({ size = Vector3.new(3.6, 0.3, 0.3), color = c, mat = "CorrodedMetal", life = 3.2 })
					offs[4 + i] = CFrame.new(2.1, (i == 1) and 0.8 or 3.9, 0)
				end
				st.leaf = leaf
				S.loop(function(dt, t)
					if not (u.alive and leaf[1].Parent) then
						return false
					end
					local base = CFrame.fromMatrix(H + UP * st.rise, side, UP) * CFrame.Angles(-st.fall, 0, 0) * CFrame.Angles(0, math.rad(st.ang), 0)
					for i = 1, #leaf do
						if leaf[i].Parent then
							leaf[i].CFrame = base * offs[i]
						end
					end
					return t < 3
				end, 3.1)
				S.anim(0.3, function(a)
					st.rise = -5 * (1 - S.ease.out(a))
				end)
				S.warn(P, 6, 0.9, c)
				-- si apre a scatti, cigolando
				S.anim(0.9, function(a)
					st.ang = 60 * math.floor(a * 6) / 6 + math.sin(a * 50) * 2
				end)
				S.say(H + UP * 6, "cri... cri...", c, 0.8)
			end },
			-- IIIIIEEEEK! il cigolio che stordisce
			{ 1.1, function()
				if not (u.alive and st.P) then
					return
				end
				S.show("label", st.P + UP * 6, { tx = "IIIIIEEEEK!", c = c, size = 1.2 })
				S.show("ring", st.P + UP * 2, { c = c, r = 6 })
				S.hit(u, st.P, 6, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(st.C, 3.8, 0.8, c)
				S.anim(0.3, function(a)
					st.ang = 60 * (1 - a)
				end)
			end },
			-- i cardini cedono: il cancello crolla
			{ 1.5, function()
				if not (u.alive and st.C) then
					return
				end
				S.say(st.C + UP * 6, "CRAC!", DARK, 0.6)
				S.anim(0.4, function(a)
					st.fall = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.shake(st.C, 0.8)
					S.show("props", st.C + UP, { c = c, n = 12, mode = "wedge" })
					S.show("smoke", st.C + UP, { c = RUST, n = 5 })
					S.hit(u, st.C, 3.8, 9 * k, { knock = 10, slow = 2.5, fx = item.fx, bag = bag })
					for i = 1, #(st.leaf or {}) do
						S.fade(st.leaf[i], 0.5)
					end
					for i = 1, #(st.parts or {}) do
						S.fade(st.parts[i], 0.6)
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
			gate(ps, item)
		end,
	}
end
