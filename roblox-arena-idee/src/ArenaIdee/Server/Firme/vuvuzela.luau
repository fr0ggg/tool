-- VUVUZELA (stella K, aura): il ronzio infinito che manda tutti in tilt resta. In piu' attorno al nemico
-- spunta dal terreno uno STADIO di otto trombette, una dopo l'altra come una OLA che gli gira intorno
-- ("OLA! OLA!"), tutte con la bocca puntata su di lui. Il cerchio si accende, le trombette si gonfiano
-- tremando... e "BZZZZZZZ!!!": suonano tutte insieme, lui salta per aria e gira confuso tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local GREEN = Color3.fromRGB(40, 180, 80)
	local N = 8
	local R = 6

	local function stadium(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or YELLOW
		local c2 = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local base = math.atan2(-d.Z, -d.X)
		local horns = {}
		for i = 1, N do
			local col = (i % 2 == 1) and c1 or c2
			horns[i] = {
				up = 0,
				tube = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.5, 0.5), color = col, life = 3.2 }),
				bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = col, life = 3.2 }),
			}
		end
		local st = { puff = 0, shake = 0 }
		S.loop(function(dt, t)
			if not horns[1].tube.Parent then
				return false
			end
			for i = 1, N do
				local h = horns[i]
				local a = base + (i - 1) * math.pi * 2 / N
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local jit = Vector3.new(math.sin(t * 50 + i), math.cos(t * 43 + i), 0) * 0.08 * st.shake
				local mouth = P + out * (R - 2.2) + UP * (h.up * 3.4 - 2.4) + jit
				local back = P + out * (R + 1) + UP * (h.up * 4.4 - 2.4) + jit
				local mid = (mouth + back) / 2
				h.tube.CFrame = CFrame.lookAt(mid, mouth) * CFrame.Angles(0, math.pi / 2, 0)
				local b = 1.6 * (1 + st.puff * 0.5)
				h.bell.Size = Vector3.new(0.5, b, b)
				h.bell.CFrame = CFrame.lookAt(mouth, mouth + (mouth - back).Unit) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 3.2)
		S.say(u.model, "OLA! OLA!", c, 0.9)
		S.warn(P, 5, 1.0, c)
		-- la ola: una trombetta dopo l'altra salta su dal terreno
		for i = 1, N do
			S.seq({ { 0.15 + (i - 1) * 0.09, function()
				local h = horns[i]
				S.anim(0.3, function(a)
					h.up = S.ease.back(a)
				end)
			end } })
		end
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.warn(P, 5, 0.85, c)
				S.show("label", P + UP * 6, { tx = "1... 2...", c = c2, size = 0.8 })
				S.anim(0.8, function(a)
					st.puff = a
					st.shake = a * 3
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				st.puff = 1.4
				S.show("label", P + UP * 7, { tx = "BZZZZZZZ!!!", c = c, size = 1.3 })
				S.show("ring", P + UP * 1.5, { c = c, r = 5 })
				S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 16 })
				S.shake(P, 0.4)
				local _, list = S.hit(u, P, 5, 7 * k, { knock = 4, up = 26, stun = 0.3, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
				end
			end },
			{ 2.4, function()
				st.shake = 0
				for i = 1, N do
					local h = horns[i]
					S.seq({ { (i - 1) * 0.05, function()
						S.anim(0.3, function(a)
							h.up = 1 - a
						end)
					end } })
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
			stadium(ps, item)
		end,
	}
end
