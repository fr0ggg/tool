-- ROBOT TELECOMANDATO (stella R, summon): il robottino che sfreccia contro le caviglie resta. Ogni tanto pero'
-- sopra di lui compare il suo TELECOMANDO gigante con l'antenna che si allunga, "BIP!", e sullo schermino
-- scorrono tre comandi che lui esegue alla lettera: "AVANTI!" (scatta fin quasi al nemico), "GIRA!" (fa la
-- trottola a braccia larghe, col cerchio prima) e "TURBO!" (fa retromarcia, sgomma e lo investe in pieno).
-- Alla fine il telecomando lampeggia: "BATTERIA 1%"... "bip.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 110, 230)
	local YEL = Color3.fromRGB(255, 210, 50)
	local GREY = Color3.fromRGB(70, 75, 85)

	local function remote(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 3.5)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		local box = S.part({ size = Vector3.new(2.2, 3.4, 0.6), color = GREY, mat = "SmoothPlastic", life = 3.5 })
		local pad = S.part({ size = Vector3.new(1.6, 1, 0.2), color = Color3.fromRGB(120, 230, 140), neon = true, life = 3.5 })
		local ant = S.part({ size = Vector3.new(0.15, 1, 0.15), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = 3.5 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(255, 60, 60), neon = true, life = 3.5 })
		local st = { ant = 0.5 }
		S.anim(0.4, function(a)
			st.ant = 0.5 + 3 * a
		end)
		S.loop(function(dt, tt)
			if not (box.Parent and model.Parent and S.alive(rec)) then
				return false
			end
			local cf = S.face(me.pos + UP * (h + 4 + math.sin(tt * 4) * 0.3), d) * CFrame.Angles(0, math.pi, 0)
			box.CFrame = cf
			pad.CFrame = cf * CFrame.new(0, 0.7, -0.35)
			ant.Size = Vector3.new(0.15, st.ant, 0.15)
			ant.CFrame = cf * CFrame.new(0.8, 1.7 + st.ant / 2, 0)
			tip.CFrame = cf * CFrame.new(0.8, 1.7 + st.ant, 0)
			return tt < 3.4
		end, 3.5)
		S.say(box, "BIP!", cY, 0.4)
		local N = S.ground(P - d * 3.5)
		local R = S.ground(N - d * 5)
		local B = S.ground(P + d * 5)
		local function drive(from, to, time, dmg, opts, done)
			local seen = {}
			local last = from + UP * 1.5
			S.anim(time, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(from:Lerp(to, a))
				local now = me.pos + UP * 1.5
				if dmg then
					S.sweep(me, last, now, 2.5, dmg, opts, seen)
				end
				last = now
			end, done)
		end
		S.seq({
			{ 0.25, function()
				S.say(box, "AVANTI!", cY, 0.5)
				S.warn(A:Lerp(N, 0.5), 2.5, 0.6, c)
				S.warn(N, 2.5, 0.6, c)
			end },
			{ 0.85, function()
				if me.alive and S.alive(rec) then
					drive(me.pos, N, 0.25, 4 * k, { knock = 6, fx = item.fx, bag = rec })
				end
			end },
			{ 1.15, function()
				S.say(box, "GIRA!", cY, 0.5)
				S.warn(N, 5, 0.65, c)
				S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-80)), 0.2)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(80)), 0.2)
			end },
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.5, function(a)
					if me.alive then
						local ang = a * math.pi * 4
						me.facing = Vector3.new(d.X * math.cos(ang) - d.Z * math.sin(ang), 0, d.X * math.sin(ang) + d.Z * math.cos(ang))
					end
				end, function()
					me.facing = d
				end)
				S.show("ring", N + UP * 0.5, { c = cY, r = 5, n = 2 })
				S.hit(me, N, 5, 4 * k, { knock = 8, fx = item.fx, bag = rec })
			end },
			{ 2.35, function()
				S.pose(model, "ArmL", CFrame.new(), 0.2)
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(box, "TURBO!", cY, 0.6)
				S.warn(P, 3.5, 0.7, c)
				drive(me.pos, R, 0.3)
				S.show("smoke", me.pos, { c = GREY, n = 4 })
			end },
			{ 3.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				drive(me.pos, B, 0.3, 8 * k, { knock = 18, up = 8, fx = item.fx, bag = rec }, function()
					S.show("label", B + UP * 5, { tx = "VROOOM!", c = cY, size = 1.2 })
				end)
			end },
			{ 3.2, function()
				S.say(box, "BATTERIA 1%", Color3.fromRGB(255, 80, 80), 0.6)
			end },
			{ 3.4, function()
				S.fade(box, 0.3)
				S.fade(pad, 0.3)
				S.fade(ant, 0.3)
				S.fade(tip, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 8, range = 30, pause = 3.5, next = G.now() + 0.4, fn = function(me, t)
				return remote(me, t, rec)
			end }
		end,
	}
end
