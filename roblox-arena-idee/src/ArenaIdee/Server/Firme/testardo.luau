-- TESTARDO (stella K, buff): niente ti confonde e niente ti smuove, come sempre. In piu' accanto a te
-- salta fuori TESTONE, un sassolino con le sopracciglia aggrottate: davanti al nemico spunta un muretto
-- di mattoni e lui... ci va contro di testa. "TOC!" niente. "TOC!" si crepa. Intanto dietro il muro si
-- accende il cerchio: "TOOOC!", il muro esplode e i mattoni volano addosso al nemico. "PASSO SEMPRE IO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 85, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function headbutt(ps, item)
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
		local cR = item.colors[2] or Color3.fromRGB(150, 145, 140)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 60))
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = P - d * 4
		local start = A + side * 2.5 + d * 2
		local dist = (W - d * 1.8 - start):Dot(d)
		local T = 3.4
		local st = { x = 0, hop = 0, wall = 0, shake = 0 }
		local body = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.4, 2.6), color = cR, mat = "Slate", life = T })
		local eyes, brows = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, life = T })
			brows[i] = S.part({ size = Vector3.new(0.8, 0.2, 0.2), color = BLACK, life = T })
		end
		local bricks, free = {}, {}
		for i = 1, 6 do
			bricks[i] = S.part({ size = Vector3.new(2.3, 1.3, 1.2), color = BRICK, mat = "Brick", life = T })
		end
		local wcf = CFrame.lookAt(W, W + d)
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local p = start + d * (dist * st.x) + UP * (1.3 + math.abs(math.sin(st.hop)) * 0.8)
			local cb = CFrame.lookAt(p, p + d) * CFrame.Angles(-0.25 * st.x, 0, 0)
			body.CFrame = cb
			for i = 1, 2 do
				local sx = i == 1 and -1 or 1
				eyes[i].CFrame = cb * CFrame.new(0.5 * sx, 0.3, -1.1)
				brows[i].CFrame = cb * CFrame.new(0.5 * sx, 0.75, -1.15) * CFrame.Angles(0, 0, 0.45 * sx)
			end
			for i = 1, 6 do
				local b = bricks[i]
				if b.Parent and not free[i] then
					local col = (i - 1) % 3
					local row = math.floor((i - 1) / 3)
					local off = (row == 1) and 0.6 or 0
					local jig = math.sin(t * 50 + i) * 0.12 * st.shake
					b.CFrame = wcf * CFrame.new(-2.4 + col * 2.4 + off + jig, (0.65 + row * 1.35) - 3 * (1 - st.wall), 0)
				end
			end
			return t < T - 0.05
		end, T)
		S.say(body, "TESTA DURA!", cR, 0.7)
		S.anim(0.35, function(a)
			st.wall = S.ease.back(a)
		end)
		S.warn(P, 5, 0.9, c)
		local function charge(back)
			S.anim(0.25, function(a)
				st.x = back + (1 - back) * a * a
				st.hop = a * math.pi * 2
			end)
		end
		local function bump(txt)
			st.shake = 1
			S.show("label", W + UP * 5, { tx = txt, c = cR, size = 1 })
			S.anim(0.2, function(a)
				st.x = 1 - 0.35 * a
			end, function()
				st.shake = 0
			end)
		end
		S.seq({
			{ 0.25, function()
				charge(0)
			end },
			{ 0.5, function()
				bump("TOC!")
			end },
			{ 0.72, function()
				charge(0.65)
			end },
			{ 0.97, function()
				bump("TOC! CRIC...")
				S.say(body, "IO PASSO!", cR, 0.6)
				S.warn(P, 5, 1.05, c)
			end },
			{ 1.2, function()
				S.anim(0.3, function(a)
					st.x = 0.65 - 0.4 * a
					st.hop = a * math.pi * 3
				end)
			end },
			{ 1.5, function()
				charge(0.25)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", W + UP * 7, { tx = "TOOOC!", c = BRICK, size = 1.4 })
				S.shake(W, 1)
				for i = 1, 6 do
					local b = bricks[i]
					if b.Parent then
						free[i] = true
						local to = S.ground(P + side * ((i % 3) - 1) * 2 + d * (i > 3 and 2 or 0)) + UP * 0.6
						S.fly(b, b.Position, to, 0.27, 3, function()
							S.fade(b, 0.4)
						end, 1)
					end
				end
			end },
			{ 2.02, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				S.show("props", P + UP, { c = BRICK, n = 8, mode = "cube", dur = 0.6 })
				S.hit(u, P, 5.2, 9 * k, { knock = 24, up = 12, stun = 0.5, fx = item.fx, bag = bag })
				S.say(body, "PASSO SEMPRE IO!", cR, 0.8)
			end },
			{ 2.7, function()
				S.fade(body, 0.3)
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
					S.fade(brows[i], 0.3)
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
			G.after(0.2, function()
				headbutt(ps, item)
			end, "testardo")
		end,
	}
end
