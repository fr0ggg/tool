-- CEVICHE (stella T, strike): l'onda di succo di lime che travolge in avanti resta. In piu' accanto al
-- nemico cala un MEZZO LIME gigante con la faccia tagliata rivolta verso di lui: si strizza da solo, gira e
-- si schiaccia tre volte, "SPREMUTA!", e gli spruzza addosso un arco di succo (il cerchio e' l'avviso):
-- "ASPRO!", e lui va piu' piano. Nella pozza i cubetti di pesce si mettono in fila e diventano un PESCE
-- DI CUBETTI: "BLUB?". Fa un salto da delfino sopra di lui, "OPLA'!", e al secondo salto gli si tuffa
-- addosso: "PLUF!", uno spruzzo di succo che lo sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIND = Color3.fromRGB(95, 175, 55)
	local PULP = Color3.fromRGB(215, 240, 140)
	local JUICE = Color3.fromRGB(205, 240, 120)
	local FISH = Color3.fromRGB(250, 240, 235)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or RIND
		local cF = item.colors[1] or FISH
		local c = G.fxColor(item.fx, JUICE)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 5 + UP * 6
		local face = (P + UP * 2 - Q).Unit
		local L = 3.5
		local rind = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6), color = cR, life = L })
		local pulp = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.3, 4.3), color = PULP, neon = true, life = L })
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = JUICE, transp = 0.35, life = L })
		local cubes = {}
		local sizes = { 1.1, 1.5, 1.5, 1.1 }
		for i = 1, 4 do
			cubes[i] = S.part({ size = Vector3.new(sizes[i], sizes[i], sizes[i]), color = (i % 2 == 0) and Color3.fromRGB(245, 200, 190) or cF, transp = 1, life = L })
		end
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.6, 1.4), color = cF, transp = 1, life = L })
		-- fish = modo del pesce: "loose" cubetti sparsi, "fish" in fila; fp = posizione, fv = direzione
		local st = { pos = Q + UP * 12, tw = 0, sq = 0, pud = 0, mode = "loose", form = 0, fp = P - d * 4, fv = d }
		local loose = {}
		for i = 1, 4 do
			local an = i * 1.7
			loose[i] = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.6 + UP * 0.7
		end
		S.loop(function(dt, tt)
			if not rind.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + face) * CFrame.Angles(0, 0, st.tw)
			local s = 1 - 0.25 * st.sq
			rind.Size = Vector3.new(4.6 * (1 + 0.2 * st.sq), 4.6 * (1 + 0.2 * st.sq), 2.6 * s)
			rind.CFrame = cf * CFrame.new(0, 0, 0.9)
			pulp.CFrame = cf * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, math.pi / 2, 0)
			local D = 0.5 + 8 * st.pud
			puddle.Size = Vector3.new(0.2, D, D)
			puddle.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			local v = st.fv
			if v.Magnitude < 0.05 then
				v = d
			end
			local fcf = CFrame.lookAt(st.fp, st.fp + v.Unit)
			for i = 1, 4 do
				local inFish = fcf * CFrame.new(math.sin(tt * 9 + i) * 0.15, 0, (i - 2.5) * 1.25)
				local p = loose[i]:Lerp(inFish.Position, st.form) + UP * math.abs(math.sin(tt * 6 + i)) * 0.4 * (1 - st.form)
				cubes[i].CFrame = CFrame.new(p) * (fcf - fcf.Position)
			end
			tail.CFrame = fcf * CFrame.new(0, 0, 3.4) * CFrame.Angles(0, math.sin(tt * 14) * 0.4, 0)
			return S.alive(rec)
		end, L)
		local function leap(A, B, H, t, done)
			S.anim(t, function(a)
				st.fp = A:Lerp(B, a) + UP * (0.7 + H * 4 * a * (1 - a))
				st.fv = (B - A) + UP * H * 4 * (1 - 2 * a)
			end, done)
		end
		S.anim(0.3, function(a)
			st.pos = (Q + UP * 12):Lerp(Q, S.ease.out(a))
		end)
		S.say(Q + UP * 4, "SPREMUTA!", cR, 1)
		S.warn(P, 4, 0.95, c)
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.25, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.22, function(a)
					st.tw = st.tw + 0.12
					st.sq = math.sin(a * math.pi)
				end)
				for j = 1, 2 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = JUICE, neon = true, life = 0.5 })
					S.fly(drop, st.pos + face * 2, P + UP * 1 + side * ((j - 1.5) * 1.5), 0.4, 3)
				end
			end, "ceviche spremi")
		end
		S.seq({
			{ 1.0, function()
				S.anim(0.4, function(a)
					st.pud = S.ease.out(a)
				end)
			end },
			{ 1.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ASPRO!", c = JUICE, size = 1.2 })
				S.hit(u, P, 4, 9 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
				for i = 1, 4 do
					cubes[i].Transparency = 0
				end
				tail.Transparency = 0
				S.anim(0.4, function(a)
					st.form = S.ease.out(a)
				end)
			end },
			{ 1.4, function()
				S.anim(0.5, function(a)
					st.pos = Q:Lerp(Q + side * 6 + UP * 6, a)
					st.tw = st.tw + 0.3
				end)
				S.say(st.fp + UP * 2, "BLUB?", cF, 0.5)
			end },
			{ 1.7, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "OPLA'!", c = cF, size = 1 })
				leap(P - d * 4, P + d * 4, 6, 0.6)
			end },
			{ 1.95, function()
				S.warn(P, 4.2, 0.85, c)
			end },
			{ 2.35, function()
				if not S.alive(rec) then
					return
				end
				leap(P + d * 4, P, 7, 0.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "PLUF!", c = cF, size = 1.4 })
					S.fx("geyser", { c = JUICE, pos = P, r = 4 })
					S.show("ring", P + UP * 0.3, { c = JUICE, r = 6, n = 2 })
					S.hit(u, P, 4.2, 9 * k, { knock = 12, up = 16, fx = item.fx, bag = rec })
					for i = 1, 4 do
						loose[i] = P + Vector3.new(math.cos(i * 1.6), 0, math.sin(i * 1.6)) * 4 + UP * 0.7
					end
					S.anim(0.3, function(a)
						st.form = 1 - a
					end)
				end)
			end },
			{ 3.1, function()
				S.fade(rind, 0.3)
				S.fade(pulp, 0.3)
				S.fade(puddle, 0.3)
				S.fade(tail, 0.3)
				for i = 1, 4 do
					S.fade(cubes[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "ceviche")
		end,
	}
end
