-- GAZPACHO (stella T, transform): diventi la zuppa fredda che scivola tra le gambe, come sempre. In piu' sotto
-- il nemico si allarga una pozza di gazpacho e arriva un CUCCHIAIO gigante che lo raccoglie per l'assaggio:
-- "ASSAGGIO!" (il cerchio avvisa). Il cucchiaio si ferma lassu' e qualcuno ci soffia sopra per raffreddarlo,
-- "FFFUUU...", una folata gelida che scende sul nemico (secondo cerchio)... "MA E' GIA' FREDDA!": "BRRR!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOMATO = Color3.fromRGB(215, 70, 50)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local ICE = Color3.fromRGB(170, 225, 255)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or TOMATO
		local c = G.fxColor(item.fx, ICE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = cT, life = L })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.8, 3.4), color = STEEL, mat = "Metal", life = L })
		local soup = S.part({ shape = "Ball", size = Vector3.new(2.1, 0.5, 2.8), color = cT, life = L, transp = 1 })
		local handle = S.part({ size = Vector3.new(0.5, 0.3, 6), color = STEEL, mat = "Metal", life = L })
		-- pos = punta del cucchiaio, fwd = verso del cucchiaio, tilt = inclinazione, r = raggio della pozza
		local st = { pos = P + side * 8 + UP * 9, fwd = -side, tilt = 0.3, r = 0 }
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			local rr = math.max(0.1, st.r * 2)
			pool.Size = Vector3.new(0.2, rr, rr)
			pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			local cf = CFrame.lookAt(st.pos, st.pos + st.fwd) * CFrame.Angles(st.tilt, 0, 0)
			bowl.CFrame = cf
			soup.CFrame = cf * CFrame.new(0, 0.2, 0)
			handle.CFrame = cf * CFrame.new(0, 0.4, 4.4) * CFrame.Angles(-0.25, 0, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.r = 3.6 * S.ease.back(a)
		end)
		S.say(P + UP * 6, "GAZPACHO FRESCO!", cT, 0.7)
		S.warn(P, 3.4, 0.95, c)
		local dip = P + side * 3.8 + UP * 0.4
		local from = st.pos
		S.anim(0.55, function(a)
			st.pos = from:Lerp(dip, S.ease.inOut(a))
		end)
		S.seq({
			{ 0.6, function()
				-- la cucchiaiata: passa sotto il nemico da un lato all'altro e risale
				local a0 = st.pos
				S.anim(0.4, function(a)
					st.pos = a0:Lerp(P - side * 2 + UP * 6, a) - UP * (2.5 * math.sin(a * math.pi))
					st.tilt = 0.3 - 0.3 * a
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				soup.Transparency = 0
				st.r = 1.5
				S.show("label", P + UP * 7, { tx = "ASSAGGIO!", c = cT, size = 1.1 })
				S.hit(u, P, 3.4, 5 * k, { knock = 4, up = 20, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				P = S.ground((e.alive and G.pos(e)) or P)
				S.show("label", P + UP * 9, { tx = "FFFUUU...", c = ICE, size = 1 })
				S.show("smoke", P + UP * 6, { c = ICE, c2 = Color3.new(1, 1, 1), n = 10, r = 3 })
				S.warn(P, 4.5, 0.7, c)
				S.anim(0.7, function(a)
					st.tilt = math.sin(a * math.pi * 6) * 0.08
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "MA E' GIA' FREDDA!", ICE, 0.8)
				S.show("sparkle", P + UP * 2, { c = ICE, n = 12 })
				S.fx("pulse", { c = ICE, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 6 * k, { knock = 8, freeze = 0.9, fx = item.fx, bag = bag })
			end },
			{ 2.35, function()
				S.show("label", P + UP * 5, { tx = "BRRR!", c = ICE, size = 1.2 })
				S.fade(pool, 0.4)
				S.fade(bowl, 0.4)
				S.fade(soup, 0.4)
				S.fade(handle, 0.4)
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
			end, "gazpacho")
		end,
	}
end
