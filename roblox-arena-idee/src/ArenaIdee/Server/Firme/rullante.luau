-- RULLANTE (stella I, shoot): la raffica di sei colpi resta. Al primo colpo e poi ogni quarto, "RULLO!":
-- un rullante volante si mette sopra la testa del nemico come un cappello e due bacchette ci battono sopra
-- un rullo sempre piu' fitto, "trrrrRRRRR" (la barra sopra si riempie, il cerchio a terra avvisa, e lui
-- prende qualche colpetto). Poi il colpo sul bordo, "TA-DAN!", e il rullante gli cade in testa: CLONK!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 245)
	local SILVER = Color3.fromRGB(190, 195, 205)

	local function roll(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SILVER)
		local P = S.ground(G.pos(e))
		local H = P + UP * 8
		local up = CFrame.Angles(0, 0, math.pi / 2)
		local shell = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 3.4, 3.4), color = item.colors[1] or WHITE, life = 3 })
		local hoop = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), color = c, mat = "Metal", life = 3 })
		local sticks = {}
		for i = 1, 2 do
			sticks[i] = S.part({ size = Vector3.new(0.2, 0.2, 3), color = Color3.fromRGB(215, 175, 120), mat = "Wood", life = 3 })
		end
		local st = { pos = G.pos(u) + UP * 3, rate = 8, drop = false, tilt = 0 }
		S.loop(function(dt, t)
			if not shell.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt, 0, 0)
			shell.CFrame = cf * up
			hoop.CFrame = cf * CFrame.new(0, 0.7, 0) * up
			if not st.drop then
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					local b = math.abs(math.sin(t * st.rate + i * math.pi / 2))
					local tip = st.pos + Vector3.new(s * 0.7, 0.75 + b * 1.2, 0)
					sticks[i].CFrame = CFrame.lookAt(tip + Vector3.new(s * 2, 1.2, 1), tip) * CFrame.new(0, 0, -1.5)
				end
			end
			return t < 2.9
		end, 3)
		local S0 = st.pos
		S.anim(0.35, function(a)
			st.pos = S0:Lerp(H, a) + UP * (3 * 4 * a * (1 - a))
		end)
		S.warn(P, 4.5, 1.7, c)
		S.say(u.model, "RULLO!", c, 0.7)
		S.show("meter", H, { tx = "RULLO", c = c, dur = 1.4 })
		local function tap(dmg)
			if not (u.alive and shell.Parent) then
				return
			end
			st.rate = st.rate + 14
			S.show("glyphs", H + UP, { tx = "tr", c = c, n = 4, mode = "burst", dur = 0.3 })
			S.hit(u, P, 4.5, dmg * k, { knock = 0, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.7, function() tap(1.5) end },
			{ 1.0, function() tap(1.5) end },
			{ 1.3, function() tap(1.5) end },
			{ 1.6, function()
				if not (u.alive and shell.Parent) then
					return
				end
				st.drop = true
				S.show("label", H + UP * 3, { tx = "TA-DAN!", c = c, size = 1.1 })
				for i = 1, 2 do
					local s = sticks[i]
					S.fly(s, s.Position, s.Position + Vector3.new(i * 6 - 9, 4, 2), 0.5, 2, function()
						S.remove(s)
					end, 2)
				end
				S.anim(0.25, function(a)
					st.pos = H:Lerp(P + UP * 4.2, a * a)
					st.tilt = a * 0.25
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "CLONK!", c = WHITE, size = 1.3 })
					S.show("sparkle", P + UP * 5, { c = c, n = 8, r = 2 })
					S.hit(u, P, 4.5, 7 * k, { knock = 5, stun = 1, fx = item.fx, bag = w })
				end)
			end },
			{ 2.4, function()
				S.fade(shell, 0.4)
				S.fade(hoop, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.rulloT or -10) < 3 then
				return
			end
			w.rulloT = G.now()
			roll(ps, item, w)
		end,
	}
end
