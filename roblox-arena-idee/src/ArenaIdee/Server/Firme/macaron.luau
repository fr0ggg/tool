-- MACARON (stella K, shoot): le raffiche di dolcetti pastello che fanno girare la testa restano. Al primo
-- colpo e poi ogni quattro, attorno al nemico tre MACARON giganti si mettono in piedi come ruote e fanno un
-- girotondo sempre piu' veloce (il cerchio pastello avvisa): "GIRA LA TESTA!". Poi saltano su uno alla volta
-- e gli si impilano in testa, "PLIC! PLOC! PLAC!", finche' la torre traballa e crolla: "CRUNCH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 245, 225)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local WORDS = { "PLIC!", "PLOC!", "PLAC!" }

	local function waltz(ps, item, w)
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
		local L = 3.1
		local ms = {}
		for i = 1, 3 do
			ms[i] = {
				a = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3, 3), color = cols[i], life = L }),
				b = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3, 3), color = cols[i], life = L }),
				f = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = CREAM, life = L }),
			}
		end
		-- ang = giro del girotondo, spd = velocita', R = raggio; m.cf (se c'e') = posto fisso del macaron
		local st = { ang = 0, spd = 1.5, R = 5 }
		local function put(m, cf)
			m.a.CFrame = cf * CFrame.new(-0.45, 0, 0)
			m.b.CFrame = cf * CFrame.new(0.45, 0, 0)
			m.f.CFrame = cf
		end
		local function ringCF(i)
			local a = st.ang + i * math.pi * 2 / 3
			local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R + UP * 1.6
			local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
			return CFrame.lookAt(pos, pos + tan) * CFrame.Angles(st.ang * st.R / 1.5, 0, 0)
		end
		S.loop(function(dt, t)
			if not ms[1].f.Parent then
				return false
			end
			st.ang = st.ang + dt * st.spd
			for i = 1, 3 do
				local m = ms[i]
				put(m, m.cf or ringCF(i))
			end
			return t < L - 0.05
		end, L)
		S.say(P + UP * 6, "GIRA LA TESTA!", cols[2], 0.9)
		S.warn(P, 5.5, 1.1, c)
		S.anim(1.1, function(a)
			st.spd = 1.5 + 6 * a
			st.R = 5 - 1.5 * a
		end)
		-- un macaron salta dal girotondo al suo posto nella pila sopra il nemico
		local function hop(i)
			local m = ms[i]
			local from = ringCF(i)
			local to = CFrame.new(P + UP * (4.2 + (i - 1) * 1.3)) * FLAT
			m.cf = from
			S.anim(0.22, function(a)
				m.cf = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3
			end, function()
				m.cf = to
				S.say(m.f, WORDS[i], cols[i], 0.4)
			end)
		end
		S.seq({
			{ 0.9, function()
				if u.alive then
					S.show("glyphs", P + UP * 4, { tx = "@", c = cols[3], n = 5, mode = "swirl", dur = 0.6 })
					S.hit(u, P, 5.5, 2 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end },
			{ 1.15, function()
				S.warn(P, 3.5, 0.6, cols[1])
				hop(1)
			end },
			{ 1.35, function()
				hop(2)
			end },
			{ 1.55, function()
				hop(3)
			end },
			{ 1.8, function()
				if u.alive then
					S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				end
				S.warn(P, 5.5, 0.7, c)
				S.say(ms[3].f, "TRABALLA...", cols[3], 0.5)
			end },
			{ 2.0, function()
				for i = 1, 3 do
					local m = ms[i]
					local base = m.cf
					S.anim(0.4, function(a)
						m.cf = base * CFrame.Angles(0, 0, math.sin(a * math.pi * 3) * 0.25 * i)
					end)
				end
			end },
			{ 2.5, function()
				for i = 1, 3 do
					local m = ms[i]
					local a0 = i * math.pi * 2 / 3
					local from = m.cf
					local to = CFrame.new(P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 4 + UP * 0.4) * FLAT
					S.anim(0.25, function(a)
						m.cf = from:Lerp(to, a)
					end)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = cols[2], size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[3], n = 14 })
				S.hit(u, P, 5.5, 4 * k, { knock = 20, up = 8, fx = item.fx, bag = w })
			end },
			{ 2.75, function()
				for i = 1, 3 do
					S.fade(ms[i].a, 0.3)
					S.fade(ms[i].b, 0.3)
					S.fade(ms[i].f, 0.3)
				end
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
				waltz(ps, item, w)
			end, "macaron")
		end,
	}
end
