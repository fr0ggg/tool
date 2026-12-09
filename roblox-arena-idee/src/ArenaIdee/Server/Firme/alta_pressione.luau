-- ALTA PRESSIONE (stella M, force): l'anticiclone che spinge via tutto resta. Al primo colpo e poi ogni
-- quattro sul nemico piomba dal cielo la grande calamita delle previsioni del tempo con la "A" di ALTA
-- PRESSIONE, come quelle attaccate sulla cartina in TV: "TAC!" (il cerchio e' l'avviso). Attorno si allargano
-- le isobare, e dalla A spunta un sole paffuto che gonfia le guance e soffia: "FFFUUU!", spazzando via tutti.
-- "BEL TEMPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAG = Color3.fromRGB(70, 130, 230)
	local LET = Color3.fromRGB(250, 250, 255)
	local SUN = Color3.fromRGB(255, 215, 60)
	local EYE = Color3.fromRGB(60, 40, 20)

	local function magnet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[2] or MAG
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = cM, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.6, 6.6), color = Color3.fromRGB(40, 40, 50), life = L })
		local bars = {
			S.part({ size = Vector3.new(0.6, 3.6, 0.5), color = LET, life = L }),
			S.part({ size = Vector3.new(0.6, 3.6, 0.5), color = LET, life = L }),
			S.part({ size = Vector3.new(1.5, 0.5, 0.5), color = LET, life = L }),
		}
		local sun = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cS, neon = true, life = L, transp = 1 })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L, transp = 1 }),
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L, transp = 1 }),
			S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = EYE, life = L, transp = 1 }),
		}
		local iso = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = c, neon = true, transp = 0.6, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = c, neon = true, transp = 0.6, life = L }),
		}
		local st = { y = 16, sun = 0, cheek = 0, iso = 0 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			local base = CFrame.lookAt(P + UP * (0.4 + st.y), P + UP * (0.4 + st.y) - d)
			disc.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = base * CFrame.new(0, -0.15, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bars[1].CFrame = base * CFrame.new(-0.75, 2.1, 0) * CFrame.Angles(0, 0, -0.32)
			bars[2].CFrame = base * CFrame.new(0.75, 2.1, 0) * CFrame.Angles(0, 0, 0.32)
			bars[3].CFrame = base * CFrame.new(0, 1.6, 0)
			local sp = base * CFrame.new(0, 4 + 2.5 * st.sun, 0)
			local g = 1 + 0.3 * st.cheek
			sun.Size = Vector3.new(2.6, 2.6, 2.6) * g * math.max(0.1, st.sun)
			sun.CFrame = sp
			eyes[1].CFrame = sp * CFrame.new(-0.5, 0.4, -1.2 * g)
			eyes[2].CFrame = sp * CFrame.new(0.5, 0.4, -1.2 * g)
			eyes[3].CFrame = sp * CFrame.new(0, -0.45, -1.25 * g)
			for i = 1, 2 do
				local r = 2 + ((st.iso + i * 0.5) % 1) * 13
				iso[i].Size = Vector3.new(0.1, r, r)
				iso[i].Transparency = (st.iso > 0) and (0.4 + 0.5 * ((st.iso + i * 0.5) % 1)) or 1
				iso[i].CFrame = CFrame.new(P + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.show("bubble", P + UP * 10, { tx = "ANTICICLONE IN ARRIVO!", c = cM })
		S.warn(P, 3.5, 0.7, c)
		S.anim(0.7, function(a)
			st.y = 16 * (1 - a * a)
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TAC!", c = cM, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, up = 6, fx = item.fx, bag = bag })
				S.warn(P, 7, 0.9, c)
				sun.Transparency = 0
				for i = 1, 3 do
					eyes[i].Transparency = 0
				end
				S.anim(0.35, function(a)
					st.sun = S.ease.back(a)
				end)
				S.anim(0.9, function(a)
					st.iso = a * 2
				end)
			end },
			{ 1.1, function()
				S.say(sun, "FFF...", cS, 0.4)
				S.anim(0.45, function(a)
					st.cheek = a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.cheek = 0
				S.show("label", P + UP * 9, { tx = "FFFUUU!", c = cS, size = 1.4 })
				S.show("ring", P + UP, { c = c, r = 7, n = 3 })
				S.fx("force", { c = c, mode = "repel", pos = P, r = 7, time = 0.4 })
				S.hit(u, P, 7, 8 * k, { knock = 42, up = 6, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.say(sun, "BEL TEMPO!", cS, 0.6)
			end },
			{ 2.3, function()
				S.fade(disc, 0.5)
				S.fade(rim, 0.5)
				S.fade(sun, 0.5)
				for i = 1, 3 do
					S.fade(bars[i], 0.5)
					S.fade(eyes[i], 0.5)
				end
				S.fade(iso[1], 0.3)
				S.fade(iso[2], 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			magnet(ps, item)
		end,
	}
end
