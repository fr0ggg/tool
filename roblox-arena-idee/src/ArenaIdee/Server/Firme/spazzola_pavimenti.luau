-- SPAZZOLA DA PAVIMENTO (stella N, melee): le quattro grattate a ogni colpo restano. Al primo colpo e poi
-- ogni quarto la spazzola ti scappa di mano, si gira con le setole in giu' e diventa uno SKATE di saggina:
-- "SPAZZO-SKATE!". Sfreccia lungo la corsia fino al nemico, fa un saltello sopra di lui (il cerchio avvisa)
-- e gli atterra addosso strofinando: "GRAT! GRAT! GRAT! GRAT!". Poi una spinta di coda: "TUTTO LUSTRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 85)
	local BRISTLE = Color3.fromRGB(235, 200, 80)
	local FOAM = Color3.fromRGB(235, 245, 255)

	local function skate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.skateT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cB = item.colors[2] or BRISTLE
		local c = G.fxColor(item.fx, cB)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u) + d * 3)
		local L = 2.8
		local block = S.part({ size = Vector3.new(1.6, 0.6, 3.6) * sz, color = cW, mat = "Wood", life = L })
		local hairs = {
			S.part({ size = Vector3.new(0.6, 0.5, 3.2) * sz, color = cB, mat = "Fabric", life = L }),
			S.part({ size = Vector3.new(0.6, 0.5, 3.2) * sz, color = cB, mat = "Fabric", life = L }),
		}
		-- pos = centro della spazzola; flip = giro in aria; nose = tavola impennata; jig = strofinata
		local st = { pos = G.pos(u) + UP * 3, flip = 0, nose = 0, jig = 0, look = d }
		S.loop(function(dt, t)
			if st.done or not block.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos + st.look * st.jig, st.pos + st.look * (st.jig + 1)) * CFrame.Angles(st.nose, 0, st.flip)
			block.CFrame = cf * CFrame.new(0, 0.55 * sz, 0)
			hairs[1].CFrame = cf * CFrame.new(0.45 * sz, 0, 0)
			hairs[2].CFrame = cf * CFrame.new(-0.45 * sz, 0, 0)
			return true
		end, L)
		S.say(u.model, "SPAZZO-SKATE!", cB, 0.7)
		local from = st.pos
		S.anim(0.35, function(a)
			st.pos = from:Lerp(A + UP * 0.3 * sz, a) + UP * 3 * math.sin(a * math.pi)
			st.flip = math.pi * (1 + a)
		end, function()
			S.fx("thud", { pos = A, r = 1.5 })
		end)
		local stop = P - d * 3
		local len = (stop - A).Magnitude
		local lane = S.part({ size = Vector3.new(2.4, 0.12, math.max(1, len)), cf = CFrame.lookAt((A + stop) / 2 + UP * 0.1, stop + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.3 })
		S.warn(P, 4, 2.25, c)
		S.seq({
			{ 0.7, function()
				if not (u.alive and block.Parent) then
					return
				end
				S.fade(lane, 0.4)
				local seen = {}
				local prev = st.pos
				S.anim(0.4, function(a)
					local cur = A:Lerp(stop, a) + UP * 0.3 * sz
					st.pos = cur
					st.nose = -0.15
					S.sweep(u, prev, cur, 2, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
			end },
			{ 1.1, function()
				S.show("label", stop + UP * 4, { tx = "HOP!", c = cB, size = 0.8 })
				local p0 = st.pos
				S.anim(0.35, function(a)
					st.pos = p0:Lerp(P + UP * 1.8, a) + UP * 4 * math.sin(a * math.pi)
					st.nose = -0.6 * math.sin(a * math.pi)
				end)
			end },
		})
		for i = 1, 4 do
			S.seq({ { 1.45 + (i - 1) * 0.16, function()
				if not (u.alive and block.Parent) then
					return
				end
				st.jig = (i % 2 == 0) and -0.8 or 0.8
				S.show("label", P + UP * (4 + i * 0.6), { tx = "GRAT!", c = cW, size = 0.6 })
				S.show("props", P + UP * 1.5, { c = FOAM, n = 3, mode = "ball", size = 0.3 })
				S.hit(u, P, 3.5, 1.5 * k, { knock = 1, slow = 1, fx = item.fx, bag = bag })
			end } })
		end
		S.seq({ { 2.2, function()
			if not (u.alive and block.Parent) then
				return
			end
			st.jig = 0
			st.done = true
			S.show("label", P + UP * 7, { tx = "TUTTO LUSTRO!", c = cB, size = 1.2 })
			S.show("sparkle", P + UP * 2, { c = FOAM, n = 12 })
			S.hit(u, P, 4, 5 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
			S.fly(block, block.Position, S.ground(P + d * 8) + UP, 0.45, 4)
			S.fade(block, 0.5)
			S.fade(hairs[1], 0.3)
			S.fade(hairs[2], 0.3)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.skateT or 0) then
				return
			end
			skate(ps, item, w)
		end,
	}
end
