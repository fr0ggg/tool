-- CEVICHE (stella T, strike): l'onda di succo di lime che travolge in avanti resta. In piu' accanto al
-- nemico cala un MEZZO LIME gigante con la faccia tagliata rivolta verso di lui: si strizza da solo, gira e
-- si schiaccia tre volte, "SPREMUTA!", e gli spruzza addosso un arco di succo (il cerchio e' l'avviso):
-- "ASPRO!", e lui va piu' piano. Poi la buccia vuota cade nella pozza e diventa una BARCHETTA: spunta una
-- foglia di coriandolo come vela, "VELA!", un soffio la gonfia e la barchetta surfa sull'onda di succo
-- fino a lui: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIND = Color3.fromRGB(95, 175, 55)
	local PULP = Color3.fromRGB(215, 240, 140)
	local JUICE = Color3.fromRGB(205, 240, 120)
	local LEAF = Color3.fromRGB(55, 150, 60)
	local WOOD = Color3.fromRGB(200, 170, 120)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or RIND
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
		local mast = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.18, 0.18), color = WOOD, transp = 1, life = L })
		local sail = S.part({ size = Vector3.new(0.1, 0.2, 0.2), color = LEAF, transp = 1, life = L })
		local wave = S.part({ shape = "Wedge", size = Vector3.new(4, 1.4, 1.6), color = JUICE, transp = 1, life = L })
		-- boat: 0 = mezzo lime in aria, 1 = barchetta nella pozza; bp = posizione della barca; sail = vela gonfia
		local st = { pos = Q + UP * 12, tw = 0, sq = 0, pud = 0, boat = 0, bp = P - d * 6, sail = 0, wave = 0 }
		S.loop(function(dt, tt)
			if not rind.Parent then
				return false
			end
			local D = 0.5 + 9 * st.pud
			puddle.Size = Vector3.new(0.2, D, D)
			puddle.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			if st.boat < 1 then
				local cf = CFrame.lookAt(st.pos, st.pos + face) * CFrame.Angles(0, 0, st.tw)
				local s = 1 - 0.25 * st.sq
				rind.Size = Vector3.new(4.6 * (1 + 0.2 * st.sq), 4.6 * (1 + 0.2 * st.sq), 2.6 * s)
				rind.CFrame = cf * CFrame.new(0, 0, 0.9)
				pulp.CFrame = cf * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, math.pi / 2, 0)
			else
				-- la barchetta: buccia a scafo, dondola sulle onde
				local bob = math.sin(tt * 7) * 0.12
				local B = CFrame.lookAt(st.bp + UP * (0.5 + bob + st.wave * 0.8), st.bp + UP * (0.5 + st.wave * 0.8) + d) * CFrame.Angles(0, 0, math.sin(tt * 5) * 0.1)
				rind.Size = Vector3.new(3, 1.6, 4.4)
				rind.CFrame = B
				pulp.Size = Vector3.new(0.3, 2.6, 4)
				pulp.CFrame = B * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, math.pi / 2, math.pi / 2)
				mast.CFrame = B * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local w = 0.2 + 2 * st.sail
				sail.Size = Vector3.new(0.1, 0.2 + 2 * st.sail, w)
				sail.CFrame = B * CFrame.new(0, 2, 0.2 + 0.3 * st.sail) * CFrame.Angles(0, math.pi / 2 + 0.25 * st.sail, 0)
				wave.CFrame = CFrame.lookAt(st.bp + UP * 0.7, st.bp + UP * 0.7 - d) * CFrame.new(0, 0, 1.8)
			end
			return S.alive(rec)
		end, L)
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
				-- la buccia vuota cade nella pozza
				local from = st.pos
				local to = st.bp + UP * 0.5
				S.anim(0.3, function(a)
					st.pos = from:Lerp(to, a) + UP * 3 * math.sin(a * math.pi)
					st.tw = st.tw + 0.2
				end, function()
					st.boat = 1
					S.show("ring", st.bp + UP * 0.3, { c = JUICE, r = 3, n = 1 })
					S.say(st.bp + UP * 3, "UNA BARCHETTA?", cR, 0.5)
				end)
			end },
			{ 1.7, function()
				if not S.alive(rec) then
					return
				end
				mast.Transparency = 0
				sail.Transparency = 0
				S.anim(0.25, function(a)
					st.sail = 0.4 * S.ease.back(a)
				end)
				S.show("label", st.bp + UP * 5, { tx = "VELA!", c = LEAF, size = 1 })
				P = (e and e.alive) and S.ground(G.pos(e)) or P
				S.warn(P, 4.2, 0.85, c)
			end },
			{ 2.05, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", st.bp - d * 2 + UP * 4, { tx = "FFFUU!", c = Color3.new(1, 1, 1), size = 0.8 })
				S.show("smoke", st.bp - d * 2 + UP * 2, { c = Color3.new(1, 1, 1), n = 3 })
				wave.Transparency = 0.3
				local from = st.bp
				S.anim(0.5, function(a)
					st.sail = 0.4 + 0.6 * math.min(1, a * 3)
					st.wave = math.sin(a * math.pi)
					st.bp = from:Lerp(P, S.ease.inOut(a))
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLASH!", c = cR, size = 1.4 })
					S.fx("geyser", { c = JUICE, pos = P, r = 4 })
					S.show("ring", P + UP * 0.3, { c = JUICE, r = 6, n = 2 })
					S.hit(u, P, 4.2, 9 * k, { knock = 14, up = 14, fx = item.fx, bag = rec })
					wave.Transparency = 1
				end)
			end },
			{ 2.9, function()
				S.fade(rind, 0.3)
				S.fade(pulp, 0.3)
				S.fade(puddle, 0.3)
				S.fade(mast, 0.3)
				S.fade(sail, 0.3)
				S.remove(wave)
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
