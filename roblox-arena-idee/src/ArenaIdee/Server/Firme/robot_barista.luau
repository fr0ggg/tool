-- ROBOT BARISTA (stella N, buff): l'espresso al volo che ti fa andare a mille resta. In piu' accanto a te il
-- robot barista prende un'ordinazione: "UN LUNGO!". Lui la prende alla lettera: il caffe' esce dalla
-- tazzina e non smette piu', scorre per terra come un fiumiciattolo fino al nemico ("LUNGO... LUNGHISSIMO!").
-- Attorno a lui spunta una TAZZONA gigante che si riempie (il cerchio avvisa) finche' "TROPPO PIENO!":
-- il caffe' trabocca in uno spruzzo bollente che lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COFFEE = Color3.fromRGB(110, 60, 25)
	local CREAM = Color3.fromRGB(240, 225, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function pour(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COFFEE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cC)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) + side * 4)
		local L = 3.6
		local bot = S.prop("biped", "robot", { cC, cW, CREAM }, 4.2)
		S.place(bot, S.face(R + UP * 2.1, d))
		S.remove(bot, L)
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = cW, life = L })
		local drops = {}
		for i = 1, 6 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(1, 0.5, 1), color = c, transp = 1, life = L })
		end
		local wall = S.part({ shape = "Cylinder", size = Vector3.new(5, 9, 9), color = cW, transp = 0.55, life = L })
		local handle = S.part({ size = Vector3.new(0.8, 3, 2.4), color = cW, life = L })
		local level = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 8.4, 8.4), color = c, life = L })
		local A = R + UP * 2.6 + d * 1.2
		local st = { flow = 0, mug = -5.5, fill = 0, t = 0 }
		S.loop(function(dt)
			if not (wall.Parent and bot.Parent) then
				return false
			end
			st.t = st.t + dt
			cup.CFrame = CFrame.new(A) * CFrame.Angles(0, 0, math.pi / 2 + 0.8)
			for i = 1, 6 do
				local f = ((i / 6) + st.t * 0.8) % 1
				drops[i].Transparency = (f <= st.flow) and 0.1 or 1
				drops[i].CFrame = CFrame.new(S.ground(R + d * 1.5):Lerp(P, f) + UP * 0.25)
			end
			wall.CFrame = CFrame.new(P + UP * (st.mug + 2.5)) * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = S.face(P + UP * (st.mug + 2.6), d) * CFrame.new(5, 0, 0)
			local h = math.max(0.3, 4.6 * st.fill)
			level.Size = Vector3.new(h, 8.4, 8.4)
			level.CFrame = CFrame.new(P + UP * (st.mug + h / 2 + 0.1)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.show("holo", bot, { tx = "ORDINE: UN LUNGO", c = CREAM, dur = 1 })
		S.say(bot, "UN LUNGO!", cW, 0.8)
		S.pose(bot, "ArmR", CFrame.Angles(math.rad(-70), 0, 0), 0.2)
		S.warn(P, 4.5, 0.9, c)
		S.anim(0.7, function(a)
			st.flow = a
		end)
		S.seq({
			{ 0.5, function()
				S.say(bot, "LUNGO... LUNGHISSIMO!", CREAM, 0.8)
				S.anim(0.4, function(a)
					st.mug = -5.5 + 5.5 * S.ease.out(a)
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TAZZONA!", c = cW })
				S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				S.anim(1.2, function(a)
					st.fill = a
				end)
				S.show("meter", P + UP * 6, { tx = "PIENO", c = c, dur = 1.1 })
				S.warn(P, 5, 1.2, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TROPPO PIENO!", c = CREAM, size = 1.2 })
				S.fx("geyser", { c = c, pos = P, r = 5 })
				S.show("smoke", P + UP * 5, { c = CREAM, n = 6 })
				S.hit(u, P, 5, 10 * k, { knock = 18, up = 30, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					st.flow = 1 - a
					st.fill = 1 - a
				end)
			end },
			{ 2.6, function()
				S.say(bot, "CON LA SCHIUMA?", cW, 0.6)
				S.anim(0.5, function(a)
					st.mug = -5.5 * a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pour(ps, item)
		end,
	}
end
