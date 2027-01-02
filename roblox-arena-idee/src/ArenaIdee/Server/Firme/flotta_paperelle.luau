-- FLOTTA DI PAPERELLE (stella N, summon): le quattro paperelle che beccano le caviglie arrivano come sempre.
-- In piu' decolla la PATTUGLIA ACROBATICA DI GOMMA: altre quattro paperelle con l'elica in testa volano in
-- formazione a V con la scia di fumo colorato ("PATTUGLIA, IN FORMAZIONE!"), disegnano un cerchio di fumo
-- sopra il nemico (l'avviso) e poi scendono in picchiata una dopo l'altra: "QUAAAK!", "QUAAAK!"... A fine
-- esibizione risalgono insieme in un'esplosione di coriandoli: "TA-DAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local ORANGE = Color3.fromRGB(255, 135, 30)
	local SMOKE = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 230, 120), Color3.fromRGB(255, 160, 230) }
	local N = 4

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, cO)
			local L = 3.9
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or S.front(u, 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local ducks = {}
				for i = 1, N do
					local ok, m = pcall(S.prop, "toy", "duck", { cY, cO, cY }, 1.6)
					if not ok or not m then
						m = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.3, 1.4), color = cY })
					end
					S.remove(m, L)
					local prop = S.part({ size = Vector3.new(2, 0.1, 0.3), color = SMOKE[i], life = L })
					local row = math.floor(i / 2)
					local sgn = (i % 2 == 0) and 1 or -1
					ducks[i] = { m = m, prop = prop, pos = me + UP * 2, vel = d, off = (i == 1) and Vector3.new() or (side * sgn * 2.2 * row - d * 2.2 * row), mode = "v" }
				end
				local st = { lead = me + UP * 3 }
				S.say(ducks[1].prop, "PATTUGLIA, IN FORMAZIONE!", cO, 0.9)
				S.anim(0.8, function(a)
					st.lead = (me + UP * 3):Lerp(P + UP * 9 - d * 5, a)
				end)
				S.loop(function(dt, t)
					if not (S.alive(rec) and ducks[1].prop.Parent) then
						return false
					end
					for i = 1, N do
						local dk = ducks[i]
						local target
						if dk.mode == "v" then
							target = st.lead + dk.off
						elseif dk.mode == "ring" then
							local a = t * 2.4 + i * math.pi / 2
							target = P + UP * 8 + Vector3.new(math.cos(a), 0, math.sin(a)) * 5
						elseif dk.mode == "dive" then
							target = P + UP * 0.8
						else
							target = P + UP * 12 + Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57)) * 3
						end
						local f = math.min(1, dt * ((dk.mode == "dive") and 14 or 6))
						local np = dk.pos:Lerp(target, f)
						local mv = np - dk.pos
						if mv.Magnitude > 0.02 then
							dk.vel = mv.Unit
						end
						dk.pos = np
						if dk.m.Parent then
							S.place(dk.m, CFrame.lookAt(np, np + dk.vel))
						end
						dk.prop.CFrame = CFrame.new(np + UP * 1.1) * CFrame.Angles(0, t * 30 + i, 0)
						if math.floor(t * 5) % 2 == i % 2 and math.floor((t - dt) * 5) ~= math.floor(t * 5) then
							S.show("smoke", np - dk.vel, { c = SMOKE[i], n = 1 })
						end
					end
					return true
				end, L)
				G.after(0.8, function()
					if not S.alive(rec) then
						return
					end
					for i = 1, N do
						ducks[i].mode = "ring"
					end
					S.warn(P, 5, 2.2, c)
					S.show("ring", P + UP * 8, { c = cY, r = 5, n = 2 })
				end, "pattuglia cerchio")
				for i = 1, N do
					G.after(1.6 + i * 0.25, function()
						if S.alive(rec) then
							ducks[i].mode = "dive"
							S.say(ducks[i].prop, "QUAAAK!", SMOKE[i], 0.4)
						end
					end, "pattuglia picchiata")
					G.after(1.85 + i * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pop", { c = SMOKE[i], pos = P + UP, r = 2.5 })
						S.hit(u, P, 3.5, 4 * k, { knock = 6, up = 3, fx = item.fx, bag = rec })
						ducks[i].mode = "up"
					end, "pattuglia colpo")
				end
				G.after(3.1, function()
					if not S.alive(rec) then
						return
					end
					S.show("confetti", P + UP * 12, { c = cY, c2 = cO, n = 14 })
					S.say(P + UP * 14, "TA-DAAA!", cO, 0.7)
				end, "pattuglia finale")
			end, "pattuglia")
		end,
	}
end
