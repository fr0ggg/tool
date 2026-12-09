-- RAPINATORE (stella F, lancio): il sacco del bottino ti compare in mano legato a una corda. Lo fai girare
-- sopra la testa come un lazo, sempre piu' veloce ("IL MIO BOTTINO!"): il cerchio a terra mostra fin
-- dove arriva e chi viene preso dal sacco che gira si becca un "SDENG!". Dopo due giri lo lasci andare:
-- vola dritto sul nemico (cerchio d'arrivo), si apre di colpo e lo sommerge di monete: "TUTTO MIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local ROPE = Color3.fromRGB(150, 110, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local R = 12 * sz
			dir = dir or S.dir(u)
			local sack = S.model(item, { height = 1.8 * sz })
			S.remove(sack, 3.6)
			local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = 2 })
			local st = { ang = math.atan2(dir.Z, dir.X), rad = 2, free = false }
			local function hand()
				return G.pos(u) + UP * 2.2
			end
			local function sackPos()
				return G.pos(u) + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.rad + UP * 1.6
			end
			local function draw()
				local p = sackPos()
				if sack.Parent then
					S.place(sack, CFrame.new(p) * CFrame.Angles(0, -st.ang, 0))
				end
				if rope.Parent then
					local h = hand()
					rope.Size = Vector3.new(0.15, 0.15, math.max(0.3, (p - h).Magnitude))
					rope.CFrame = CFrame.lookAt((p + h) / 2, p)
				end
			end
			draw()
			S.say(u.model, "IL MIO BOTTINO!", c, 0.8)
			-- avviso: il cerchio di quanto arriva il sacco, acceso per tutti i giri
			S.warn(G.pos(u), R + 1.5, 1.8, c)
			local seen = {}
			local prev = sackPos()
			local laps = 0
			local last = st.ang
			S.loop(function(dt, t)
				if st.free or not (S.alive(rec) and u.alive and sack.Parent) then
					return false
				end
				-- carica (0,6 s, il sacco si allontana piano) poi due giri veloci
				local speed
				if t < 0.6 then
					st.rad = 2 + (R - 2) * (t / 0.6)
					speed = 4 + t * 10
				else
					st.rad = R
					speed = 2 * math.pi / 0.55
				end
				st.ang = st.ang + speed * dt
				draw()
				local now = sackPos()
				if t >= 0.6 then
					if st.ang - last >= 2 * math.pi then
						last = st.ang
						laps = laps + 1
						seen = {}
					end
					local hits = S.sweep(u, prev, now, 2.2 * sz, 5 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "SDENG!", c = c, size = 0.8 })
					end
				else
					last = st.ang
				end
				prev = now
				return true
			end, 1.8)
			-- lo lascia andare sul nemico
			G.after(1.75, function()
				st.free = true
				S.remove(rope)
				if not (S.alive(rec) and u.alive and sack.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				local d = S.dir(u, rec.ps.aim)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 16))
				local r = 5 * sz
				S.warn(P, r, 0.6, c)
				S.say(u.model, "TIENI!", c, 0.6)
				S.fly(sack, sackPos(), P + UP * 1, 0.6, 6, function()
					if not (S.alive(rec) and u.alive) then
						S.remove(sack)
						return
					end
					S.remove(sack)
					S.fx("coins", { pos = P })
					S.show("props", P + UP * 2, { mode = "cyl", c = c, c2 = Color3.fromRGB(200, 160, 40), n = 16, size = 0.6 })
					S.show("label", P + UP * 6, { tx = "TUTTO MIO!", c = c, size = 1.2 })
					S.shake(P, 1)
					S.hit(u, P, r, 10 * k, { knock = 55, up = 10, fx = item.fx, bag = rec })
				end, 1.5)
			end, "rapinatore")
		end,
	}
end
