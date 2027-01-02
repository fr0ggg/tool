-- DIGA (stella H, scudo): la diga di cemento che ferma i colpi resta. In piu' accanto a te si alza un
-- pezzo di diga con una cascata e una turbina che gira sempre piu' forte: "CENTRALE ACCESA!". La barra
-- dell'energia si riempie, sul nemico si accende il cerchio d'avviso e "ZAP!": un fulmine parte dalla
-- turbina e lo colpisce. Poi un secondo cerchio e "CORTOCIRCUITO!", scarica piu' forte che lo fa saltare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONCRETE = Color3.fromRGB(165, 165, 158)
	local WATER = Color3.fromRGB(70, 150, 230)
	local VOLT = Color3.fromRGB(150, 230, 255)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, VOLT)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local base = S.ground(G.pos(u) + side * 6 * sz + d * 2)
		local H = 6 * sz
		local wall = S.part({ size = Vector3.new(5 * sz, H, 1.6), color = item.colors[1] or CONCRETE, mat = "Concrete", life = 3.6 })
		local fall = S.part({ size = Vector3.new(2.4 * sz, H, 0.3), color = item.colors[2] or WATER, mat = "Glass", transp = 0.35, life = 3.6 })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4 * sz, 1.4 * sz), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = 3.6 })
		local blades = {}
		for i = 1, 4 do
			blades[i] = S.part({ size = Vector3.new(0.3, 2.4 * sz, 0.6), color = Color3.fromRGB(230, 200, 60), mat = "Metal", life = 3.6 })
		end
		local st = { rise = 0, spin = 0, speed = 2 }
		local function put()
			if not wall.Parent then
				return
			end
			local cf = S.face(base + UP * (H / 2 - H * (1 - st.rise)), d)
			wall.CFrame = cf
			fall.CFrame = cf * CFrame.new(0, 0, -0.9)
			local hc = cf * CFrame.new(0, -H * 0.25, -1.4)
			hub.CFrame = hc * CFrame.Angles(0, math.rad(90), 0)
			for i = 1, 4 do
				blades[i].CFrame = hc * CFrame.Angles(0, 0, st.spin + i * math.pi / 2) * CFrame.new(0, 1.2 * sz, 0)
			end
		end
		S.loop(function(dt, t)
			if not (u.alive and wall.Parent) then
				return false
			end
			st.rise = math.min(1, t / 0.4)
			st.spin = st.spin + st.speed * dt
			fall.Transparency = 0.25 + 0.15 * math.sin(t * 20)
			put()
			return t < 2.9
		end, 3)
		S.say(wall, "CENTRALE ACCESA!", c, 0.9)
		S.show("meter", wall, { tx = "ENERGIA", c = c, dur = 0.9 })
		S.anim(1, function(a)
			st.speed = 2 + 28 * a
		end)
		local P
		local function zap(dmg, opts, word)
			if not (u.alive and P and hub.Parent) then
				return
			end
			S.fx("bolt", { big = true, c = c, from = hub.Position, to = P + UP * 2 })
			S.show("label", P + UP * 5, { tx = word, c = c, size = 1.1 })
			S.flash(P, c, 5)
			S.hit(u, P, 4, dmg, opts)
		end
		local function lock(t)
			local e = S.enemy(u, 45)
			if not e then
				return
			end
			P = S.ground(G.pos(e))
			S.warn(P, 4, t, c)
			S.fx("line", { c = c, from = hub.Position, to = P + UP, w = 0.15 })
		end
		S.seq({
			{ 0.5, function() lock(0.6) end },
			{ 1.1, function() zap(8 * k, { stun = 0.6, knock = 15, fx = item.fx, bag = bag }, "ZAP!") end },
			{ 1.3, function() lock(0.6) end },
			{ 1.9, function() zap(10 * k, { up = 18, knock = 30, fx = item.fx, bag = bag }, "CORTOCIRCUITO!") end },
			{ 2.4, function()
				if wall.Parent then
					st.speed = 0
					S.say(wall, "FUSIBILE SALTATO...", CONCRETE, 0.6)
					S.show("smoke", hub, { c = Color3.fromRGB(80, 80, 80), n = 6 })
					S.fade(wall, 0.4)
					S.fade(fall, 0.3)
					S.fade(hub, 0.4)
					for i = 1, 4 do
						S.fade(blades[i], 0.4)
					end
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
			run(ps, item)
		end,
	}
end
