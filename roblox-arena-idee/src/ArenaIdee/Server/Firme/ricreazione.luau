-- RICREAZIONE (stella F, potere): la merenda e la corsa normali restano ("INTERVALLO!"). In piu' attorno al
-- nemico si disegna col gesso la PISTA DEI TAPPI, un circuito tondo con la riga del traguardo. Dai un
-- colpetto col dito a un tappo gigante, "TIC!", e lui sfreccia sulla pista: "PRIMO GIRO!", poi "ULTIMO
-- GIRO!" sempre piu' stretto (il cerchio sul nemico avvisa). All'ultima curva taglia dritto in mezzo alla
-- pista e lo travolge: "TRAGUARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 235)
	local CAP = Color3.fromRGB(220, 50, 50)
	local ND = 14
	local R = 6

	local function recess(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CAP
		local c = G.fxColor(item.fx, cC)
		S.say(u.model, "INTERVALLO!", c, 0.7)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 35)
			local P = S.ground(e and G.pos(e) or S.front(u, 12, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local th0 = math.atan2(-d.Z, -d.X)
			local function ring(th, r)
				return P + Vector3.new(math.cos(th), 0, math.sin(th)) * r
			end
			-- il circuito di gesso: puntini che si disegnano in giro
			for i = 1, ND do
				G.after(i * 0.04, function()
					local th = th0 + i / ND * math.pi * 2
					S.part({ size = Vector3.new(0.5, 0.06, 1.6), color = CHALK, mat = "Slate", transp = 0.3, life = 2.6, shadow = false,
						cf = CFrame.lookAt(ring(th, R) + UP * 0.05, ring(th + 0.1, R) + UP * 0.05) })
				end, "ricreazione pista")
			end
			local S0 = ring(th0, R)
			S.part({ size = Vector3.new(0.4, 0.07, 3), color = CHALK, neon = true, transp = 0.2, life = 2.6, shadow = false, cf = CFrame.lookAt(S0 + UP * 0.06, S0 + UP * 0.06 + d) })
			S.show("label", S0 + UP * 2, { tx = "VIA!", c = CHALK, size = 0.6 })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2, 2), color = cC, mat = "Metal", life = 2.7 })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.3, 2.3), color = CHALK, mat = "Metal", life = 2.7 })
			local st = { pos = S0, spin = 0 }
			S.loop(function(dt)
				if not cap.Parent then
					return false
				end
				st.spin = st.spin + dt * 8
				cap.CFrame = CFrame.new(st.pos + UP * 0.35) * CFrame.Angles(0, st.spin, math.pi / 2)
				rim.CFrame = cap.CFrame * CFrame.new(-0.1, 0, 0)
				return true
			end, 2.7)
			S.seq({
				{ 0.7, function()
					if not u.alive then
						return
					end
					S.say(u.model, "TIC!", CHALK, 0.4)
					S.show("label", P + UP * 6, { tx = "PRIMO GIRO!", c = CHALK, size = 0.7 })
					S.anim(0.7, function(a)
						st.pos = ring(th0 + a * math.pi * 2, R)
					end)
				end },
				{ 1.4, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "ULTIMO GIRO!", c = c, size = 0.9 })
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 3, 0.8, c)
					S.anim(0.55, function(a)
						st.pos = ring(th0 + a * math.pi * 1.6, R - 2 * a)
					end)
				end },
				{ 1.95, function()
					if not u.alive then
						return
					end
					local a = st.pos
					local b = P + (P - a).Unit * 6
					local seen = {}
					local last = a
					S.anim(0.25, function(x)
						st.pos = a:Lerp(b, x)
						S.sweep(u, last + UP, st.pos + UP, 2.6, 10 * k, { knock = 22, up = 10, stun = 0.3, fx = item.fx, bag = bag }, seen)
						last = st.pos
					end, function()
						S.show("label", P + UP * 5, { tx = "TRAGUARDO!", c = c, size = 1.3 })
						S.show("confetti", P + UP * 2, { c = cC, c2 = CHALK, n = 14 })
						S.fade(cap, 0.3)
						S.fade(rim, 0.3)
					end)
				end },
			})
		end, "ricreazione tappi")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			recess(ps, item)
		end,
	}
end
