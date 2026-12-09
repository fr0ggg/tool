-- TAMBURELLO (stella L, throw): il tamburello che tintinna e torna in mano resta. Al primo lancio e poi ogni
-- quattro un tamburello GIGANTE fa una capriola in cielo e cade a coperchio sopra il nemico: "SOTTO!" (la
-- sua ombra e' l'avviso). Da fuori un manone ci batte sopra, "TAM!" e "TAM!!", e la pelle si affossa sulla
-- testa di chi e' dentro. Poi lo scuote tutto, "CIK CIK CIK...", e lo ribalta via: "TSCIAAAK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(220, 180, 120)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local SKIN = Color3.fromRGB(245, 230, 200)
	local R = 5.5
	local NR = 10

	local function cover(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.tambBusy = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local L = 3.1
		local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = SKIN, mat = "Fabric", life = L })
		local dent = S.part({ shape = "Ball", size = Vector3.new(3, 1, 3), color = SKIN, mat = "Fabric", life = L })
		local rim, jing = {}, {}
		for i = 1, NR do
			rim[i] = S.part({ size = Vector3.new(0.5, 3.6, 3.6), color = cW, mat = "Wood", life = L })
			if i % 2 == 0 then
				jing[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = cG, mat = "Metal", life = L })
			end
		end
		local hand = S.part({ shape = "Ball", size = Vector3.new(3, 2.2, 3.6), color = Color3.fromRGB(250, 220, 190), life = L })
		local st = { y = 22, flip = 0, push = 0, shake = 0, hy = 12, tilt = 0 }
		S.loop(function(dt, t)
			if not skin.Parent then
				return false
			end
			local jit = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.35 * st.shake
			local base = CFrame.new(P + UP * st.y + jit) * CFrame.Angles(st.flip + st.tilt, t * 0.5, 0)
			skin.CFrame = base * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			dent.CFrame = base * CFrame.new(0, 3.6 - st.push * 1.2, 0)
			for i = 1, NR do
				local a = (i / NR) * math.pi * 2
				rim[i].CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(R, 1.8, 0)
				if jing[i] then
					jing[i].CFrame = base * CFrame.Angles(0, a + 0.3, 0) * CFrame.new(R + 0.1, 1.8, 0) * CFrame.Angles(t * 6 * (1 + st.shake * 4), 0, 0)
				end
			end
			hand.CFrame = CFrame.new(P + UP * (st.y + 4 + st.hy)) * CFrame.Angles(0, t * 0.5, 0)
			return t < L
		end, L)
		S.warn(P, R, 0.8, c)
		S.say(u.model, "SOTTO!", cG, 0.6)
		S.anim(0.8, function(a)
			st.y = 22 * (1 - a * a)
			st.flip = (1 - a) * math.pi * 2
		end, function()
			if not u.alive then
				return
			end
			S.fx("thud", { pos = P, r = R })
			S.show("label", P + UP * 8, { tx = "TONF!", c = cW, size = 1.1 })
			S.hit(u, P, R, 4 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
			S.warn(P, R, 1.4, c)
		end)
		local function tam(word, n)
			S.anim(0.12, function(a)
				st.hy = 6 * (1 - a)
				st.push = a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = word, c = c, size = 1 + n * 0.2 })
				S.show("ring", P + UP * 4, { c = cG, r = R })
				S.hit(u, P, R, 3 * k, { knock = 0, up = 6, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.hy = 6 * a
					st.push = 1 - a
				end)
			end)
		end
		S.anim(0.4, function(a)
			st.hy = 12 - 6 * a
		end)
		S.seq({
			{ 1.3, function()
				tam("TAM!", 1)
			end },
			{ 1.75, function()
				tam("TAM!!", 2)
			end },
			{ 2.1, function()
				S.say(P + UP * 9, "CIK CIK CIK...", cG, 0.5)
				S.warn(P, R + 1, 0.6, c)
				S.anim(0.6, function(a)
					st.shake = a
				end)
			end },
			{ 2.7, function()
				st.shake = 0
				S.anim(0.35, function(a)
					st.y = 9 * a
					st.tilt = a * 2.4
					st.hy = 6 + 10 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TSCIAAAK!", c = c, size = 1.4 })
				S.show("sparkle", P + UP * 3, { c = cG, n = 10 })
				local _, list = S.hit(u, P, R + 1, 8 * k, { knock = 24, up = 22, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 2)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tambBusy or 0) then
				return
			end
			G.after(0.15, function()
				cover(ps, item, w)
			end, "tamburello")
		end,
	}
end
