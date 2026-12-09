-- SCUDO DI VENTO (stella M, shield): il muro di vento che rimanda indietro i proiettili resta. In piu'
-- dietro al nemico cade un PARAVENTO a quattro ante con le nuvole dipinte: "PARA... VENTO!". Le ante si
-- aprono a zig-zag attorno a lui (e rimandano indietro i colpi), le nuvole dipinte gonfiano le guance e
-- soffiano "FFFUUU!", poi il paravento si richiude a fisarmonica, "CLAC-CLAC-CLAC!", e lo sventola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local SKY = Color3.fromRGB(150, 210, 255)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local N = 4

	local function screen(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKY
		local c = G.fxColor(item.fx, cS)
		local T = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.6
		local panels = {}
		for i = 1, N do
			panels[i] = {
				board = S.part({ size = Vector3.new(2.6, 6, 0.3), color = cS, mat = "Fabric", life = L }),
				frame = S.part({ size = Vector3.new(2.8, 0.4, 0.4), color = WOOD, mat = "Wood", life = L }),
				cloud = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.1, 0.5), color = WHITE, life = L }),
			}
		end
		local st = { open = 0, puff = 0, drop = 8 }
		local flipped = {}
		S.loop(function(dt, t)
			if not panels[1].board.Parent then
				return false
			end
			-- le ante stanno su un arco dietro al nemico, rivolte verso di lui
			for i = 1, N do
				local p = panels[i]
				local ang = (i - (N + 1) / 2) * 0.75 * st.open
				local dir = CFrame.Angles(0, ang, 0):VectorToWorldSpace(d)
				local pos = T + dir * 4.2 + UP * (3 + st.drop)
				local cf = CFrame.lookAt(pos, T + UP * (3 + st.drop)) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.05 or -0.05)
				p.board.CFrame = cf
				p.frame.CFrame = cf * CFrame.new(0, 3.1, 0)
				local s = 1 + 0.35 * st.puff * (0.6 + 0.4 * math.sin(t * 18 + i))
				p.cloud.Size = Vector3.new(1.6 * s, 1.1 * s, 0.5)
				p.cloud.CFrame = cf * CFrame.new(0, 0.8, -0.3)
			end
			-- il paravento para anche i proiettili nemici: li rimanda indietro
			if st.open > 0.5 then
				local list = S.projectiles(u, T, 5)
				for i = 1, #list do
					local pr = list[i]
					if pr.vel and not flipped[pr] then
						flipped[pr] = true
						pr.vel = -pr.vel
					end
				end
			end
			return u.alive
		end, L)
		S.say(T + UP * 9, "PARA... VENTO!", c, 1)
		S.anim(0.35, function(a)
			st.drop = 8 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = T + d * 4, r = 3 })
			S.anim(0.3, function(a)
				st.open = S.ease.back(a)
			end)
		end)
		S.warn(T, 5, 1.0, c)
		S.seq({
			{ 0.6, function()
				st.puff = 1
				S.show("label", T + UP * 7, { tx = "FFFUUU!", c = WHITE, size = 1 })
				S.show("smoke", T + UP * 3, { c = WHITE, n = 6, r = 3 })
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.hit(u, T, 5, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = bag })
				S.warn(T, 5, 0.6, c)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.puff = 0
				S.anim(0.18, function(a)
					st.open = 1 - a
				end)
				S.show("label", T + UP * 8, { tx = "CLAC-CLAC-CLAC!", c = WOOD, size = 1.2 })
				S.fx("blast", { c = c, pos = T + UP * 2, r = 5 })
				S.shake(T, 0.5)
				S.hit(u, T, 5, 9 * k, { knock = 40, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				for i = 1, N do
					S.fade(panels[i].board, 0.4)
					S.fade(panels[i].frame, 0.4)
					S.fade(panels[i].cloud, 0.4)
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
			screen(ps, item)
		end,
	}
end
