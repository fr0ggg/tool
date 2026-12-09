-- CONTROLLER (stella J, buff): la modalita' combo che ti fa picchiare piu' forte resta. In piu' il joypad
-- gigante ti cade davanti e si mette a VIBRARE cosi' forte che cammina da solo sul pavimento, come un
-- telefono sul tavolo: "BZZZ... BZZZ..." fino ai piedi del nemico. Li' si accende il cerchio e la
-- vibrazione fa tremare la terra tre volte ("BRRR!"), poi il pad salta e ricade: "COMBO x3!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local GREY = Color3.fromRGB(120, 120, 130)
	local BTN = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 200, 90), Color3.fromRGB(60, 120, 240), Color3.fromRGB(250, 210, 50) }
	local R = 6

	local function rumble(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, BTN[3])
		-- il joypad fatto di pezzi: corpo, impugnature, croce e quattro tasti tondi
		local pad = {}
		local function add(spec, off)
			spec.life = 3.4
			pad[#pad + 1] = { p = S.part(spec), off = off }
		end
		add({ size = Vector3.new(4.4, 0.9, 2), color = cB }, CFrame.new())
		add({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cB }, CFrame.new(-2.2, -0.1, 0.7))
		add({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cB }, CFrame.new(2.2, -0.1, 0.7))
		add({ size = Vector3.new(1.2, 0.3, 0.4), color = cG }, CFrame.new(-1.3, 0.5, 0))
		add({ size = Vector3.new(0.4, 0.3, 1.2), color = cG }, CFrame.new(-1.3, 0.5, 0))
		for i = 1, 4 do
			local a = (i - 1) * math.pi / 2
			add({ shape = "Cylinder", size = Vector3.new(0.3, 0.55, 0.55), color = BTN[i], neon = true },
				CFrame.new(1.3 + math.cos(a) * 0.45, 0.5, math.sin(a) * 0.45) * CFrame.Angles(0, 0, math.pi / 2))
		end
		local st = { cf = u.root.CFrame * CFrame.new(0, 6, 0), jit = 0 }
		S.loop(function(dt, t)
			if not pad[1].p.Parent or t > 3.3 then
				return false
			end
			local j = st.jit
			local cf = st.cf * CFrame.new(math.sin(t * 70) * j, 0, math.cos(t * 55) * j) * CFrame.Angles(0, math.sin(t * 40) * j * 0.3, 0)
			for i = 1, #pad do
				pad[i].p.CFrame = cf * pad[i].off
			end
			return true
		end, 3.4)
		S.say(u.model, "MODALITA' COMBO!", BTN[4], 0.8)
		S.show("glyphs", u, { tx = "+", c = c, n = 6, mode = "burst", dur = 0.6 })
		local P, A, d
		S.seq({
			-- cade davanti a te, poi vibra e cammina fino al nemico
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				A = S.ground(G.pos(u))
				P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
				d = G.flatDir(A, P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				local from = st.cf.Position
				local land = A + d * 3 + UP * 1
				S.anim(0.25, function(a)
					st.cf = S.face(from:Lerp(land, a), d)
				end, function()
					st.jit = 0.35
					S.say(pad[1].p, "BZZZ... BZZZ...", c, 0.9)
					S.anim(0.75, function(a)
						st.cf = S.face(land:Lerp(P + UP * 1, a), d)
					end)
				end)
			end },
			{ 0.7, function()
				if P then
					S.warn(P, R, 1.9, c)
				end
			end },
			{ 1.3, function()
				st.jit = 0.6
			end },
		})
		for n = 1, 3 do
			G.after(1.25 + n * 0.4, function()
				if not (u.alive and P) then
					return
				end
				S.show("ring", P + UP * 0.3, { c = BTN[n], r = R, dur = 0.35 })
				S.show("label", P + UP * 5, { tx = "BRRR!", c = BTN[n], size = 0.8 })
				S.shake(P, 0.5)
				S.hit(u, P, R, 2.5 * k, { knock = 4, up = 6, fx = item.fx, bag = bag })
			end, "controller")
		end
		S.seq({
			{ 2.55, function()
				st.jit = 0
				if P then
					local base = P + UP * 1
					S.anim(0.35, function(a)
						st.cf = S.face(base + UP * (8 * math.sin(a * math.pi)), d) * CFrame.Angles(a * math.pi * 2, 0, 0)
					end)
				end
			end },
			{ 2.9, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 7, { tx = "COMBO x3!", c = BTN[4], size = 1.3 })
				S.show("confetti", P + UP * 2, { c = BTN[1], c2 = BTN[3], n = 14 })
				S.fx("nova", { c = c, pos = P + UP, r = R })
				S.hit(u, P, R, 6 * k, { knock = 30, up = 20, fx = item.fx, bag = bag })
			end },
			{ 3.1, function()
				for i = 1, #pad do
					S.fade(pad[i].p, 0.3)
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
			rumble(ps, item)
		end,
	}
end
