-- CINTURA PORTA ATTREZZI (stella S, buff): ogni attrezzo a portata di mano, piu' forza e piu' velocita' come
-- sempre. In piu' dalla cintura saltano giu' tre attrezzi con le gambette, la SQUADRA DI LAVORO: pinza,
-- cacciavite e martello marciano in fila fino al nemico (il cerchio avvisa) e ognuno fa il suo lavoretto:
-- la pinza pizzica ("PIZZICO!"), il cacciavite fa "GIRA GIRA!" e il martello si alza in alto... "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(140, 85, 45)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local GRIP = { Color3.fromRGB(230, 60, 50), Color3.fromRGB(250, 200, 40), Color3.fromRGB(150, 100, 60) }

	local function crew(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		-- tre attrezzi: manico + testa + due gambette
		local tools = {}
		local SHAPES = {
			{ Vector3.new(0.5, 1.6, 0.5), Vector3.new(1.4, 0.35, 0.35) }, -- pinza (becchi aperti)
			{ Vector3.new(0.6, 1.4, 0.6), Vector3.new(0.2, 1.6, 0.2) }, -- cacciavite
			{ Vector3.new(0.4, 2.2, 0.4), Vector3.new(1.8, 0.8, 0.8) }, -- martello
		}
		for i = 1, 3 do
			tools[i] = {
				h = S.part({ size = SHAPES[i][1], color = GRIP[i], life = L }),
				t = S.part({ size = SHAPES[i][2], color = cS, mat = "Metal", life = L }),
				l1 = S.part({ size = Vector3.new(0.2, 0.9, 0.2), color = item.colors[1] or LEATHER, life = L }),
				l2 = S.part({ size = Vector3.new(0.2, 0.9, 0.2), color = item.colors[1] or LEATHER, life = L }),
				pos = O + side * (1.5 + i * 0.3) - d * (i - 1) * 1.5, y = 0, rot = 0, walk = true,
			}
		end
		local spots = { P + side * 2.2, P - side * 2.2, P - d * 2.4 }
		S.loop(function(dt, t)
			if not tools[1].h.Parent then
				return false
			end
			for i = 1, 3 do
				local m = tools[i]
				local hop = m.walk and math.abs(math.sin(t * 12 + i * 2)) * 0.5 or 0
				local base = CFrame.lookAt(m.pos + UP * (1.1 + hop + m.y), m.pos + UP * (1.1 + hop + m.y) + d)
				local body = base * CFrame.new(0, 0.8, 0)
				if i == 1 then
					m.h.CFrame = body
					m.t.CFrame = body * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, m.rot)
				elseif i == 2 then
					m.h.CFrame = body * CFrame.Angles(0, m.rot, 0)
					m.t.CFrame = body * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, m.rot, 0)
				else
					local sw = body * CFrame.new(0, -1, 0) * CFrame.Angles(m.rot, 0, 0) * CFrame.new(0, 1, 0)
					m.h.CFrame = sw
					m.t.CFrame = sw * CFrame.new(0, 1.2, 0)
				end
				local s = m.walk and math.sin(t * 12 + i * 2) * 0.6 or 0
				m.l1.CFrame = base * CFrame.new(-0.3, -0.45, 0) * CFrame.Angles(s, 0, 0)
				m.l2.CFrame = base * CFrame.new(0.3, -0.45, 0) * CFrame.Angles(-s, 0, 0)
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 5, "SQUADRA AL LAVORO!", c, 0.8)
		S.warn(P, 3.5, 1.1, c)
		local from = {}
		for i = 1, 3 do
			from[i] = tools[i].pos
		end
		S.anim(0.8, function(a)
			for i = 1, 3 do
				tools[i].pos = S.ground(from[i]:Lerp(spots[i], S.ease.inOut(a)))
			end
		end, function()
			for i = 1, 3 do
				tools[i].walk = false
			end
		end)
		S.seq({
			{ 1.0, function()
				S.anim(0.2, function(a)
					tools[1].rot = math.sin(a * math.pi * 2) * 0.6
				end)
				S.show("label", P + UP * 5, { tx = "PIZZICO!", c = GRIP[1], size = 0.9 })
				if u.alive then
					S.hit(u, P, 3.5, 3 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				S.anim(0.4, function(a)
					tools[2].rot = a * math.pi * 6
				end)
				S.show("label", P + UP * 5.5, { tx = "GIRA GIRA!", c = GRIP[2], size = 0.9 })
				if u.alive then
					S.hit(u, P, 3.5, 3 * k, { knock = 2, stun = 0.4, fx = item.fx, bag = bag })
				end
			end },
			{ 1.6, function()
				S.warn(P, 4, 0.7, c)
				S.say(tools[3].h, "OCCHIO...", cS, 0.6)
				S.anim(0.55, function(a)
					tools[3].rot = -1.6 * S.ease.out(a)
					tools[3].y = 2 * a
				end)
			end },
			{ 2.3, function()
				S.anim(0.1, function(a)
					tools[3].rot = -1.6 + 3.1 * a
				end)
				S.show("label", P + UP * 6, { tx = "BONK!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.5)
				if u.alive then
					S.hit(u, P, 4, 9 * k, { knock = 30, up = 8, fx = item.fx, bag = bag })
				end
			end },
			{ 2.6, function()
				S.say(u.model or (G.pos(u) + UP * 4), "CLIC! LAVORO FINITO!", cS, 0.7)
				for i = 1, 3 do
					for _, p in ipairs({ tools[i].h, tools[i].t, tools[i].l1, tools[i].l2 }) do
						S.fade(p, 0.4)
					end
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
				crew(ps, item)
			end, "cintura_porta_attrezzi")
		end,
	}
end
