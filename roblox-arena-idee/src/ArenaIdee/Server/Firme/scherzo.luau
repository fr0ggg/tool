-- SCHERZO (stella F, trappola): il vecchio PESCE D'APRILE! Da te partono tre pesciolini di carta colorata che
-- nuotano nell'aria a zig zag, "PSST...", e uno dopo l'altro si attaccano alla schiena del nemico: "TAC!"
-- (ogni volta il cerchio avvisa). Lui non se ne accorge... finche' i tre pesci sbattono la coda tutti
-- insieme e lo sollevano in aria tra i coriandoli: "PESCE D'APRILE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(255, 120, 170), Color3.fromRGB(80, 190, 255), Color3.fromRGB(255, 210, 60) }
	local NF = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local c = G.fxColor(item.fx, cols[1] or COLS[1])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local P = e and S.ground(G.pos(e)) or S.ground(spot + dir * 6)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local fish = {}
				for i = 1, NF do
					local col = cols[i] or COLS[i]
					fish[i] = { body = S.part({ size = Vector3.new(0.15, 1.1, 2), color = col, mat = "Fabric", life = 4 }),
						tail = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1.2, 0.9), color = col, mat = "Fabric", life = 4 }),
						cf = CFrame.new(G.pos(u) + UP * 3), on = nil, flap = 3, lift = 0 }
				end
				S.loop(function(dt, t)
					if not S.alive(rec) then
						return false
					end
					for i = 1, NF do
						local f = fish[i]
						if f.body.Parent and not f.free then
							if f.on and f.on.alive then
								-- attaccato alla schiena: dietro di lui rispetto a te
								local p = G.pos(f.on) + d * 0.9 + UP * (0.2 + (i - 2) * 0.7 + f.lift) + side * ((i - 2) * 0.3)
								f.cf = CFrame.lookAt(p, p + side * ((i % 2 == 0) and 1 or -1))
							end
							f.body.CFrame = f.cf
							f.tail.CFrame = f.cf * CFrame.new(0, 0, 1.3) * CFrame.Angles(0, math.sin(t * 6 * f.flap) * 0.6, 0) * CFrame.Angles(0, math.pi, 0)
						end
					end
					return true
				end, 4)
				S.say(u.model or G.pos(u), "PSST...", Color3.new(1, 1, 1), 0.6)
				-- ogni pesce nuota a zig zag fino alla schiena del nemico
				local function swim(i, t0)
					local f = fish[i]
					G.after(t0 - 0.6, function()
						if S.alive(rec) then
							S.warn(P, 3, 0.6, c)
						end
					end, "scherzo avviso")
					G.after(t0 - 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local A = G.pos(u) + UP * 3
						local B = P + d * 1 + UP * 3
						S.anim(0.75, function(a)
							local p = A:Lerp(B, a) + side * math.sin(a * math.pi * 3) * 2 + UP * math.sin(a * math.pi) * 2
							local q = A:Lerp(B, math.min(1, a + 0.05)) + side * math.sin((a + 0.05) * math.pi * 3) * 2 + UP * math.sin((a + 0.05) * math.pi) * 2
							if (q - p).Magnitude > 0.01 then
								f.cf = CFrame.lookAt(p, q)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local _, list = S.hit(u, P, 3, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
							local t1 = list and list[1] and list[1].u
							if t1 then
								f.on = t1
								f.flap = 1
								S.show("label", G.pos(t1) + UP * 4, { tx = "TAC!", c = cols[i] or COLS[i], size = 0.8 })
							else
								f.free = true
								S.fly(f.body, f.body.Position, S.ground(P) + UP * 0.2, 0.3, 1)
								S.fade(f.body, 0.5)
								S.fade(f.tail, 0.5)
							end
						end)
					end, "scherzo nuota")
				end
				for i = 1, NF do
					swim(i, 0.85 + (i - 1) * 0.35)
				end
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t1 = fish[1].on or fish[2].on or fish[3].on
					local Q = t1 and t1.alive and S.ground(G.pos(t1)) or P
					S.say(Q + UP * 6, "NON SE NE ACCORGE...", Color3.new(1, 1, 1), 0.7)
					S.warn(Q, 3.5, 0.8, c)
					G.after(0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, NF do
							fish[i].flap = 5
							S.anim(0.6, function(a)
								fish[i].lift = 3 * a
							end)
						end
						S.show("label", Q + UP * 7, { tx = "PESCE D'APRILE!", c = cols[1] or COLS[1], size = 1.3 })
						S.show("confetti", Q + UP * 3, { c = cols[1] or COLS[1], c2 = cols[2] or COLS[2], n = 20 })
						local _, list = S.hit(u, Q, 3.5, 9 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
						for n = 1, #(list or {}) do
							S.status(list[n].u, "confuse", 1.5, 1, u)
						end
					end, "scherzo finale")
				end, "scherzo attesa")
				G.after(3.4, function()
					for i = 1, NF do
						fish[i].on = nil
						fish[i].free = true
						if fish[i].body.Parent then
							local p0 = fish[i].body.Position
							S.fly(fish[i].body, p0, p0 + UP * 6 + side * (i - 2) * 3, 0.5, 1)
							S.fade(fish[i].body, 0.5)
							S.fade(fish[i].tail, 0.5)
						end
					end
				end, "scherzo via")
			end, "scherzo")
		end,
	}
end
