-- COSTINE (stella R, melee): i colpi glassati che ti ridanno vita restano. Al primo colpo e poi ogni
-- quattro un pennello da cucina gigante spennella la glassa sotto il nemico, "GLASSATA!" (la pozza lucida e'
-- l'avviso, e appiccica). Poi dal cielo cala un costato intero a gabbia, le costole piantate tutte attorno a
-- lui: "IN GABBIA... TORACICA!". Alla fine le costole schioccano verso l'esterno e lo sbalzano via: "SBONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(240, 230, 205)
	local GLAZE = Color3.fromRGB(130, 40, 25)
	local N = 6

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function cage(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.cgT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GLAZE
		local cM = item.colors[2] or Color3.fromRGB(120, 70, 40)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cG, mat = "Glass", life = L, cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
		local brush = S.part({ size = Vector3.new(2.2, 0.6, 1.2), color = Color3.fromRGB(235, 205, 140), life = 0.9 })
		local stick = S.part({ size = Vector3.new(0.3, 0.3, 3.5), color = Color3.fromRGB(150, 100, 60), mat = "Wood", life = 0.9 })
		S.say(P + UP * 5, "GLASSATA!", cG, 0.6)
		S.warn(P, 3.6, 0.6, c)
		S.anim(0.6, function(a)
			local sw = math.sin(a * math.pi * 4) * 2.5
			local bp = P + Vector3.new(sw, 0.5, sw * 0.3)
			brush.CFrame = CFrame.new(bp)
			stick.CFrame = CFrame.new(bp + Vector3.new(0, 1.2, 1.6)) * CFrame.Angles(0.7, 0, 0)
			local r = 1 + 7 * a
			pool.Size = Vector3.new(0.12, r, r)
		end, function()
			S.fade(brush, 0.2)
			S.fade(stick, 0.2)
		end)
		-- il costato: costole curve attorno, spina dorsale in cima
		local ribs = {}
		local knobs = {}
		for i = 1, N do
			ribs[i] = S.part({ shape = "Cylinder", color = BONE, life = L, cf = CFrame.new(P - UP * 30) })
			knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = BONE, life = L, cf = CFrame.new(P - UP * 30) })
		end
		local spine = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 0.9, 0.9), color = cM, life = L, cf = CFrame.new(P - UP * 30) })
		local st = { y = 16, out = 0 }
		S.loop(function(dt, t)
			if not spine.Parent then
				return false
			end
			local top = P + UP * (5 + st.y)
			spine.CFrame = CFrame.new(top)
			for i = 1, N do
				local a = (i - 0.5) * 2 * math.pi / N
				local rad = Vector3.new(math.cos(a), 0, math.sin(a))
				local foot = P + rad * (2.9 + st.out * 3) + UP * (st.y + st.out * 1.5)
				local mid = P + rad * (3.3 + st.out * 2) + UP * (2.8 + st.y)
				local tip = top + Vector3.new(math.cos(a) * 0.8, 0, 0)
				bar(ribs[i], foot, mid, 0.55)
				knobs[i].CFrame = CFrame.new(foot)
				-- seconda meta' della costola: dal gomito alla spina
				if i % 2 == 0 then
					knobs[i].CFrame = CFrame.new(mid)
				end
				ribs[i].Size = Vector3.new((tip - foot).Magnitude, 0.55, 0.55)
				ribs[i].CFrame = CFrame.lookAt((foot + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return u.alive
		end, L)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.6, 3 * k, { slow = 1.5, fx = item.fx, bag = bag })
				S.warn(P, 3.2, 0.6, BONE)
				S.anim(0.6, function(a)
					st.y = 16 * (1 - a * a)
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.shake(P, 0.4)
				S.show("label", P + UP * 8, { tx = "IN GABBIA... TORACICA!", c = BONE, size = 1 })
				local n, list = S.hit(u, P, 3.2, 5 * k, { stun = 0.8, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.9, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.out = S.ease.back(a)
				end)
				S.show("label", P + UP * 7, { tx = "SBONG!", c = cG, size = 1.3 })
				S.show("props", P + UP * 2, { c = cG, n = 6, mode = "ball" })
				S.hit(u, P, 5, 7 * k, { knock = 16, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.fade(spine, 0.4)
				S.fade(pool, 0.4)
				for i = 1, N do
					S.fade(ribs[i], 0.4)
					S.fade(knobs[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cgT or 0) then
				return
			end
			cage(ps, item, w)
		end,
	}
end
