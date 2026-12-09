-- BOLAS (stella H, throw): i lanci che legano le gambe restano. Al primo lancio e poi ogni quarto fai roteare
-- sopra la testa delle BOLAS GIGANTI ("GIRA... GIRA...") e le lanci: i tre sassi si aprono in volo e
-- atterrano attorno al nemico, "TUNF! TUNF! TUNF!", con le corde tese per terra a fare un TRIANGOLO acceso
-- (e' l'avviso). Poi le corde si accorciano di colpo: i tre sassi scivolano verso il centro e si scontrano
-- su di lui, "CLAC!", lasciandogli le gambe tutte impigliate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(150, 105, 60)
	local STONE = Color3.fromRGB(120, 115, 110)

	local function snare(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.bolasT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or ROPE
		local c = G.fxColor(item.fx, item.colors[2] or STONE)
		local L = 3
		local stones, ropes = {}, {}
		for i = 1, 3 do
			stones[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, mat = "Slate", life = L })
			ropes[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = cR, mat = "Fabric", life = L })
		end
		-- mode: "spin" sopra di te, "fly" in volo, "ground" a triangolo
		local st = { mode = "spin", ang = 0, pos = {} }
		S.loop(function(dt, t)
			if not stones[1].Parent then
				return false
			end
			st.ang = st.ang + dt * 14
			if st.mode == "spin" and u.alive then
				local C = G.pos(u) + UP * 4.5
				for i = 1, 3 do
					local a = st.ang + i * math.pi * 2 / 3
					st.pos[i] = C + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4
				end
			end
			for i = 1, 3 do
				local p, q = st.pos[i], st.pos[(i % 3) + 1]
				if p and q then
					stones[i].CFrame = CFrame.new(p)
					local a, b = p, q
					if st.mode == "spin" then
						b = G.pos(u) + UP * 4.5
					end
					ropes[i].Size = Vector3.new(0.18, 0.18, math.max(0.1, (b - a).Magnitude))
					ropes[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			return true
		end, L)
		S.say(u.model, "GIRA... GIRA...", cR, 0.5)
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
				st.P = P
				st.mode = "fly"
				local a0 = math.random() * math.pi * 2
				for i = 1, 3 do
					local a = a0 + i * math.pi * 2 / 3
					local goal = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5 + UP * 0.75
					local from = st.pos[i]
					S.anim(0.45, function(x)
						st.pos[i] = from:Lerp(goal, x) + UP * (5 * 4 * x * (1 - x))
					end, function()
						S.fx("thud", { pos = goal, r = 1.5 })
						S.show("label", goal + UP * 2, { tx = "TUNF!", c = c, size = 0.6 })
					end)
				end
				S.warn(P, 3.2, 1.1, c)
			end },
			{ 0.95, function()
				if not (st.P and u.alive and w.item == item) then
					return
				end
				st.mode = "ground"
				S.say(st.P + UP * 6, "TRIANGOLO!", cR, 0.6)
				-- il triangolo di corde si accende per terra
				for i = 1, 3 do
					local a, b = st.pos[i], st.pos[(i % 3) + 1]
					S.part({ size = Vector3.new(0.6, 0.1, (b - a).Magnitude), color = cR, neon = true, transp = 0.4, life = 0.7,
						cf = CFrame.lookAt(S.ground((a + b) / 2) + UP * 0.08, S.ground(b) + UP * 0.08), shadow = false })
				end
			end },
			{ 1.55, function()
				if not (st.P and u.alive and w.item == item) then
					return
				end
				local P = st.P
				local from = { st.pos[1], st.pos[2], st.pos[3] }
				S.anim(0.18, function(x)
					for i = 1, 3 do
						st.pos[i] = from[i]:Lerp(P + UP * 0.75 + (from[i] - P - UP * 0.75) * 0.15, x * x)
					end
				end, function()
					if not (u.alive and w.item == item) then
						return
					end
					S.show("label", P + UP * 5, { tx = "CLAC!", c = cR, size = 1.3 })
					S.fx("pop", { c = c, pos = P + UP, r = 3 })
					S.shake(P, 0.4)
					local _, list = S.hit(u, P, 3.2, 9 * k, { knock = 4, up = 6, stun = 0.5, fx = item.fx, bag = bag })
					for j = 1, #list do
						S.status(list[j].u, "slow", 1.5, 0.5, u)
					end
				end)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					S.fade(stones[i], 0.4)
					S.fade(ropes[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bolasT or 0) then
				return
			end
			snare(ps, item, w)
		end,
	}
end
