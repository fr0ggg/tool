-- CURIOSITA (stella K, force): la calamita dei curiosi normale resta. Al primo colpo e poi ogni 3, dietro
-- al nemico sale da terra una PORTA misteriosa con il buco della serratura che brilla: "PSST... GUARDA
-- QUI!". Il nemico, troppo curioso, viene tirato a sbirciare ("COS'E'?") mentre a terra si accende il
-- cerchio... e "SBAM!": la porta si spalanca di colpo e lo sbatte via. Dietro? "NIENTE DA VEDERE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local LIGHT = Color3.fromRGB(255, 250, 170)

	local function door(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cDoor = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, item.colors[1] or LIGHT)
		local P = S.ground(G.pos(e))
		local dU = G.flatDir(G.pos(u), P)
		local Q = S.ground(P + dU * 4 * sz)
		local F = S.face(Q, -dU)
		local K = Q - dU * 3 * sz
		local L = 5.5
		local postL = S.part({ size = Vector3.new(0.5, 7.7, 0.6) * sz, color = WOOD, life = L })
		local postR = S.part({ size = Vector3.new(0.5, 7.7, 0.6) * sz, color = WOOD, life = L })
		local top = S.part({ size = Vector3.new(5, 0.5, 0.6) * sz, color = WOOD, life = L })
		local slab = S.part({ size = Vector3.new(4, 7, 0.4) * sz, color = cDoor, mat = "Wood", life = L })
		local hole = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = LIGHT, neon = true, life = L })
		local slot = S.part({ size = Vector3.new(0.22, 0.6, 0.1) * sz, color = LIGHT, neon = true, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = GOLD, mat = "Metal", life = L })
		local st = { y = -8, ang = 0 }
		S.loop(function(dt, t)
			if st.done or not slab.Parent then
				return false
			end
			local B = F * CFrame.new(0, st.y * sz, 0)
			postL.CFrame = B * CFrame.new(-2.25 * sz, 3.85 * sz, 0)
			postR.CFrame = B * CFrame.new(2.25 * sz, 3.85 * sz, 0)
			top.CFrame = B * CFrame.new(0, 7.6 * sz, 0)
			local D = B * CFrame.new(-2 * sz, 3.5 * sz, 0) * CFrame.Angles(0, math.rad(st.ang), 0) * CFrame.new(2 * sz, 0, 0)
			slab.CFrame = D
			hole.CFrame = D * CFrame.new(1.1 * sz, 0.2 * sz, -0.2 * sz)
			slot.CFrame = D * CFrame.new(1.1 * sz, -0.15 * sz, -0.2 * sz)
			knob.CFrame = D * CFrame.new(1.5 * sz, -0.4 * sz, -0.4 * sz)
			local glow = 0.5 + 0.5 * math.sin(t * 12)
			hole.Transparency = 0.4 * glow
			slot.Transparency = 0.4 * glow
			return t < L
		end, L)
		S.anim(0.35, function(a)
			st.y = -8 + 8 * S.ease.out(a)
		end)
		S.say(top, "PSST... GUARDA QUI!", LIGHT, 1)
		S.show("glyphs", Q + UP * 9 * sz, { tx = "?", c = GOLD, mode = "orbit", n = 4 })
		-- i curiosi vengono tirati a sbirciare dalla serratura
		local nextPull = 0.35
		S.loop(function(dt, t)
			if not (u.alive and slab.Parent) then
				return false
			end
			if t >= nextPull then
				nextPull = t + 0.25
				local list = S.targets(u.team, K, 16)
				for i = 1, #list do
					local o = list[i].u
					local v = K - G.pos(o)
					if Vector3.new(v.X, 0, v.Z).Magnitude > 1.5 then
						G.knock(o, G.flatDir(G.pos(o), K) * 16)
					end
				end
			end
			return t < 1.3
		end, 1.4)
		S.seq({
			{ 0.6, function()
				S.warn(K, 4.5 * sz, 0.8, c)
			end },
			{ 0.8, function()
				S.say(P + UP * 7, "COS'E'?", GOLD, 0.6)
			end },
			{ 1.4, function()
				if not (u.alive and slab.Parent) then
					return
				end
				S.anim(0.15, function(a)
					st.ang = 105 * S.ease.out(a)
				end)
				S.show("label", K + UP * 6, { tx = "SBAM!", c = GOLD, size = 1.4 })
				S.show("spot", Q, { c = LIGHT, r = 2.5 })
				S.shake(K, 0.8)
				S.hit(u, K, 4.5 * sz, 9 * k, { knock = 50, up = 10, fx = item.fx, bag = bag })
			end },
			{ 1.75, function()
				if slab.Parent then
					S.show("confetti", Q + UP * 4, { c = GOLD, c2 = cDoor, n = 12 })
					S.say(top, "NIENTE DA VEDERE!", LIGHT, 0.9)
				end
			end },
			{ 2.5, function()
				S.anim(0.25, function(a)
					st.ang = 105 * (1 - a)
				end)
			end },
			{ 2.8, function()
				S.anim(0.4, function(a)
					st.y = -8 * a * a
				end, function()
					st.done = true
					S.remove(postL)
					S.remove(postR)
					S.remove(top)
					S.remove(slab)
					S.remove(hole)
					S.remove(slot)
					S.remove(knob)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			door(ps, item)
		end,
	}
end
