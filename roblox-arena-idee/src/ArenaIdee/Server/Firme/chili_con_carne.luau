-- CHILI CON CARNE (stella T, strike): il geyser di fagioli che erutta sotto i nemici resta. In piu' accanto
-- al nemico atterra una CIOTOLA DI CHILI con due occhioni. Assaggia, "MMM...", gli occhi si spalancano e
-- diventa tutta rossa come una faccia dei cartoni: "HOT!", con sbuffi di vapore ai lati. Si mette a correre
-- in tondo attorno al nemico, "PICCA! PICCA!" (il cerchio e' l'avviso), e lo fa girare come una trottola.
-- Poi vede un BICCHIERONE d'acqua, ci si tuffa dentro, "SPLASH!", e l'ondata spinge via tutti: "AAAH...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(190, 120, 70)
	local HOT = Color3.fromRGB(240, 40, 30)
	local BEANS = Color3.fromRGB(120, 35, 25)
	local WATER = Color3.fromRGB(130, 200, 250)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(25, 25, 25)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[2] or CLAY
		local c = G.fxColor(item.fx, HOT)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = S.ground(P - side * 5.5)
		local L = 3.3
		local bowl = S.part({ shape = "Ball", size = Vector3.new(3.6, 2.6, 3.6), color = cB, life = L })
		local beans = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = item.colors[1] or BEANS, life = L })
		local eyes, pupils = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = WHITE, life = L })
			pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L })
		end
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(6, 3.6, 3.6), color = Color3.fromRGB(220, 240, 255), transp = 0.7, life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 3.2, 3.2), color = WATER, transp = 0.35, life = L })
		-- pos = dove sta la ciotola, red = quanto e' rossa, eye = grandezza degli occhi, gl = discesa del bicchiere
		local st = { pos = P + side * 4 + UP * 14, red = 0, eye = 1, gl = 0, look = -d }
		S.loop(function(dt, tt)
			if not bowl.Parent then
				return false
			end
			local p = st.pos + UP * 1.3
			bowl.Color = cB:Lerp(HOT, st.red)
			bowl.CFrame = CFrame.new(p)
			beans.CFrame = CFrame.new(p + UP * 1.05) * CFrame.Angles(0, 0, math.pi / 2)
			local f = st.look
			local s2 = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				local ep = p + f * 1.5 + UP * 0.4 + s2 * sg * 0.65
				eyes[i].Size = Vector3.new(1, 1, 1) * st.eye
				eyes[i].CFrame = CFrame.new(ep)
				pupils[i].CFrame = CFrame.new(ep + f * 0.45 * st.eye)
			end
			local gp = W + UP * (3 + 14 * (1 - st.gl))
			glass.CFrame = CFrame.new(gp) * CFrame.Angles(0, 0, math.pi / 2)
			water.CFrame = CFrame.new(gp - UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2)
			return S.alive(rec)
		end, L)
		local B = P + side * 4
		S.anim(0.3, function(a)
			st.pos = (B + UP * 14):Lerp(B, a * a)
		end, function()
			S.shake(B, 0.4)
			S.say(bowl, "MMM...", cB, 0.6)
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.55, function(a)
					st.red = a
					st.eye = 1 + 0.5 * a
				end)
			end },
			{ 0.95, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", B + UP * 6, { tx = "HOT!", c = HOT, size = 1.5 })
				for i = 0, 4 do
					G.after(i * 0.2, function()
						if bowl.Parent then
							local s2 = Vector3.new(-st.look.Z, 0, st.look.X)
							S.show("smoke", st.pos + UP * 2 + s2 * 1.8, { c = WHITE, n = 2 })
							S.show("smoke", st.pos + UP * 2 - s2 * 1.8, { c = WHITE, n = 2 })
						end
					end, "chili vapore")
				end
				S.say(bowl, "PICCA! PICCA!", HOT, 0.9)
				S.warn(P, 5.5, 0.85, c)
				S.anim(0.85, function(a)
					local an = a * math.pi * 3
					local o = side * math.cos(an) + d * math.sin(an)
					st.pos = P + o * 4 + UP * math.abs(math.sin(an * 3)) * 1.2
					st.look = Vector3.new(-o.Z, 0, o.X)
				end)
				S.anim(0.5, function(a)
					st.gl = S.ease.bounce(a)
				end)
			end },
			{ 1.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local _, list = S.hit(u, P, 5.5, 8 * k, { knock = 6, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
				S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = cB, size = 0.9 })
				S.warn(W, 7, 0.65, c)
				S.say(bowl, "ACQUA!", WATER, 0.6)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(W + UP * 3, a) + UP * (6 * a * (1 - a))
				end)
			end },
			{ 2.45, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", W + UP * 9, { tx = "SPLASH!", c = WATER, size = 1.4 })
				S.fx("geyser", { c = WATER, pos = W, r = 6 })
				S.hit(u, W, 7, 8 * k, { knock = 26, up = 8, bag = rec })
				S.anim(0.4, function(a)
					st.red = 1 - a
					st.eye = 1.5 - 0.5 * a
				end, function()
					S.say(bowl, "AAAH...", cB, 0.6)
				end)
			end },
			{ 2.95, function()
				for _, p in ipairs({ bowl, beans, glass, water, eyes[1], eyes[2], pupils[1], pupils[2] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "chili_con_carne")
		end,
	}
end
