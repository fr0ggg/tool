-- NAVIGATORE (stella K, potere): la spinta di velocita' e di salto resta. In piu' accanto a te si accende
-- uno schermo volante con la mappa: "RICALCOLO PERCORSO...". Per terra si disegna una strada luminosa
-- che curva fino al nemico, con le frecce che ci corrono sopra. "TRA 20 METRI... ARRIVO!": dal cielo cade
-- una PUNTINA DELLA MAPPA gigante (il cerchio e' l'avviso) e si pianta su di lui: "DESTINAZIONE RAGGIUNTA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local SKY = Color3.fromRGB(80, 200, 255)
	local PIN = Color3.fromRGB(235, 60, 60)

	local function route(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cS = item.colors[2] or SKY
		local c = G.fxColor(item.fx, PIN)
		local L = 2.6
		local screen = S.part({ size = Vector3.new(2.4, 1.6, 0.2), color = cB, life = L })
		local map = S.part({ size = Vector3.new(2, 1.2, 0.22), color = cS, neon = true, life = L })
		local arrows = {}
		for i = 1, 5 do
			arrows[i] = S.part({ shape = "Wedge", size = Vector3.new(1, 0.25, 1.3), color = cS, neon = true, transp = 1, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = c, transp = 1, life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.35, 0.35), color = Color3.fromRGB(200, 200, 205), mat = "Metal", transp = 1, life = L })
		-- st.A/B/M = curva della strada (bezier), st.go = strada accesa, st.pinY = altezza della puntina
		local st = { go = false, pinY = 30 }
		local function bez(s)
			return st.A:Lerp(st.M, s):Lerp(st.M:Lerp(st.B, s), s)
		end
		S.loop(function(dt, t)
			if not screen.Parent or not u.alive then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(2.6, 2.4 + math.sin(t * 3) * 0.15, -0.5) * CFrame.Angles(0, -0.4, 0)
			screen.CFrame = cf
			map.CFrame = cf * CFrame.new(0, 0, -0.03)
			if st.go then
				for i = 1, 5 do
					local s = ((i - 1) / 5 + t * 0.7) % 1
					local p = bez(s) + UP * 0.25
					local q = bez(math.min(s + 0.02, 1)) + UP * 0.25
					if (q - p).Magnitude > 0.01 then
						arrows[i].CFrame = CFrame.lookAt(p, q) * CFrame.Angles(0, math.pi, 0)
					end
				end
				head.CFrame = CFrame.new(st.B + UP * (st.pinY + 4))
				tip.CFrame = CFrame.new(st.B + UP * (st.pinY + 1.5)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.say(screen, "RICALCOLO PERCORSO...", cS, 0.8)
		S.show("screen", screen, { tx = "GIRA_DRITTO_RICALCOLO", c = cS, dur = 0.8 })
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local B = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, B)
				st.A, st.B = A, B
				st.M = (A + B) / 2 + Vector3.new(-d.Z, 0, d.X) * 5
				st.go = true
				for i = 1, 5 do
					arrows[i].Transparency = 0.1
				end
				S.fx("line", { from = A + UP * 0.2, to = st.M + UP * 0.2, c = cS, w = 0.6 })
				S.fx("line", { from = st.M + UP * 0.2, to = B + UP * 0.2, c = cS, w = 0.6 })
				S.warn(B, 3.5, 1.2, c)
			end },
			{ 0.8, function()
				S.say(screen, "TRA 20 METRI... ARRIVO!", cS, 0.7)
				head.Transparency = 0
				tip.Transparency = 0
				S.anim(0.6, function(a)
					st.pinY = 30 * (1 - a * a)
				end)
			end },
			{ 1.4, function()
				if not (u.alive and st.B) then
					return
				end
				S.show("label", st.B + UP * 8, { tx = "DESTINAZIONE RAGGIUNTA!", c = c, size = 1.1 })
				S.show("ring", st.B + UP * 0.4, { c = c, r = 4, dur = 0.4 })
				S.fx("crater", { pos = st.B, r = 2.5 })
				S.shake(st.B, 0.4)
				S.hit(u, st.B, 3.5, 9 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2, function()
				S.fade(head, 0.4)
				S.fade(tip, 0.4)
				S.fade(screen, 0.4)
				S.fade(map, 0.4)
				for i = 1, 5 do
					S.fade(arrows[i], 0.3)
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
			route(ps, item)
		end,
	}
end
