-- GRANCASSA (stella I, aura): il colpo che fa tremare la terra attorno a te resta. In piu' la grancassa
-- della banda mette due gambe e parte in PARATA verso il nemico: "UN-DUE! UN-DUE!", con il battente che la
-- colpisce a ogni passo (BUM, BUM: piccole scosse nel cerchio d'arrivo). Arrivata davanti a lui si ferma,
-- prende la rincorsa col battente gigante e "BUMMMM!": un'onda dritta come un corridoio lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local CREAM = Color3.fromRGB(245, 235, 215)

	local function parade(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local ok, drum = pcall(S.model, item, { height = 3.4 })
		if not (ok and drum) then
			return
		end
		S.place(drum, S.face(S.ground(G.pos(u) + d * 3), d))
		local walker = S.legs(drum, { n = 2, len = 2, color = item.colors[1] or CREAM, foot = Color3.fromRGB(30, 30, 35) })
		local stick = S.part({ size = Vector3.new(0.3, 0.3, 3), color = Color3.fromRGB(110, 75, 45), life = 3.6 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CREAM, mat = "Fabric", life = 3.6 })
		local st = { swing = 0, big = 1 }
		S.loop(function(dt, t)
			if not (drum.Parent and head.Parent) then
				return false
			end
			local cf = S.cf(drum)
			-- il battente batte sul fianco del tamburo
			local hand = cf.Position + cf.RightVector * 3.4 + UP * 1.5
			local hit = cf.Position + cf.RightVector * 1.6
			local hp = hand:Lerp(hit, st.swing)
			head.Size = Vector3.new(1.4, 1.4, 1.4) * st.big
			head.CFrame = CFrame.new(hp)
			stick.CFrame = CFrame.lookAt(hp + UP * 1.5 + cf.RightVector * 0.8, hp) * CFrame.new(0, 0, -0.2)
			return t < 3.5
		end, 3.6)
		local P = S.ground(G.pos(e))
		local T = P - d * 5
		S.say(drum, "UN-DUE! UN-DUE!", c, 1)
		local function bum(dmg)
			if not (u.alive and drum.Parent) then
				return
			end
			S.anim(0.16, function(a)
				st.swing = math.sin(a * math.pi)
			end)
			S.show("label", S.cf(drum).Position + UP * 4, { tx = "BUM", c = c, size = 0.7 })
			S.show("ring", P + UP * 0.3, { c = c, r = 5, dur = 0.35 })
			S.hit(u, P, 5, dmg * k, { knock = 3, fx = item.fx, bag = bag })
		end
		S.warn(P, 5, 1, c)
		walker:go(T, 11)
		S.seq({
			{ 0.6, function() bum(2) end },
			{ 0.95, function() bum(2) end },
			-- si ferma, carica il colpo grosso
			{ 1.2, function()
				if not (u.alive and drum.Parent) then
					return
				end
				walker.token = {}
				walker.moving = false
				local D = S.ground(S.cf(drum).Position)
				st.D = D
				S.warn(D + d * 5, 4, 0.85, c)
				S.warn(D + d * 10, 4, 0.85, c)
				S.say(drum, "PRONTI...", c, 0.7)
				S.anim(0.6, function(a)
					st.big = 1 + a * 1.2
					st.swing = -0.6 * a
				end)
			end },
			{ 2.05, function()
				if not (u.alive and drum.Parent and st.D) then
					return
				end
				S.anim(0.15, function(a)
					st.swing = -0.6 + 1.6 * a
				end)
				S.show("label", st.D + UP * 7, { tx = "BUMMMM!", c = c, size = 1.5 })
				S.fx("quake", { pos = st.D + d * 6, r = 8, big = true })
				S.fx("line", { c = c, from = st.D + UP, to = st.D + d * 13 + UP, w = 3 })
				S.line(u, st.D, st.D + d * 13, 4, 9 * k, { knock = 60, up = 10, stun = 0.4, fx = item.fx, bag = bag })
				walker:hop(1.5, 0.4)
			end },
			{ 2.7, function()
				walker:stop()
				S.fade(drum, 0.4)
				S.fade(stick, 0.4)
				S.fade(head, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			parade(ps, item)
		end,
	}
end
