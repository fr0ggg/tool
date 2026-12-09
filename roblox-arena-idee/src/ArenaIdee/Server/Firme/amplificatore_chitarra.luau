-- AMPLI (stella K, force): il muro di suono che spinge via tutto davanti a te resta. Al primo colpo e poi
-- ogni terzo, dall'ampli esce un CAVO nero che serpeggia per terra fino al nemico, e li' spunta un PEDALE
-- gigante con la lucina rossa: "PRONTI?". Dall'alto scende un grosso scarpone e "CLICK!" lo pesta: la
-- lucina diventa verde e dal pedale escono tre scariche a zig-zag di distorsione che lo fanno ballare,
-- poi "ZZZRANG!": l'ultima lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local BLACK = Color3.fromRGB(25, 25, 28)
	local BOOT = Color3.fromRGB(90, 60, 40)
	local RED = Color3.fromRGB(255, 40, 40)
	local LIME = Color3.fromRGB(80, 255, 90)
	local NC = 6

	local function pedal(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il cavo: punti a serpentina da te al pedale
		local pts = {}
		for i = 0, NC do
			local a = i / NC
			pts[i] = O:Lerp(P - d * 2, a) + side * math.sin(a * math.pi * 2) * 1.6 * (1 - a) + UP * 0.25
		end
		local cable = {}
		for i = 1, NC do
			cable[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = item.colors[1] or BLACK, transp = 1, life = 3.4 })
		end
		S.anim(0.5, function(a)
			local f = a * NC
			for i = 1, NC do
				local q = math.clamp(f - (i - 1), 0, 1)
				if q > 0 then
					local A, B = pts[i - 1], pts[i - 1]:Lerp(pts[i], q)
					cable[i].Transparency = 0
					cable[i].Size = Vector3.new(0.35, 0.35, math.max(0.1, (B - A).Magnitude + 0.2))
					cable[i].CFrame = CFrame.lookAt((A + B) / 2, B + d * 0.001)
				end
			end
		end)
		local F = CFrame.lookAt(P, P + d)
		local st = { rise = 0, bootY = 12, press = 0 }
		local box = S.part({ size = Vector3.new(3.6, 1.3, 4.6), color = c, mat = "Metal", life = 3.4 })
		local sw = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.1, 1.1), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = 3.4 })
		local led = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = RED, neon = true, life = 3.4 })
		local boot = S.part({ size = Vector3.new(2.4, 2, 4), color = BOOT, life = 3.4 })
		local sole = S.part({ size = Vector3.new(2.6, 0.5, 4.2), color = BLACK, life = 3.4 })
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local b = F * CFrame.new(0, (st.rise - 1) * 1.4 + 0.65, 0)
			box.CFrame = b
			sw.CFrame = b * CFrame.new(0, 0.8 - st.press * 0.3, 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			led.CFrame = b * CFrame.new(0, 0.7, -1.4)
			local bf = F * CFrame.new(0, 1.6 + st.bootY, 0.6)
			boot.CFrame = bf * CFrame.new(0, 1.25, 0)
			sole.CFrame = bf
			return true
		end, 3.4)
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(P + UP * 5, "PRONTI?", c, 0.8)
				S.warn(P, 4.5, 1.0, c)
			end },
			{ 0.9, function()
				S.anim(0.5, function(a)
					st.bootY = 12 * (1 - a * a)
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				st.press = 1
				led.Color = LIME
				S.show("label", P + UP * 6, { tx = "CLICK!", c = LIME, size = 1 })
				S.shake(P, 0.3)
				S.hit(u, P, 4.5, 4 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = w })
				S.warn(P, 4.5, 1.0, c)
				S.anim(0.4, function(a)
					st.bootY = 8 * a
				end)
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1.55 + i * 0.2, function()
				if not u.alive then
					return
				end
				local off = side * ((i - 2) * 1.8)
				S.fx("bolt", { c = c, from = P + off + UP * 0.8, to = P + off * 0.3 + UP * 7 })
				S.hit(u, P, 4, 2 * k, { knock = 2, up = 6, fx = item.fx, bag = w })
			end } })
		end
		S.seq({
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZZZRANG!", c = c, size = 1.3 })
				S.fx("bolt", { big = true, c = c, from = P + UP * 0.8, to = P + UP * 12 })
				S.hit(u, P, 4.5, 5 * k, { knock = 15, up = 32, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 2.9, function()
				S.fade(box, 0.4)
				S.fade(sw, 0.4)
				S.fade(led, 0.3)
				S.fade(boot, 0.3)
				S.fade(sole, 0.3)
				for i = 1, NC do
					S.fade(cable[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.ampT or -10) < 3 then
				return
			end
			w.ampT = G.now()
			pedal(ps, item, w)
		end,
	}
end
