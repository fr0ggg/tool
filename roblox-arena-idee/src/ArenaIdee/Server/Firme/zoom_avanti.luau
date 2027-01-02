-- ZOOM AVANTI (stella O, buff): diventi enorme come sempre. In piu' sopra il nemico compare la barra dello
-- zoom, con il "-" da una parte e il "+" dall'altra, e sotto un PIXEL piccolissimo che galleggia sulla sua
-- testa. Il cursore della barra scatta verso il "+": "200%"... "400%"... "800%!", e a ogni scatto il pixel
-- raddoppia, mentre a terra la sua ombra quadrata si allarga (e' l'avviso). Alla fine e' un cubone troppo
-- pesante: "TROPPO ZOOM!", e gli cade in testa, "TUNF!". Poi "100%": torna un puntino e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(80, 170, 255)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local SHADOW = Color3.fromRGB(20, 20, 30)
	local STEPS = { { 1.2, "200%" }, { 2.4, "400%" }, { 4.4, "800%!" } }

	local function zoom(ps, item)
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
		local cA = item.colors[1] or SKY
		local c = G.fxColor(item.fx, cA)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local st = { knob = -3, size = 0.6, y = 10, shake = 0 }
		local bar = S.face(P + UP * 15 + d * 1.5, -d)
		S.part({ size = Vector3.new(7, 0.3, 0.3), color = WHITE, cf = bar, life = L })
		S.part({ size = Vector3.new(0.9, 0.3, 0.3), color = WHITE, cf = bar * CFrame.new(4.4, 0, 0), life = L })
		S.part({ size = Vector3.new(0.9, 0.3, 0.3), color = WHITE, cf = bar * CFrame.new(-4.4, 0, 0), life = L })
		S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = WHITE, cf = bar * CFrame.new(-4.4, 0, 0), life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = L })
		local px = S.part({ size = Vector3.new(1, 1, 1), color = c, neon = true, life = L })
		local shadow = S.part({ size = Vector3.new(1, 0.1, 1), color = SHADOW, transp = 0.5, life = L })
		S.loop(function(dt, t)
			if not px.Parent then
				return false
			end
			knob.CFrame = bar * CFrame.new(-st.knob, 0, -0.2)
			local s = st.size
			local jig = Vector3.new(math.sin(t * 60) * st.shake, 0, math.cos(t * 55) * st.shake)
			px.Size = Vector3.new(s, s, s)
			px.CFrame = S.face(P + UP * (st.y + s / 2) + jig, d)
			shadow.Size = Vector3.new(s, 0.1, s)
			shadow.CFrame = S.face(P + UP * 0.1, d)
			return true
		end, L)
		S.show("label", P + UP * 18, { tx = "ZOOM...", c = cA, size = 0.8 })
		local function step(i)
			if not (u.alive and px.Parent) then
				return
			end
			local fromK, fromS = st.knob, st.size
			local toK = -3 + 2 * i
			S.anim(0.18, function(a)
				local b = S.ease.back(a)
				st.knob = fromK + (toK - fromK) * b
				st.size = fromS + (STEPS[i][1] - fromS) * b
			end)
			S.show("label", P + UP * 17, { tx = STEPS[i][2], c = (i == 3) and WHITE or cA, size = 0.8 + i * 0.2 })
		end
		S.seq({
			{ 0.3, function() step(1) end },
			{ 0.7, function() step(2) end },
			{ 1.1, function()
				step(3)
				S.warn(P, 3.6, 1.06, c)
			end },
			{ 1.4, function()
				st.shake = 0.25
				S.say(P + UP * 16, "TROPPO ZOOM!", WHITE, 0.6)
			end },
			{ 2.0, function()
				st.shake = 0
				S.anim(0.16, function(a)
					st.y = 10 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.6)
					S.show("label", P + UP * 8, { tx = "TUNF!", c = c, size = 1.4 })
					S.hit(u, P, 3.8, 12 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.6, function()
				S.show("label", P + UP * 9, { tx = "100%", c = WHITE, size = 0.9 })
				local fromK, fromS = st.knob, st.size
				S.anim(0.4, function(a)
					st.knob = fromK + (-3 - fromK) * a
					st.size = math.max(0.1, fromS * (1 - a))
				end)
			end },
			{ 3.0, function()
				S.fade(px, 0.2)
				S.fade(shadow, 0.2)
				S.fade(knob, 0.2)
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
				zoom(ps, item)
			end, "zoom_avanti")
		end,
	}
end
