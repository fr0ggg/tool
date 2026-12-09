-- TE ALLA MENTA (stella T, buff): versato dall'alto, rinfresca e sveglia tutta la squadra come sempre. In piu'
-- accanto al nemico compare un bicchierino col bordo d'oro e sopra una teiera d'argento che versa... e sale,
-- sale, "PIU' IN ALTO!", con il filo di te' tiepido che si allunga. Lassu' la teiera ondeggia, "OPS!", e il
-- filo gli passa addosso due volte, "SPLISH!" (il cerchio e' l'avviso). Poi sale ancora piu' su e lascia cadere
-- un'ultima goccia gigante dritta nel bicchiere: "PLIN!", che schizza fuori un'ondata di foglie di menta fresca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEA = Color3.fromRGB(190, 140, 50)
	local MINT = Color3.fromRGB(90, 200, 110)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local GOLD = Color3.fromRGB(235, 190, 70)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[1] or MINT
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cM)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local G0 = P + sd * 2.2
		local L = 3.5
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.3, 1.3), color = TEA, mat = "Glass", transp = 0.3, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.45, 1.45), color = cG, mat = "Metal", life = L })
		local pot = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.2, 2.4), color = SILVER, mat = "Metal", life = L })
		local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.35, 0.35), color = SILVER, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.9, 0.6), color = cG, life = L })
		local stream = S.part({ size = Vector3.new(0.25, 1, 0.25), color = TEA, mat = "Glass", transp = 0.2, life = L })
		-- h: altezza della teiera; sw: ondeggio (sposta il punto dove cade il filo); pour: filo acceso
		local st = { h = 6, sw = 0, pour = 1 }
		S.loop(function(dt, t)
			if not pot.Parent then
				return false
			end
			glass.CFrame = CFrame.new(G0 + UP * 1) * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = CFrame.new(G0 + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
			local foot = G0:Lerp(P, st.sw)
			local at = foot + UP * st.h - sd * 1.6
			local cf = CFrame.lookAt(at, at + sd) * CFrame.Angles(-0.5, 0, 0)
			pot.CFrame = cf
			knob.CFrame = cf * CFrame.new(0, 1.3, 0)
			spout.CFrame = cf * CFrame.new(0, 0.2, -1.4) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -0.5)
			local tip = foot + UP * (st.h - 0.6)
			local bottom = foot + UP * 2
			stream.Size = Vector3.new(0.25, math.max(0.2, (tip - bottom).Magnitude), 0.25)
			stream.CFrame = CFrame.new((tip + bottom) / 2)
			stream.Transparency = (st.pour > 0) and 0.2 or 1
			return u.alive
		end, L)
		local function rise(to, time)
			local from = st.h
			S.anim(time, function(a)
				st.h = from + (to - from) * S.ease.inOut(a)
			end)
		end
		local function sway(tx, dmg)
			if not u.alive then
				return
			end
			S.anim(0.4, function(a)
				st.sw = math.sin(a * math.pi)
			end)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = tx, c = TEA, size = 1 })
				S.hit(u, P, 3.8, dmg * k, { knock = 6, slow = 1, fx = item.fx, bag = bag })
			end, "te alla menta filo")
		end
		S.say(pot, "DALL'ALTO!", cG, 0.6)
		rise(16, 0.9)
		S.warn(P, 3.8, 1.1, c)
		S.seq({
			{ 0.4, function()
				S.show("label", G0 + UP * 9, { tx = "PIU' IN ALTO!", c = cM, size = 0.9 })
			end },
			{ 0.9, function()
				S.say(pot, "OPS!", cG, 0.4)
				sway("SPLISH!", 3)
			end },
			{ 1.1, function()
				if e.alive and (G.pos(e) - P).Magnitude < 6 then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 3.8, 0.6, c)
			end },
			{ 1.5, function()
				sway("SPLASH!", 3)
			end },
			{ 1.9, function()
				st.pour = 0
				rise(26, 0.4)
				S.show("label", G0 + UP * 12, { tx = "ANCORA PIU' SU!", c = cM, size = 1 })
				S.warn(G0, 5.5, 0.9, c)
			end },
			{ 2.4, function()
				local drop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.8, 1.4), color = TEA, mat = "Glass", transp = 0.15, life = 0.6 })
				S.fly(drop, G0 + UP * 25, G0 + UP * 2, 0.35, 0)
				S.fade(drop, 0.5)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				S.show("label", G0 + UP * 6, { tx = "PLIN!", c = cG, size = 1.3 })
				S.show("props", G0 + UP * 2, { c = cM, c2 = Color3.fromRGB(60, 150, 70), mode = "wedge", n = 10, r = 5 })
				S.show("ring", G0 + UP * 0.5, { c = cM, r = 6, dur = 0.5 })
				S.hit(u, G0, 5.5, 8 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
				S.say(u.model, "RINFRESCANTE!", cM, 0.8)
			end },
			{ 3.0, function()
				for _, p in ipairs({ glass, rim, pot, spout, knob, stream }) do
					S.fade(p, 0.4)
				end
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
			end, "te alla menta")
		end,
	}
end
