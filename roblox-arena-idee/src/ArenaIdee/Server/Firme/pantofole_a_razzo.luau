-- PANTOFOLE A RAZZO (stella M, move): lo scatto in pantofole a razzo che abbrustolisce resta. Ma alla fine
-- le pantofole ti scappano dai piedi, "SENZA FRENI!", e impazziscono come due petardi attorno al nemico:
-- rimbalzano a zig-zag dove si accendono i cerchietti, "ZIG!", "ZAG!", "ZOG!". Poi salgono in alto da due
-- lati e si scontrano proprio sopra la sua testa, "SBONK!", ricadendogli addosso fumanti: "fsss...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 140, 190)
	local FLAME = Color3.fromRGB(255, 150, 40)
	local WHITE = Color3.fromRGB(250, 245, 240)

	local function runaway(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, FLAME)
		local e = S.enemy(u, 55)
		local O = S.ground(G.pos(u))
		local P = e and S.ground(G.pos(e)) or (O + S.dir(u, ps.aim) * 14)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local sl = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			sl[i] = {
				pos = O + side * s + UP * 0.5, look = d, spin = 0,
				body = S.part({ size = Vector3.new(1.3, 0.7, 2.6), color = cP, mat = "Fabric", life = L }),
				pom = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, mat = "Fabric", life = L }),
				fire = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, transp = 0.2, life = L }),
			}
		end
		S.loop(function(dt, t)
			if not sl[1].body.Parent then
				return false
			end
			for i = 1, 2 do
				local o = sl[i]
				o.spin = o.spin + dt * 9
				local cf = S.face(o.pos, o.look) * CFrame.Angles(0, 0, math.sin(o.spin) * 0.5)
				o.body.CFrame = cf
				o.pom.CFrame = cf * CFrame.new(0, 0.4, -1.1)
				local f = 0.7 + 0.4 * math.abs(math.sin(t * 30 + i))
				o.fire.Size = Vector3.new(f, f, f * 1.6)
				o.fire.CFrame = cf * CFrame.new(0, 0, 1.6 + f * 0.4)
			end
			return true
		end, L)
		S.say(u.model, "SENZA FRENI!", cP, 0.8)
		local function hop(i, to, time, arc, done)
			local o = sl[i]
			local from = o.pos
			if (to - from).Magnitude > 0.1 then
				o.look = to - from
			end
			S.anim(time, function(a)
				o.pos = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
			end, done)
		end
		-- tre rimbalzi a zig-zag attorno al nemico (ogni punto ha il suo cerchio prima)
		local bounces = { { 1, P + side * 2.5, 0.1, 0.7, "ZIG!" }, { 2, P - side * 2.5, 0.35, 1.0, "ZAG!" }, { 1, P + d * 2.5, 0.75, 1.35, "ZOG!" } }
		for j = 1, #bounces do
			local b = bounces[j]
			local spot = S.ground(b[2]) + UP * 0.5
			G.after(b[3], function()
				S.warn(spot, 3, b[4] - b[3], c)
			end, "pantofole avviso")
			G.after(b[4] - 0.35, function()
				hop(b[1], spot, 0.35, 4, function()
					if not u.alive then
						return
					end
					S.show("label", spot + UP * 4, { tx = b[5], c = cP, size = 0.9 })
					S.show("smoke", spot, { c = Color3.fromRGB(120, 120, 120), n = 3 })
					S.hit(u, spot, 3, 3 * k, { knock = 8, fx = item.fx, bag = bag })
				end)
			end, "pantofole rimbalzo")
		end
		-- scontro in aria sopra la sua testa
		G.after(1.45, function()
			S.warn(P, 4, 0.65, c)
			hop(1, P + side * 5 + UP * 7, 0.3, 2)
			hop(2, P - side * 5 + UP * 7, 0.3, 2)
		end, "pantofole salgono")
		G.after(1.8, function()
			hop(1, P + UP * 3.5, 0.3, 0)
			hop(2, P + UP * 3.5, 0.3, 0)
		end, "pantofole scontro")
		G.after(2.1, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SBONK!", c = c, size = 1.4 })
			S.fx("boom", { c = c, pos = P + UP * 3.5, r = 3 })
			S.shake(P, 0.6)
			S.hit(u, P, 4, 8 * k, { knock = 10, up = 18, stun = 0.5, fx = item.fx, bag = bag })
			hop(1, P + side * 1.2 + UP * 0.4, 0.25, 1)
			hop(2, P - side * 1.2 + UP * 0.4, 0.25, 1)
		end, "pantofole sbonk")
		G.after(2.5, function()
			S.say(P + UP * 3, "fsss...", WHITE, 0.6)
			S.show("smoke", P + UP, { c = Color3.fromRGB(90, 90, 90), n = 5 })
			for i = 1, 2 do
				S.fade(sl[i].body, 0.4)
				S.fade(sl[i].pom, 0.4)
				S.fade(sl[i].fire, 0.2)
			end
		end, "pantofole fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- aspetta la fine dello scatto
			G.after(0.55, function()
				runaway(ps, item)
			end, "pantofole a razzo")
		end,
	}
end
