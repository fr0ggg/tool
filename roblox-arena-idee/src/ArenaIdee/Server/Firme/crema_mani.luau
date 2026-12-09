-- CREMA PER LE MANI (stella S, buff): la pelle diventa cosi' liscia che i colpi scivolano e tornano indietro,
-- come sempre. In piu' davanti al nemico atterra un TUBETTO gigante sdraiato con la chiavetta in fondo:
-- "UNA NOCCIOLINA DI CREMA...". La chiavetta gira e arrotola il tubetto da dietro, che si gonfia tutto, finche'
-- il tappo parte come un tappo di spumante, "POP!", dritto su di lui (il cerchio avvisa). Dietro esce una
-- striscia di crema che si allarga sotto i suoi piedi in un tappeto lucido: "SCIVOLONE!", e lui parte via
-- girando su se stesso. Il tubetto, tutto arrotolato, sospira: "FINITA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TUBE = Color3.fromRGB(250, 245, 250)
	local CAP = Color3.fromRGB(240, 150, 190)
	local CREAM = Color3.fromRGB(255, 252, 240)
	local GOLD = Color3.fromRGB(230, 190, 90)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or TUBE
		local cC = item.colors[2] or CAP
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local F = P - d * 5 + UP * 1.3
		local L = 3.1
		local body = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.2, 2.2), color = cT, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.3, 1.3), color = cC, life = L })
		local key = S.part({ size = Vector3.new(0.3, 2.6, 0.6), color = GOLD, mat = "Metal", life = L })
		local ribbon = S.part({ size = Vector3.new(1, 0.5, 0.1), color = CREAM, transp = 1, life = L })
		local mat = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = CREAM, mat = "Glass", transp = 1, life = L })
		-- len = lunghezza del tubetto, fat = gonfiore, turn = giro della chiavetta, y = caduta, capAt = tappo in volo
		local st = { len = 6, fat = 1, turn = 0, y = 10, rib = 0, mat = 0 }
		local axis = CFrame.lookAt(F, F + d) * CFrame.Angles(0, math.pi / 2, 0)
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local base = axis + UP * st.y
			body.Size = Vector3.new(st.len, 2.2 * st.fat, 2.2 * st.fat)
			body.CFrame = base * CFrame.new(-st.len / 2, 0, 0)
			if not st.capAt then
				cap.CFrame = base * CFrame.new(0.4, 0, 0)
			else
				cap.CFrame = CFrame.new(st.capAt) * CFrame.Angles(t * 15, 0, t * 9)
			end
			key.CFrame = base * CFrame.new(-st.len - 0.3, 0, 0) * CFrame.Angles(st.turn, 0, 0)
			if st.rib > 0 then
				local a = F + d * 0.2
				local b = F:Lerp(P + UP * 0.3, st.rib) + d * 0.5
				ribbon.Transparency = 0
				ribbon.Size = Vector3.new(1.2, 0.5, math.max(0.1, (b - a).Magnitude))
				ribbon.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			if st.mat > 0 then
				mat.Transparency = 0.15
				mat.Size = Vector3.new(0.15, 9 * st.mat, 9 * st.mat)
				mat.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, t * 0.5, math.pi / 2)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 10 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = F - UP, r = 2 })
			S.say(body, "UNA NOCCIOLINA DI CREMA...", cC, 0.8)
		end)
		S.warn(P, 3, 1.0, c)
		S.seq({
			{ 0.3, function()
				S.anim(0.7, function(a)
					st.turn = a * math.pi * 6
					st.len = 6 - 2.5 * a
					st.fat = 1 + 0.35 * a + math.sin(a * 40) * 0.04
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				local from = F + d * 0.4
				S.anim(0.15, function(a)
					st.capAt = from:Lerp(P + UP * 2, a)
				end, function()
					S.show("label", P + UP * 5, { tx = "POP!", c = cC, size = 1.1 })
					S.hit(u, P, 3, 5 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
					S.fly(cap, P + UP * 2, P + d * 6, 0.5, 5)
				end)
				st.fat = 1
				S.anim(0.4, function(a)
					st.rib = a
					st.len = 3.5 - 1.5 * a
				end)
			end },
			{ 1.2, function()
				S.warn(P, 4.5, 0.7, CREAM)
				S.anim(0.6, function(a)
					st.mat = S.ease.out(a)
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "SCIVOLONE!", c = cC, size = 1.2 })
				S.show("sparkle", P + UP, { c = CREAM, c2 = cC, n = 14, r = 4 })
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 32, slow = 1.5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.3, function()
				S.anim(0.3, function(a)
					st.len = 2 - 1.4 * a
					st.fat = 1 - 0.5 * a
				end)
				S.say(body, "FINITA...", cT, 0.6)
			end },
			{ 2.8, function()
				S.fade(body, 0.25)
				S.fade(cap, 0.25)
				S.fade(key, 0.25)
				S.fade(ribbon, 0.25)
				S.fade(mat, 0.25)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "crema mani")
		end,
	}
end
