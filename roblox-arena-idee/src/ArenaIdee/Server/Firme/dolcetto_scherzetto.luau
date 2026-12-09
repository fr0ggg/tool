-- DOLCETTO O SCHERZETTO (stella S, aura): corri piu' veloce e chi ti sta attorno si confonde, come sempre.
-- In piu' accanto a te saltano fuori tre SACCHETTI DI CARTA con due occhietti, come fantasmini, e saltellano
-- in fila fino al nemico: "BU! BU! BU!". Ognuno fa un giochetto diverso: il primo torna da te con una
-- caramella, "UNA CARAMELLA, CAPO!"; il secondo si gonfia come un palloncino e scoppia, "PAM!"; il terzo apre la
-- bocca e soffia fuori un turbine di cartine di caramelle che lo fa volare via: "FIUUUU!" (prima di ogni
-- scherzetto il cerchio avvisa). Poi si accartoccia soddisfatto: "SCHERZETTO RIUSCITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(200, 160, 110)
	local ORANGE = Color3.fromRGB(245, 140, 40)
	local PURPLE = Color3.fromRGB(150, 80, 200)
	local CANDY = Color3.fromRGB(255, 90, 150)
	local BLACK = Color3.fromRGB(30, 25, 30)

	local function go(ps, item)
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
		local cP = item.colors[1] or ORANGE
		local cV = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local spots = { P - d * 3, P - side * 2.6, P + side * 2.6 }
		local bags = {}
		for i = 1, 3 do
			local b = { s = 1, open = 0, crush = 1, alive = true, look = d }
			b.body = S.part({ size = Vector3.new(2, 2.4, 1.6), color = PAPER, mat = "Fabric", life = L })
			b.top = S.part({ size = Vector3.new(2.05, 0.6, 1.65), color = (i == 2) and cV or cP, mat = "Fabric", life = L })
			b.eyeL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.2), color = BLACK, life = L })
			b.eyeR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.2), color = BLACK, life = L })
			b.pos = U + side * ((i - 2) * 2.2) + d * 1.5
			bags[i] = b
		end
		local candy = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = CANDY, transp = 1, life = L })
		local st = { hop = 1 }
		S.loop(function(dt, t)
			if not bags[3].body.Parent then
				return false
			end
			for i = 1, 3 do
				local b = bags[i]
				if b.alive then
					local s = b.s
					local hy = math.abs(math.sin(t * 9 + i * 1.3)) * 0.8 * st.hop
					local f = S.face(b.pos + UP * hy, b.look) * CFrame.Angles(0, 0, math.sin(t * 6 + i) * 0.1)
					local h = 2.4 * s * b.crush
					b.body.Size = Vector3.new(2 * s, h, 1.6 * s)
					b.top.Size = Vector3.new(2.05 * s, 0.6 * s, 1.65 * s)
					b.body.CFrame = f * CFrame.new(0, h / 2, 0)
					b.top.CFrame = f * CFrame.new(0, h + 0.3 * s, 0.8 * s) * CFrame.Angles(b.open * 1.4, 0, 0) * CFrame.new(0, 0, -0.8 * s)
					b.eyeL.CFrame = f * CFrame.new(-0.45 * s, h * 0.65, -0.82 * s)
					b.eyeR.CFrame = f * CFrame.new(0.45 * s, h * 0.65, -0.82 * s)
				end
			end
			return u.alive
		end, L)
		S.say(bags[2].body, "BU! BU! BU!", cP, 0.7)
		-- saltellano in fila fino al nemico
		local from = {}
		for i = 1, 3 do
			from[i] = bags[i].pos
		end
		S.anim(0.7, function(a)
			for i = 1, 3 do
				local q = math.clamp(a * 1.25 - (i - 1) * 0.12, 0, 1)
				bags[i].pos = from[i]:Lerp(spots[i], S.ease.inOut(q))
			end
		end, function()
			for i = 2, 3 do
				bags[i].look = G.flatDir(bags[i].pos, P)
			end
		end)
		local function remove(b)
			b.alive = false
			S.remove(b.body, 0)
			S.remove(b.top, 0)
			S.remove(b.eyeL, 0)
			S.remove(b.eyeR, 0)
		end
		S.seq({
			-- 1: il dolcetto torna da te
			{ 0.75, function()
				if not u.alive then
					return
				end
				local b = bags[1]
				b.look = -d
				S.say(b.body, "UNA CARAMELLA, CAPO!", CANDY, 0.7)
				local p0 = b.pos
				S.anim(0.45, function(a)
					b.pos = p0:Lerp(S.ground(G.pos(u)) + d * 2, a)
				end, function()
					candy.Transparency = 0
					S.fly(candy, b.body.Position + UP, u.root.Position + UP * 1.5, 0.3, 2, function()
						S.remove(candy, 0)
						S.show("sparkle", u.root.Position, { c = CANDY, n = 6 })
					end)
					b.alive = false
					S.fade(b.body, 0.3)
					S.fade(b.top, 0.3)
					S.fade(b.eyeL, 0.3)
					S.fade(b.eyeR, 0.3)
				end)
			end },
			-- 2: si gonfia e scoppia
			{ 1.0, function()
				local b = bags[2]
				st.hop = 0.3
				S.warn(P, 3.8, 0.7, c)
				S.anim(0.65, function(a)
					b.s = 1 + 0.9 * S.ease.inOut(a) + math.sin(a * 40) * 0.05
				end)
			end },
			{ 1.7, function()
				local b = bags[2]
				local where = b.body.Position
				remove(b)
				if not u.alive then
					return
				end
				S.show("label", where + UP * 3, { tx = "PAM!", c = cV, size = 1.1 })
				S.show("props", where, { c = PAPER, c2 = cV, n = 6 })
				S.fx("pop", { c = PAPER, pos = where, r = 4 })
				local _, list = S.hit(u, P, 3.8, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 0.8, 1, u)
				end
			end },
			-- 3: apre la bocca e soffia un turbine di cartine
			{ 1.8, function()
				local b = bags[3]
				S.warn(P, 4.5, 0.7, c)
				S.say(b.body, "E ORA... FIUUU", cP, 0.6)
				S.anim(0.3, function(a)
					b.open = a
				end)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				local b = bags[3]
				S.show("label", P + UP * 6, { tx = "FIUUUU!", c = cP, size = 1.4 })
				S.fx("vortex", { c = cV, pos = P, r = 4, time = 0.6 })
				S.show("props", P + UP * 2, { c = CANDY, c2 = cP, n = 8 })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 22, up = 16, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.4, 1, u)
				end
				S.anim(0.4, function(a)
					b.open = 1 - a
				end)
			end },
			{ 2.85, function()
				local b = bags[3]
				S.say(b.body, "SCHERZETTO RIUSCITO!", cV, 0.5)
				S.anim(0.3, function(a)
					b.crush = 1 - 0.7 * a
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
			G.after(0.15, function()
				go(ps, item)
			end, "dolcetto scherzetto")
		end,
	}
end
