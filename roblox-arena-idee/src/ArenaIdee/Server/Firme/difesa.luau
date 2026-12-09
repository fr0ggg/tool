-- DIFESA (stella T, shield): alzi la guardia e i colpi da davanti non passano, come sempre. In piu' davanti a te
-- spunta una cuccia a forma di scudo col suo CAGNOLINO DA GUARDIA, che acchiappa al volo i proiettili: "GNAP!".
-- Poi corre davanti al nemico, gli gira le spalle e scava come un matto: "SCAVA SCAVA!", le zolle volano
-- all'indietro tra le zampe e gli piovono addosso (il cerchio e' l'avviso), fino alla zollona finale e all'osso: "TROVATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 200)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local FUR = Color3.fromRGB(215, 160, 95)
	local DARK = Color3.fromRGB(45, 32, 25)
	local DIRT = Color3.fromRGB(125, 88, 52)
	local BONE = Color3.fromRGB(250, 245, 225)

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cB)
		local L = 3.4
		local function P(spec)
			spec.life = L
			return S.part(spec)
		end
		local hut = P({ size = Vector3.new(3, 2.4, 3), color = cS, mat = "Metal" })
		local front = P({ size = Vector3.new(2.3, 2.3, 0.3), color = cB, mat = "Metal" })
		local hole = P({ shape = "Cylinder", size = Vector3.new(0.4, 1.3, 1.3), color = DARK })
		local body = P({ size = Vector3.new(1.2, 1, 1.8), color = FUR, mat = "Fabric" })
		local head = P({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = FUR, mat = "Fabric" })
		local nose = P({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = DARK })
		local ears = { P({ size = Vector3.new(0.3, 0.6, 0.15), color = DARK }), P({ size = Vector3.new(0.3, 0.6, 0.15), color = DARK }) }
		local tail = P({ size = Vector3.new(0.2, 0.2, 0.9), color = FUR })
		local legs = {}
		for i = 1, 4 do
			legs[i] = P({ size = Vector3.new(0.3, 0.7, 0.3), color = FUR })
		end
		local bone = P({ size = Vector3.new(1.5, 0.3, 0.3), color = BONE, transp = 1 })
		-- base/dir: la cuccia; pup/face: dove sta e dove guarda il cane; dig: quanto scava; wag: scodinzolo
		local st = { follow = true, home = true, base = G.pos(u), dir = S.dir(u, ps.aim), pup = G.pos(u), face = S.dir(u, ps.aim), hop = 0, dig = 0, wag = 1, bone = false }
		S.loop(function(dt, t)
			if not (hut.Parent and u.alive) then
				return false
			end
			if st.follow then
				st.dir = S.dir(u, ps.aim)
				st.base = S.ground(G.pos(u) + st.dir * 3.5)
			end
			local H = S.face(st.base + UP * 1.2, st.dir)
			hut.CFrame = H
			front.CFrame = H * CFrame.new(0, 0.2, -1.55) * CFrame.Angles(0, 0, math.pi / 4)
			hole.CFrame = H * CFrame.new(0, -0.3, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			if st.home then
				st.pup = st.base + st.dir * 2.4
				st.face = st.dir
			end
			local B = S.face(st.pup + UP * (0.85 + st.hop), st.face)
			body.CFrame = B
			local hc = B * CFrame.new(0, 0.55, -1.05)
			head.CFrame = hc
			nose.CFrame = hc * CFrame.new(0, -0.05, -0.55)
			ears[1].CFrame = hc * CFrame.new(-0.45, 0.35, 0) * CFrame.Angles(0, 0, 0.4)
			ears[2].CFrame = hc * CFrame.new(0.45, 0.35, 0) * CFrame.Angles(0, 0, -0.4)
			tail.CFrame = B * CFrame.new(0, 0.45, 1.1) * CFrame.Angles(0.7, math.sin(t * 25) * 0.6 * st.wag, 0)
			for i = 1, 4 do
				local sx = (i % 2 == 1) and -0.4 or 0.4
				local fz = (i <= 2) and -0.6 or 0.6
				local sw = 0
				if i <= 2 then
					sw = math.sin(t * 32 + i * math.pi) * st.dig
				end
				legs[i].CFrame = B * CFrame.new(sx, -0.6 + math.max(0, sw) * 0.3, fz + sw * 0.35) * CFrame.Angles(sw * 0.8, 0, 0)
			end
			bone.Transparency = st.bone and 0 or 1
			if st.bone then
				bone.CFrame = hc * CFrame.new(0, -0.3, -0.6)
			end
			-- i proiettili nemici finiscono in bocca al cane (o sbattono sulla cuccia)
			local list = S.projectiles(u, st.base + UP * 2, 5)
			for i = 1, #list do
				S.absorb(list[i])
				S.show("label", st.base + UP * 4.5, { tx = st.home and "GNAP!" or "TUNK!", c = cB, size = 0.8 })
			end
			return true
		end, L)
		S.say(head, "BAU!", cB, 0.6)
		local function clod(from, to, size, fly, done)
			local q = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = DIRT, mat = "Ground", life = fly + 0.5 })
			S.anim(fly, function(a)
				q.CFrame = CFrame.new(from:Lerp(to, a) + UP * math.sin(a * math.pi) * (3 + size))
			end, function()
				S.show("smoke", to, { c = DIRT, n = 3 })
				S.fade(q, 0.2)
				if done then
					done()
				end
			end)
		end
		local T, d
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					S.say(head, "TUTTO TRANQUILLO.", cB, 0.7)
					return
				end
				T = S.ground(G.pos(e))
				d = G.flatDir(G.pos(u), T)
				if d.Magnitude < 0.1 then
					d = st.dir
				end
				st.follow = false
				st.home = false
				local from = st.pup
				local to = T - d * 3.4
				S.warn(T, 3.5, 1.05, c)
				S.say(head, "GRRR...", cB, 0.4)
				S.anim(0.4, function(a)
					st.pup = from:Lerp(to, a)
					st.hop = math.abs(math.sin(a * math.pi * 3)) * 0.8
					st.face = d
				end, function()
					st.hop = 0
					st.face = -d
				end)
			end },
			{ 1.35, function()
				if not (T and u.alive) then
					return
				end
				st.dig = 1
				S.say(head, "SCAVA SCAVA!", cB, 0.9)
				for i = 1, 4 do
					G.after((i - 1) * 0.2, function()
						if not (u.alive and hut.Parent) then
							return
						end
						local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.6
						clod(st.pup + UP * 0.6 + d * 0.9, T + off + UP * 0.5, 0.8, 0.35, function()
							if u.alive then
								S.hit(u, T, 3.5, 1.5 * k, { knock = 3, slow = 1, fx = item.fx, bag = bag })
							end
						end)
					end, "difesa zolla")
				end
				S.warn(T, 4, 1.2, c)
			end },
			{ 2.2, function()
				if not (T and u.alive) then
					return
				end
				clod(st.pup + UP * 0.6 + d * 0.9, T + UP * 0.8, 2.2, 0.4, function()
					st.dig = 0
					if not u.alive then
						return
					end
					S.show("label", T + UP * 6, { tx = "PATAPUM!", c = DIRT, size = 1.3 })
					S.shake(T, 0.4)
					S.hit(u, T, 4, 5 * k, { knock = 20, up = 8, stun = 0.4, fx = item.fx, bag = bag })
					st.bone = true
					st.face = d
					st.wag = 2
					S.say(head, "TROVATO!", cB, 0.8)
				end)
			end },
			{ 3, function()
				for _, p in ipairs({ hut, front, hole, body, head, nose, ears[1], ears[2], tail, bone, legs[1], legs[2], legs[3], legs[4] }) do
					S.fade(p, 0.35)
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
			guard(ps, item)
		end,
	}
end
