-- MACARON (stella K, shoot): le raffiche di dolcetti pastello che fanno girare la testa restano. Al primo
-- colpo e poi ogni quattro, accanto a te tre MACARON giganti mettono fuori i PIEDINI con la gonnellina di
-- crosta ("I PIEDINI!") e trotterellano in fila indiana come anatroccoli fino al nemico (il cerchio pastello
-- avvisa). Li' fanno un bell'inchino e poi uno alla volta gli saltano addosso: "PUF! PAF! POF!", nuvole di zucchero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 245, 225)
	local LEG = Color3.fromRGB(240, 200, 170)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local WORDS = { "PUF!", "PAF!", "POF!" }

	local function parade(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = {
			item.colors[1] or Color3.fromRGB(255, 170, 200),
			item.colors[2] or Color3.fromRGB(160, 235, 200),
			item.colors[3] or Color3.fromRGB(200, 170, 240),
		}
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local ms = {}
		for i = 1, 3 do
			ms[i] = {
				a = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.6, 2.6), color = cols[i], life = L }),
				b = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.6, 2.6), color = cols[i], life = L }),
				f = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.3, 2.3), color = CREAM, life = L }),
				l1 = S.part({ size = Vector3.new(0.25, 1, 0.25), color = LEG, life = L }),
				l2 = S.part({ size = Vector3.new(0.25, 1, 0.25), color = LEG, life = L }),
				pos = O + side * 2 - d * (i - 1) * 2.4, hop = 0, bow = 0, walk = true,
			}
		end
		-- la fila parte accanto a te e arriva davanti al nemico
		local goal = {}
		for i = 1, 3 do
			goal[i] = P - d * 3.2 + side * ((i - 2) * 2.6)
		end
		S.loop(function(dt, t)
			if not ms[1].f.Parent then
				return false
			end
			for i = 1, 3 do
				local m = ms[i]
				if m.f.Parent then
					local y = (m.walk and math.abs(math.sin(t * 14 + i)) * 0.6 or 0) + m.hop
					local cf = CFrame.lookAt(m.pos + UP * (1.4 + y), m.pos + UP * (1.4 + y) + d) * CFrame.Angles(-m.bow, 0, 0)
					m.a.CFrame = cf * CFrame.new(0, 0.45, 0) * FLAT
					m.b.CFrame = cf * CFrame.new(0, -0.45, 0) * FLAT
					m.f.CFrame = cf * FLAT
					local sw = m.walk and math.sin(t * 14 + i) * 0.6 or 0
					m.l1.CFrame = cf * CFrame.new(-0.5, -1.1, 0) * CFrame.Angles(sw, 0, 0)
					m.l2.CFrame = cf * CFrame.new(0.5, -1.1, 0) * CFrame.Angles(-sw, 0, 0)
				end
			end
			return t < L - 0.05
		end, L)
		S.say(ms[1].f, "I PIEDINI!", cols[2], 0.7)
		S.warn(P, 4, 1.1, c)
		local starts = {}
		for i = 1, 3 do
			starts[i] = ms[i].pos
		end
		S.anim(0.85, function(a)
			for i = 1, 3 do
				ms[i].pos = S.ground(starts[i]:Lerp(goal[i], S.ease.inOut(a)))
			end
		end, function()
			for i = 1, 3 do
				ms[i].walk = false
			end
			S.say(ms[2].f, "INCHINO!", cols[3], 0.5)
			S.anim(0.25, function(a)
				for i = 1, 3 do
					ms[i].bow = math.sin(a * math.pi) * 0.6
				end
			end)
		end)
		local function jump(i)
			local m = ms[i]
			local from = m.pos
			S.anim(0.2, function(a)
				m.pos = from:Lerp(P, a)
				m.hop = math.sin(a * math.pi) * 3
			end, function()
				S.fx("pop", { c = cols[i], pos = P + UP * 1.5, r = 3 })
				S.show("label", P + UP * (5 + i * 0.6), { tx = WORDS[i], c = cols[i], size = 0.9 + i * 0.15 })
				S.show("smoke", P + UP * 1.5, { c = cols[i], c2 = CREAM, n = 6 })
				for _, p in ipairs({ m.a, m.b, m.f, m.l1, m.l2 }) do
					S.remove(p)
				end
				if not u.alive then
					return
				end
				local last = i == 3
				local _, list = S.hit(u, P, 3.5, (last and 5 or 3) * k, { knock = last and 18 or 4, up = last and 6 or 0, fx = item.fx, bag = w })
				if last then
					for j = 1, #list do
						S.status(list[j].u, "confuse", 1.6, 1, u)
						S.show("glyphs", list[j].u, { tx = "@", c = cols[3], n = 5, mode = "swirl", dur = 1.2 })
					end
				end
			end)
		end
		S.seq({
			{ 1.0, function()
				S.warn(P, 3.5, 0.75, cols[2])
			end },
			{ 1.2, function()
				jump(1)
			end },
			{ 1.45, function()
				jump(2)
			end },
			{ 1.7, function()
				jump(3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.15, function()
				parade(ps, item, w)
			end, "macaron")
		end,
	}
end
