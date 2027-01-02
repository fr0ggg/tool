-- SARCHIELLO (stella Q, melee): le tre graffiate normali restano. Al primo colpo e poi ogni quarto le tre
-- punte si piantano per terra e corrono fino al nemico aprendo TRE SOLCHI DRITTI ("SOLCHI DRITTI!", la
-- striscia e' l'avviso), che lo rallentano. Poi attorno a lui spuntano dal prato tre punte giganti a
-- uncino: "ERBACCIA!". Il cerchio lampeggia, le punte si chiudono e lo sradicano in aria: "SRADICATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local GREEN = Color3.fromRGB(70, 160, 80)
	local SOIL = Color3.fromRGB(80, 55, 35)

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function furrows(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.claT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[2] or STEEL
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 120))
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = O + d * 2
		local len = math.max(3, (P - A).Magnitude + 2)
		local L = 2.9
		local lane = S.part({ size = Vector3.new(4.2, 0.1, len), color = c, neon = true, transp = 0.55, life = 0.9 })
		lane.CFrame = CFrame.lookAt(A + d * (len / 2) + UP * 0.08, A + d * len + UP * 0.08)
		S.say(G.pos(u) + UP * 5, "SOLCHI DRITTI!", cG, 0.6)
		S.warn(P, 3, 0.6, c)
		local ruts = {}
		for i = 1, 3 do
			ruts[i] = S.part({ size = Vector3.new(0.7, 0.2, 0.2), color = SOIL, mat = "Ground", life = L })
		end
		local seen = {}
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local last = A
			S.anim(0.4, function(a)
				local q = A + d * (len * a)
				for i = 1, 3 do
					local off = side * ((i - 2) * 1.4) + UP * 0.1
					bar(ruts[i], A + off, q + off, 0.7)
				end
				S.sweep(u, last + UP, q + UP, 2.2, 4 * k, { slow = 1.5, knock = 3, fx = item.fx, bag = bag }, seen)
				last = q
			end)
			S.show("props", P + UP, { mode = "cube", c = SOIL, n = 6, size = 0.35 })
		end, "sarchiello solchi")
		-- le tre punte giganti a uncino attorno al nemico
		local tines = {}
		for i = 1, 3 do
			tines[i] = {
				low = S.part({ size = Vector3.new(0.6, 4, 0.6), color = cS, mat = "Metal", life = L }),
				hook = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.6, 1.4), color = cS, mat = "Metal", life = L }),
				ang = (i - 1) * math.pi * 2 / 3,
			}
		end
		local st = { rise = -5, lean = 0, lift = 0 }
		S.loop(function()
			if not tines[1].low.Parent then
				return false
			end
			for i = 1, 3 do
				local t = tines[i]
				local out = Vector3.new(math.cos(t.ang), 0, math.sin(t.ang))
				local base = P + out * (3.6 - st.lean * 1.6) + UP * (st.rise + st.lift)
				local cf = CFrame.lookAt(base, base - out) * CFrame.Angles(-st.lean * 0.7, 0, 0)
				t.low.CFrame = cf * CFrame.new(0, 2, 0)
				t.hook.CFrame = cf * CFrame.new(0, 4.4, -0.5)
			end
			return u.alive
		end, L)
		G.after(1.05, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 7, "ERBACCIA!", cG, 0.7)
			S.warn(P, 3.6, 0.75, c)
			S.show("props", P + UP * 0.5, { mode = "wedge", c = cG, n = 6, size = 0.4 })
			S.anim(0.35, function(a)
				st.rise = -5 + 5 * S.ease.back(a)
			end)
		end, "sarchiello punte")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			S.anim(0.15, function(a)
				st.lean = a
			end, function()
				S.show("label", P + UP * 6, { tx = "GRAF!", c = cS, size = 1.2 })
				S.hit(u, P, 3.6, 8 * k, { up = 16, knock = 4, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					st.lift = 5 * S.ease.out(a)
				end)
				S.say(P + UP * 9, "SRADICATA!", cG, 0.7)
			end)
		end, "sarchiello sradica")
		G.after(2.5, function()
			for i = 1, 3 do
				S.fade(tines[i].low, 0.3)
				S.fade(tines[i].hook, 0.3)
				S.fade(ruts[i], 0.3)
			end
		end, "sarchiello fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.claT or 0) then
				return
			end
			G.after(0.1, function()
				furrows(ps, item, w)
			end, "sarchiello")
		end,
	}
end
