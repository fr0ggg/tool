-- LEVITAZIONE (stella H, movimento): fluttui via come sempre, ma un po' di magia ti scappa di mano: sotto
-- il nemico il terreno si stacca come un'ISOLETTA rotonda col suo ciuffo d'erba (cerchio lilla: l'avviso)
-- e sale piano piano portandolo in alto, tra sassolini che galleggiano: "EHI, VOLO?!". Lassu' l'isoletta
-- si capovolge di colpo, "OPLA'!", e gli ricade addosso a testa in giu': "SBADABAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 55)
	local GRASS = Color3.fromRGB(90, 170, 70)
	local LILAC = Color3.fromRGB(200, 160, 255)

	local function island(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or LILAC)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local R = 4.5
		local dirt = S.part({ shape = "Cylinder", size = Vector3.new(1.6, R * 2, R * 2), color = DIRT, mat = "Ground", life = 3.4 })
		local turf = S.part({ shape = "Cylinder", size = Vector3.new(0.4, R * 2 + 0.2, R * 2 + 0.2), color = GRASS, mat = "Grass", life = 3.4 })
		local tuft = S.part({ size = Vector3.new(0.6, 1.2, 0.6), color = GRASS, mat = "Grass", life = 3.4 })
		local rocks = {}
		for i = 1, 4 do
			rocks[i] = S.part({ size = Vector3.new(0.6, 0.5, 0.6), color = DIRT, mat = "Slate", life = 2.4 })
		end
		local st = { y = -0.75, flip = 0 }
		local function put(t)
			local base = CFrame.new(P + UP * st.y) * CFrame.Angles(st.flip, 0, 0)
			local zz = CFrame.Angles(0, 0, math.rad(90))
			if dirt.Parent then
				dirt.CFrame = base * zz
				turf.CFrame = base * CFrame.new(0, 0.9, 0) * zz
				tuft.CFrame = base * CFrame.new(1.5, 1.6, 0.8)
			end
			for i = 1, 4 do
				if rocks[i].Parent then
					local a = i * 1.57 + t * 1.5
					rocks[i].CFrame = CFrame.new(P + UP * (st.y * 0.8 + math.sin(t * 3 + i) * 0.6) + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 1.2))
				end
			end
		end
		put(0)
		S.warn(P, R, 0.7, c)
		S.say(u.model, "OPS, TROPPA MAGIA!", c, 0.8)
		S.fx("uproot", { pos = P, r = R })
		S.seq({
			-- l'isoletta sale col nemico sopra
			{ 0.75, function()
				if not u.alive then
					return
				end
				local n, list = S.hit(u, P, R, 2 * k, { knock = 0, up = 32, fx = item.fx, bag = bag })
				for j = 1, n do
					S.status(list[j].u, "lift", 1, 1, u)
					S.say(list[j].u.model, "EHI, VOLO?!", Color3.new(1, 1, 1), 0.9)
				end
				S.anim(0.9, function(a, dt)
					st.y = -0.75 + 8 * S.ease.out(a)
					put(a * 0.9)
				end)
			end },
			-- si capovolge
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.warn(P, R + 0.5, 0.6, c)
				S.say(P + UP * 12, "OPLA'!", c, 0.6)
				S.anim(0.3, function(a)
					st.flip = math.pi * S.ease.inOut(a)
					put(0.9 + a)
				end)
			end },
			-- ricade
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.y = 7.25 - 6.5 * a * a
					put(1.2 + a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBADABAM!", c = c, size = 1.3 })
					S.fx("quake", { pos = P, r = 6 })
					S.show("props", P + UP, { c = DIRT, n = 8, mode = "cube" })
					S.hit(u, P, R + 0.5, 10 * k, { knock = 25, stun = 0.5, fx = item.fx, bag = bag })
					for i = 1, 4 do
						S.remove(rocks[i])
					end
					G.after(0.6, function()
						S.fade(dirt, 0.4)
						S.fade(turf, 0.4)
						S.fade(tuft, 0.4)
					end, "levitazione")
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
			island(ps, item)
		end,
	}
end
