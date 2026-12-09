-- CADERE (stella R, move): salti in alto e ricadi a peso morto su chi sta sotto, come sempre. In piu' accanto
-- al nemico sale uno SGABELLO altissimo e traballante con in cima un omino tondo e morbido che agita le
-- braccia come un mulino: "OPS... OPS... OPS!". Sotto il nemico si gonfia un cuscinone (il cerchio e'
-- l'avviso). Poi "!" e l'omino cade all'indietro a gambe all'aria, fa una capriola e atterra di sedere sul
-- cuscinone: "PLUF!", e il rimbalzo morbido sbalza in aria il nemico. L'omino alza il pollice: "STO BENE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 70, 60)
	local YEL = Color3.fromRGB(250, 210, 60)
	local WOOD = Color3.fromRGB(180, 130, 80)
	local PILLOW = Color3.fromRGB(255, 170, 200)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local SH = 9

	local function fall(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 4.5)
		local L = 3.6
		local leg = S.part({ shape = "Cylinder", size = Vector3.new(SH, 0.5, 0.5), color = WOOD, mat = "Wood", life = L })
		local seat = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.4, 2.4), color = WOOD, mat = "Wood", life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cR, mat = "Fabric", life = L })
		local eyes, arms, legs = {}, {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L })
			arms[i] = S.part({ size = Vector3.new(0.35, 1.4, 0.35), color = cY, life = L })
			legs[i] = S.part({ size = Vector3.new(0.4, 1.2, 0.4), color = cY, life = L })
		end
		local pillow = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.2, 0.5), color = PILLOW, mat = "Fabric", cf = CFrame.new(P + UP * 0.4), life = L })
		-- y: salita; wob: traballio; arm: mulinello; gp: omino in volo; flip: capriola; tip: sgabello che cade
		local st = { y = -SH, wob = 0, arm = 0, gp = nil, flip = 0, leg = 0, tip = 0, thumb = false }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.arm = st.arm + dt * 14 * st.wob
			local sc = CFrame.new(Q + UP * st.y) * CFrame.fromAxisAngle(d, math.sin(t * 7) * 0.1 * st.wob + st.tip)
			leg.CFrame = sc * CFrame.new(0, SH / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			seat.CFrame = sc * CFrame.new(0, SH, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local center = st.gp or (sc * CFrame.new(0, SH + 1.3, 0)).Position
			local G0 = CFrame.lookAt(center, center - side) * CFrame.Angles(st.flip, 0, 0)
			body.CFrame = G0
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				eyes[i].CFrame = G0 * CFrame.new(s * 0.45, 0.35, -0.95)
				local a = s * st.arm
				if st.thumb then
					a = (i == 1) and 0 or -2.6
				end
				arms[i].CFrame = G0 * CFrame.new(s * 1.1, 0.2, 0) * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.7, 0)
				legs[i].CFrame = G0 * CFrame.new(s * 0.5, -1, 0) * CFrame.Angles(s * math.sin(t * 20) * st.leg, 0, 0) * CFrame.new(0, -0.6, 0)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = -SH * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.6, function(a)
					st.wob = a
				end)
				S.say(body, "OPS... OPS... OPS!", cY, 0.9)
			end },
			{ 0.6, function()
				S.warn(P, 4, 1.15, c)
				S.anim(0.35, function(a)
					local s = S.ease.back(a)
					pillow.Size = Vector3.new(5.5 * s + 0.2, 1.8 * s + 0.1, 5.5 * s + 0.2)
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", body.Position + UP * 2.5, { tx = "!", c = cR, size = 1.4 })
				st.wob = 0
				st.leg = 0.7
				local from = body.Position
				S.anim(0.45, function(a)
					st.gp = from:Lerp(P + UP * 2, a) + UP * (3 * 4 * a * (1 - a))
					st.flip = a * math.pi * 2.5
				end)
				S.anim(0.6, function(a)
					st.tip = -1.4 * a * a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLUF!", c = PILLOW, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = Color3.fromRGB(255, 255, 255), n = 8, size = 0.3 })
				S.hit(u, P, 4, 10 * k, { knock = 6, up = 38, fx = item.fx, bag = bag })
				st.leg = 0
				S.anim(0.5, function(a)
					local sq = 1 - 0.55 * math.sin(a * math.pi) * (1 - a)
					pillow.Size = Vector3.new(5.7 + (1 - sq) * 2, 1.9 * sq, 5.7 + (1 - sq) * 2)
					st.gp = P + UP * (2 + 2.5 * math.sin(a * math.pi))
				end)
			end },
			{ 2.35, function()
				st.thumb = true
				st.arm = 0
				st.flip = math.pi * 2
				S.say(body, "STO BENE!", cY, 0.9)
				S.show("sparkle", body.Position + UP * 2, { c = cY, n = 6 })
			end },
			{ 3.1, function()
				S.fade(body, 0.4)
				S.fade(leg, 0.4)
				S.fade(seat, 0.4)
				S.fade(pillow, 0.4)
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
					S.fade(arms[i], 0.3)
					S.fade(legs[i], 0.3)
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
				fall(ps, item)
			end, "cadere")
		end,
	}
end
