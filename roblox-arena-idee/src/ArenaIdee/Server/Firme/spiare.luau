-- SPIARE (stella K, buff): diventi invisibile e poi colpisci piu' forte, come sempre. In piu' dietro al
-- nemico spunta dal terreno una PORTA con il buco della serratura: dentro, un occhio curioso lo segue a
-- destra e a sinistra ("SBIRC... SBIRC..."). Quando l'occhio si spalanca ("!") il cerchio a terra avvisa:
-- "TI HO VISTO!", la porta si spalanca di colpo e lo spazza via, poi torna indietro sbattendo: "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local FRAME = Color3.fromRGB(90, 60, 40)
	local W, H = 4, 7

	local function peek(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 80, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la porta sta dietro al nemico e guarda verso di te; il cardine e' a sinistra
		local D = P + d * 2.6
		local F = CFrame.lookAt(D, D - d)
		local st = { rise = 0, ang = 0, look = 0, eye = 1 }
		local postL = S.part({ size = Vector3.new(0.6, H + 0.6, 0.8), color = FRAME, mat = "Wood", life = 3.4 })
		local postR = S.part({ size = Vector3.new(0.6, H + 0.6, 0.8), color = FRAME, mat = "Wood", life = 3.4 })
		local top = S.part({ size = Vector3.new(W + 1.2, 0.6, 0.8), color = FRAME, mat = "Wood", life = 3.4 })
		local panel = S.part({ size = Vector3.new(W, H, 0.4), color = item.colors[1] or WOOD, mat = "Wood", life = 3.4 })
		local hole = S.part({ size = Vector3.new(0.5, 0.9, 0.42), color = Color3.fromRGB(20, 20, 20), life = 3.4 })
		local white = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.new(1, 1, 1), life = 3.4 })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(30, 30, 60), life = 3.4 })
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local base = F * CFrame.new(0, (st.rise - 1) * (H + 1), 0)
			postL.CFrame = base * CFrame.new(-W / 2 - 0.3, (H + 0.6) / 2, 0)
			postR.CFrame = base * CFrame.new(W / 2 + 0.3, (H + 0.6) / 2, 0)
			top.CFrame = base * CFrame.new(0, H + 0.6, 0)
			local pc = base * CFrame.new(-W / 2, H / 2, 0) * CFrame.Angles(0, st.ang, 0) * CFrame.new(W / 2, 0, 0)
			panel.CFrame = pc
			hole.CFrame = pc * CFrame.new(W / 2 - 0.8, -0.6, 0)
			white.Size = Vector3.new(0.8, 0.8, 0.8) * st.eye
			white.CFrame = pc * CFrame.new(W / 2 - 0.8, -0.45, -0.1)
			pupil.CFrame = pc * CFrame.new(W / 2 - 0.8 + st.look * 0.18 * st.eye, -0.45, -0.1 - 0.33 * st.eye)
			return true
		end, 3.4)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(D + UP * (H + 1.5), "SBIRC... SBIRC...", c, 1)
		S.anim(1.1, function(a)
			st.look = math.sin(a * math.pi * 5)
		end)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				st.eye = 1.6
				S.show("label", D + UP * (H + 2), { tx = "!", c = c, size = 1.3 })
				S.warn(P, 4.5, 0.8, c)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.say(D + UP * (H + 1.5), "TI HO VISTO!", c, 0.8)
				S.anim(0.15, function(a)
					st.ang = math.rad(105) * a
				end)
				S.shake(P, 0.3)
				S.hit(u, P, 4.5, 9 * k, { knock = 35, up = 8, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P - d * 2, 4, 0.6, c)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.ang = math.rad(105) * (1 - a)
				end)
				S.show("label", D + UP * (H + 1), { tx = "SBAM!", c = Color3.fromRGB(255, 230, 120), size = 1.1 })
				S.hit(u, P - d * 2, 4, 4 * k, { knock = 20, stun = 0.3, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
				S.show("smoke", D, { c = FRAME, n = 4, r = 2 })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			peek(ps, item)
		end,
	}
end
