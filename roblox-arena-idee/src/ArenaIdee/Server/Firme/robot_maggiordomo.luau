-- ROBOT MAGGIORDOMO (stella N, shield): lo scudo che si mette tra te e i colpi resta. In piu' accanto a te
-- compare il robot maggiordomo con la teiera: "IL TE', SIGNORE?". Per versarlo con piu' eleganza il suo
-- braccio telescopico si allunga, si allunga... fino a trovarsi sopra il nemico (cerchio ambrato): "SPLASH!",
-- te' bollente in testa. "ZUCCHERO? UNO... DUE..." e le zollette cadono una alla volta, poi il contatore
-- impazzisce: "...CENTO!" e gli piove addosso una valanga di zollette.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEA = Color3.fromRGB(190, 110, 40)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(30, 30, 35)

	local function serveTea(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or INK
		local cS = item.colors[3] or SILVER
		local c = G.fxColor(item.fx, TEA)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) + side * 4)
		local L = 3.6
		local bot = S.prop("biped", "robot", { cB, WHITE, cS }, 4.5)
		S.place(bot, S.face(R + UP * 2.25, d))
		S.remove(bot, L)
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5 - i * 0.06, 0.5 - i * 0.06), color = cS, mat = "Metal", life = L })
		end
		local pot = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 1.6), color = cS, mat = "Metal", life = L })
		local spout = S.part({ size = Vector3.new(0.3, 0.3, 1.1), color = cS, mat = "Metal", life = L })
		local A = R + UP * 3.6
		local T = P + UP * 10 - d * 1.2
		local st = { ext = 0.05, tilt = 0 }
		S.loop(function()
			if not pot.Parent then
				return false
			end
			local tip = A:Lerp(T, st.ext)
			for i = 1, 4 do
				local a0 = A:Lerp(tip, (i - 1) / 4)
				local a1 = A:Lerp(tip, i / 4)
				local mid = (a0 + a1) / 2
				local len = math.max(0.2, (a1 - a0).Magnitude + 0.3)
				segs[i].Size = Vector3.new(len, segs[i].Size.Y, segs[i].Size.Z)
				segs[i].CFrame = CFrame.lookAt(mid, a1) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local pcf = CFrame.lookAt(tip, tip + d) * CFrame.Angles(-st.tilt, 0, 0)
			pot.CFrame = pcf
			spout.CFrame = pcf * CFrame.new(0, 0.2, -1)
			return true
		end, L)
		S.say(bot, "IL TE', SIGNORE?", cS, 0.9)
		S.pose(bot, "ArmR", CFrame.Angles(math.rad(-110), 0, 0), 0.3)
		S.anim(0.8, function(a)
			st.ext = 0.05 + 0.95 * S.ease.out(a)
		end)
		S.seq({
			{ 0.5, function()
				S.say(pot, "PIU' ELEGANTE...", WHITE, 0.6)
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.tilt = a * 1.1
				end)
				S.fx("line", { c = c, from = T + d * 1.2, to = P, w = 0.6 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "burn", 1, 1, u)
				end
				S.say(bot, "ZUCCHERO? UNO...", WHITE, 0.6)
				S.warn(P, 3, 0.55, WHITE)
			end },
			{ 1.75, function()
				if u.alive then
					local cube = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = WHITE, life = 0.8 })
					S.fly(cube, P + UP * 9, P + UP * 0.6, 0.15, 0)
					S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					S.say(bot, "DUE...", WHITE, 0.5)
					S.warn(P, 3, 0.55, WHITE)
				end
			end },
			{ 2.3, function()
				if u.alive then
					local cube = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = WHITE, life = 0.8 })
					S.fly(cube, P + UP * 9, P + UP * 0.6, 0.15, 0)
					S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					S.say(bot, "...CENTO!", Color3.fromRGB(255, 90, 90), 0.8)
					S.show("glitch", bot, { c = Color3.fromRGB(255, 90, 90), dur = 0.5 })
					S.warn(P, 4.5, 0.6, WHITE)
				end
			end },
			{ 2.9, function()
				if not u.alive then
					return
				end
				S.show("props", P + UP * 8, { c = WHITE, c2 = Color3.fromRGB(240, 235, 220), n = 14, mode = "cube" })
				S.show("label", P + UP * 6, { tx = "ZOLLETTE!", c = WHITE, size = 1.2 })
				S.shake(P, 0.5)
				S.hit(u, P, 4.5, 8 * k, { knock = 14, stun = 1, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.ext = 1 - 0.95 * a
					st.tilt = 1.1 * (1 - a)
				end)
			end },
			{ 3.2, function()
				S.say(bot, "Servito, signore.", cS, 0.5)
				S.pose(bot, "Head", CFrame.Angles(math.rad(30), 0, 0), 0.2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			serveTea(ps, item)
		end,
	}
end
