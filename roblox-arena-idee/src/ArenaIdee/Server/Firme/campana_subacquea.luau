-- CAMPANA SUBACQUEA (stella P, shield): la campana d'ottone ti cala sopra e ti protegge, come sempre. In
-- piu' dal cielo scende la sua catena e attorno all'orlo restano appesi tre blocchi di ZAVORRA che dondolano.
-- "MOLLA LA ZAVORRA!": uno dopo l'altro i blocchi volano ad arco sul nemico (ogni cerchio e' l'avviso),
-- "TONF! 50 KG", "TONF! 50 KG", e l'ultimo, il piu' grosso, "100 KG!", lo lascia stordito. La campana,
-- tutta contenta: "PIU' LEGGERA!", e la catena risale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(195, 145, 60)
	local LEAD = Color3.fromRGB(80, 85, 95)
	local CHAIN = Color3.fromRGB(150, 150, 160)
	local SEA = Color3.fromRGB(90, 180, 235)

	local function ballast(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cB = item.colors[1] or BRASS
		local L = 3.4
		local chain = S.part({ size = Vector3.new(0.35, 18, 0.35), color = CHAIN, mat = "Metal", life = L })
		local hooks = {}
		local weights = {}
		local sizes = { 1.2, 1.2, 1.8 }
		for i = 1, 3 do
			hooks[i] = S.part({ size = Vector3.new(0.12, 2.2, 0.12), color = CHAIN, life = L })
			weights[i] = S.part({ size = Vector3.new(sizes[i], sizes[i] * 0.8, sizes[i]), color = LEAD, mat = "Metal", life = L })
		end
		local st = { up = 0, free = {}, at = {} }
		S.loop(function(dt, t)
			if not (chain.Parent and u.alive and u.root) then
				return false
			end
			local c0 = u.root.Position
			chain.CFrame = CFrame.new(c0 + UP * (14 + st.up))
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3 + t * 0.6
				local top = c0 + Vector3.new(math.cos(a) * 4, 4.5, math.sin(a) * 4)
				local sw = math.sin(t * 3 + i) * 0.25
				local bottom = top + Vector3.new(math.sin(sw) * 2.2, -2.2, 0)
				if not st.free[i] then
					hooks[i].CFrame = CFrame.lookAt((top + bottom) / 2, bottom) * CFrame.Angles(math.pi / 2, 0, 0)
					weights[i].CFrame = CFrame.new(bottom - UP * 0.5)
				else
					hooks[i].Transparency = 1
					if st.at[i] then
						weights[i].CFrame = CFrame.new(st.at[i]) * CFrame.Angles(t * 6, 0, t * 4)
					end
				end
			end
			return true
		end, L)
		S.say(chain.Position - UP * 6, "MOLLA LA ZAVORRA!", cB, 0.8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SEA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P + side * 1.2, P - side * 1.2, P }
		local function drop(i)
			if not (u.alive and weights[i].Parent) then
				return
			end
			local big = i == 3
			local Q = spots[i]
			S.warn(Q, big and 3.6 or 3, 0.6, c)
			st.free[i] = true
			local from = weights[i].Position
			S.anim(0.6, function(a)
				st.at[i] = from:Lerp(Q + UP * sizes[i] * 0.4, a) + UP * math.sin(a * math.pi) * 7
			end, function()
				st.at[i] = nil
				weights[i].CFrame = CFrame.new(Q + UP * sizes[i] * 0.4)
				S.fade(weights[i], 0.8)
				if not u.alive then
					return
				end
				S.show("label", Q + UP * (big and 6 or 4.5), { tx = big and "TONF! 100 KG!" or "TONF! 50 KG", c = LEAD, size = big and 1.2 or 0.8 })
				S.fx("thud", { pos = Q, r = big and 3.5 or 2.5 })
				if big then
					S.hit(u, Q, 3.6, 7 * k, { knock = 6, stun = 0.9, fx = item.fx, bag = bag })
				else
					S.hit(u, Q, 3, 3.5 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = bag })
				end
			end)
		end
		S.seq({
			{ 0.35, function() drop(1) end },
			{ 0.8, function() drop(2) end },
			{ 1.3, function() drop(3) end },
			{ 2.1, function()
				if u.alive then
					S.say(u.model, "PIU' LEGGERA!", cB, 0.8)
					S.show("sparkle", G.pos(u) + UP * 4, { c = SEA, n = 6 })
				end
				S.anim(0.8, function(a)
					st.up = a * 20
				end, function()
					S.remove(chain)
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
			G.after(0.2, function()
				ballast(ps, item)
			end, "campana_subacquea")
		end,
	}
end
