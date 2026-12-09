-- SICCITA' (stella K, aura): la terra secca che prosciuga i nemici e ti passa la loro vita resta. In piu'
-- sotto il nemico il terreno si spacca in tante zolle (il cerchio color sabbia e' l'avviso) e accanto a lui
-- spunta un cactus assetato con la cannuccia: "SETE...". Infila la cannuccia e "SLURP! SLURP!" gli beve le
-- forze a sorsi; poi le zolle secche si arricciano e scattano su, "CRAC!", e il cactus, contento, fa un
-- ruttino: "BURP! GRAZIE!", e ti manda una goccia d'acqua che ti cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(205, 165, 105)
	local BROWN = Color3.fromRGB(125, 85, 50)
	local GREEN = Color3.fromRGB(70, 150, 70)
	local WATER = Color3.fromRGB(80, 170, 255)
	local NT = 6

	local function dry(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SAND
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, cS)
		local L = 3.4
		local tiles = {}
		for i = 1, NT do
			local a = i * (math.pi * 2 / NT)
			local o = Vector3.new(math.cos(a), 0, math.sin(a))
			tiles[i] = { o = o, p = S.part({ size = Vector3.new(2.2, 0.3, 2.2), color = (i % 2 == 0) and cS or cB, mat = "Slate", life = L }) }
		end
		local Q = S.ground(P + side * 3.2)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1.3, 1.3), color = GREEN, mat = "Grass", life = L })
		local armL = S.part({ size = Vector3.new(0.5, 1.2, 0.5), color = GREEN, mat = "Grass", life = L })
		local armR = S.part({ size = Vector3.new(0.5, 1.2, 0.5), color = GREEN, mat = "Grass", life = L })
		local straw = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.22, 0.22), color = Color3.fromRGB(240, 70, 80), life = L })
		-- st.y = cactus che esce da terra, st.fat = pancia piena, st.reach = cannuccia allungata, st.curl = zolle arricciate
		local st = { y = -3.5, fat = 1, reach = 0, curl = 0, shake = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			for i = 1, NT do
				local tl = tiles[i]
				local wob = st.shake * math.sin(t * 40 + i) * 0.08
				local base = CFrame.lookAt(P + tl.o * 1.5 + UP * (0.15 + st.curl * 1.2), P + tl.o * 3 + UP * (0.15 + st.curl * 1.2))
				tl.p.CFrame = base * CFrame.Angles(st.curl * 1.1 + wob, 0, 0)
			end
			local B = Q + UP * (1.6 + st.y)
			local f = st.fat
			body.Size = Vector3.new(3.2, 1.3 * f, 1.3 * f)
			body.CFrame = CFrame.new(B) * CFrame.Angles(0, 0, math.pi / 2)
			armL.CFrame = CFrame.new(B + side * (0.65 * f + 0.3) + UP * (0.4 + math.sin(t * 6) * 0.15))
			armR.CFrame = CFrame.new(B - side * (0.65 * f + 0.3) + UP * (0.4 - math.sin(t * 6) * 0.15))
			local mouth = B + UP * 0.9 - side * 0.5
			local tip = mouth:Lerp(P + UP * 2.4, st.reach)
			local seg = tip - mouth
			local len = math.max(0.4, seg.Magnitude)
			straw.Size = Vector3.new(len, 0.22, 0.22)
			straw.CFrame = CFrame.lookAt((mouth + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			return t < L
		end, L)
		S.say(Q + UP * 5, "SETE...", GREEN, 0.9)
		S.warn(P, 4, 0.7, c)
		S.anim(0.35, function(a)
			st.y = -3.5 * (1 - S.ease.back(a))
		end)
		local function sip(n)
			if not u.alive then
				return
			end
			S.show("label", P + UP * (5 + n * 0.5), { tx = "SLURP!", c = WATER, size = 0.8 + n * 0.15 })
			S.hit(u, P, 4, 3 * k, { fx = item.fx, bag = bag })
			local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WATER, neon = true, life = 0.6 })
			S.fly(drop, P + UP * 2.4, Q + UP * 2.4, 0.3, 0.5, function()
				S.remove(drop)
			end)
			S.anim(0.25, function(a)
				st.fat = 1 + 0.25 * (n - 1) + 0.25 * a
			end)
		end
		S.seq({
			{ 0.5, function()
				S.anim(0.25, function(a)
					st.reach = a
				end)
			end },
			{ 0.85, function() sip(1) end },
			{ 1.25, function() sip(2) end },
			{ 1.4, function()
				st.shake = 1
				S.anim(0.2, function(a)
					st.reach = 1 - a
				end)
				S.say(P + UP * 6, "CRIC...", cB, 0.5)
				S.warn(P, 4, 0.65, cB)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				st.shake = 0
				S.anim(0.18, function(a)
					st.curl = a
				end)
				S.show("label", P + UP * 6, { tx = "CRAC!", c = cB, size = 1.3 })
				S.fx("poof", { c = cS, pos = P + UP, r = 3.5 })
				S.hit(u, P, 4, 7 * k, { up = 18, knock = 8, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				S.say(body, "BURP! GRAZIE!", GREEN, 0.8)
				if not (u.alive and u.root) then
					return
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WATER, neon = true, life = 1 })
				S.fly(drop, Q + UP * 3, G.pos(u) + UP * 2, 0.5, 4, function()
					S.remove(drop)
					if u.alive then
						G.heal(u, 5 * k, u)
					end
				end)
			end },
			{ 3.0, function()
				for i = 1, NT do
					S.fade(tiles[i].p, 0.3)
				end
				S.fade(body, 0.3)
				S.fade(armL, 0.3)
				S.fade(armR, 0.3)
				S.fade(straw, 0.3)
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
				dry(ps, item)
			end, "siccita")
		end,
	}
end
