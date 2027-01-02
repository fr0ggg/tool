-- BIGLIETTO D'AUGURI (stella R, shoot): i biglietti che si aprono in volo cantando restano. Al primo tiro e
-- poi ogni quattro, un BIGLIETTO gigante plana chiuso ai piedi del nemico: "C'E' POSTA PER TE!" (il cerchio
-- avvisa). Si apre come un libro e dalla piega salta su una torta di carta pop-up che lo sbalza in alto:
-- "POP!". Poi il biglietto canta a tutto volume, "BUON COMPLEANNOOO!", e le note lo stordiscono. Per finire
-- si richiude di scatto come un libro sbattuto: "CLAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 160, 190)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local WHITE = Color3.fromRGB(252, 250, 245)
	local W, H = 5, 6

	local function card(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cG = item.colors[2] or GOLD
		local cW = item.colors[3] or WHITE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local base = S.part({ size = Vector3.new(W, 0.2, H), color = cP, mat = "Fabric", life = L })
		local flap = S.part({ size = Vector3.new(W, 0.2, H), color = cP, mat = "Fabric", life = L })
		local tiers = {}
		for i = 1, 3 do
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 3.2 - i * 0.7, 3.2 - i * 0.7), color = (i == 2) and cG or cW, mat = "Fabric", life = L })
		end
		local cherry = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(220, 40, 60), life = L })
		-- phi = 0: chiuso (il lembo sta sopra la base, dalla parte di -d); phi = pi: aperto
		local st = { phi = 0, drop = 8, cake = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and base.Parent) then
				return false
			end
			local O = P + UP * (0.1 + st.drop)
			local flut = st.drop > 0 and math.sin(t * 10) * 0.15 or 0
			base.CFrame = CFrame.fromMatrix(O - d * H / 2, side, UP) * CFrame.Angles(flut, 0, 0)
			local v = -d * math.cos(st.phi) + UP * math.sin(st.phi)
			local n = side:Cross(v).Unit
			flap.CFrame = CFrame.fromMatrix(O + v * H / 2 + UP * 0.2, side, n)
			local hgt = 0
			for i = 1, 3 do
				local th = 1 * st.cake
				tiers[i].Size = Vector3.new(math.max(0.05, th), tiers[i].Size.Y, tiers[i].Size.Z)
				tiers[i].CFrame = CFrame.new(O + UP * (hgt + th / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				hgt = hgt + th
			end
			cherry.CFrame = CFrame.new(O + UP * (hgt + 0.3 * st.cake))
			cherry.Transparency = st.cake > 0.1 and 0 or 1
			return true
		end, L)
		S.say(P + UP * 9, "C'E' POSTA PER TE!", cP, 0.8)
		S.warn(P, 3.6, 0.95, c)
		S.anim(0.45, function(a)
			st.drop = 8 * (1 - a) * (1 - a)
		end)
		S.seq({
			{ 0.55, function()
				S.anim(0.35, function(a)
					st.phi = math.pi * S.ease.out(a)
					st.cake = S.ease.back(a)
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "POP!", c = cG, size = 1.2 })
				S.hit(u, P, 3.6, 5 * k, { knock = 0, up = 16, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "BUON COMPLEANNOOO!", c = cP, size = 1.1 })
				S.show("glyphs", P + UP * 3, { tx = "♪♫", c = cG, n = 10, mode = "burst", r = 4 })
				S.show("ring", P + UP * 1, { c = cP, r = 5, n = 2 })
				S.hit(u, P, 4.5, 2 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(P - d * 0.5, 3.8, 0.6, c)
			end },
			{ 2.0, function()
				S.anim(0.15, function(a)
					st.phi = math.pi * (1 - a * a)
					st.cake = 1 - a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CLAP!", c = cW, size = 1.4 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P - d * 0.5, 3.8, 7 * k, { knock = 22, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.5, function()
				st.on = false
				for _, p in ipairs({ base, flap, cherry, tiers[1], tiers[2], tiers[3] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				card(ps, item)
			end, "biglietto_auguri")
		end,
	}
end
