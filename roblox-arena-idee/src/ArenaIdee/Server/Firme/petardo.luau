-- PETARDO (stella D, bomba): una fila di petardi legati alla miccia striscia per terra come un
-- serpentello ("SSSS...") fino al nemico e gli si arrotola attorno in cerchio. Sotto ogni petardo si
-- accende un cerchietto; la scintilla corre lungo la miccia e scoppiano uno dopo l'altro, in giro
-- tondo: "PAM! PUM! PAM!". Per ultimo il petardone di testa salta in mezzo al cerchio: "BADABUM!"
-- con una pioggia di scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local SPARK = Color3.fromRGB(255, 220, 90)
	local N = 6
	local GAP = 2.7
	local R = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			dir = dir or S.dir(u)
			local base = S.ground(spot or (G.pos(u) + dir * 6))
			local segs = {}
			for i = 1, N do
				segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = (i % 2 == 0) and c or (item.colors[2] or Color3.fromRGB(240, 230, 210)), life = 7 })
			end
			local head = S.model(item, { height = 1.6 })
			S.remove(head, 7)
			S.say(head, "SSSS...", SPARK, 1.2)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- bersaglio scelto dopo l'entrata e poi bloccato
				local t = S.enemy(u, 40)
				local ctr = S.ground(t and G.pos(t) or (base + dir * 10))
				local d = G.flatDir(base, ctr)
				local entry = ctr - d * R
				local L = math.max(0.1, (entry - base).Magnitude)
				local total = L + math.pi * 2 * R
				local function path(s)
					if s <= 0 then
						return base
					elseif s < L then
						local side = Vector3.new(-d.Z, 0, d.X)
						return base + d * s + side * math.sin(s * 0.9) * 0.8
					end
					local ang = (s - L) / R
					local o = -d
					return ctr + Vector3.new(o.X * math.cos(ang) - o.Z * math.sin(ang), 0, o.X * math.sin(ang) + o.Z * math.cos(ang)) * R
				end
				local time = total / 15
				S.anim(time, function(a)
					local s = a * total
					local hp = path(s)
					S.place(head, CFrame.lookAt(hp + UP * 0.8, path(s + 0.5) + UP * 0.8))
					for i = 1, N do
						local p = path(s - i * GAP)
						local q = path(s - i * GAP + 0.5)
						if (q - p).Magnitude > 0.01 then
							segs[i].CFrame = CFrame.lookAt(p + UP * 0.35, q + UP * 0.35) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					-- avvisi: uno per petardo, in ordine dalla coda, e il grande in mezzo
					for i = N, 1, -1 do
						local order = N - i
						S.warn(S.ground(segs[i].Position), 2.6, 0.6 + order * 0.3, SPARK)
					end
					S.warn(ctr, 5, 0.6 + N * 0.3 + 0.4, c)
					S.say(head, "FSSSS!", SPARK, 1)
					for i = N, 1, -1 do
						local order = N - i
						G.after(0.6 + order * 0.3, function()
							if not (S.alive(rec) and u.alive and segs[i].Parent) then
								return
							end
							local p = S.ground(segs[i].Position)
							S.hit(u, p, 2.8, 2.5 * k, { knock = 10, up = 35, fx = item.fx, bag = rec })
							S.fx("pop", { pos = p + UP, r = 2.5, c = SPARK })
							S.show("label", p + UP * 2.5, { tx = (order % 2 == 0) and "PAM!" or "PUM!", c = c })
							S.remove(segs[i])
						end, "petardo")
					end
					local tHop = 0.6 + N * 0.3
					G.after(tHop, function()
						if not (S.alive(rec) and head.Parent) then
							return
						end
						S.fly(head, S.cf(head).Position, ctr + UP * 0.8, 0.4, 4, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.boom(u, ctr + UP, 5, 10 * k, { knock = 45, up = 50, fx = item.fx, bag = rec, c = SPARK })
							S.show("label", ctr + UP * 4, { tx = "BADABUM!", c = SPARK, size = 1.5 })
							S.show("firework", ctr, { c = c, c2 = SPARK, n = 4 })
							S.show("sparkle", ctr + UP * 3, { c = SPARK, n = 16, r = 5 })
							S.shake(ctr, 1.2)
							S.remove(head)
						end, 2)
					end, "petardo")
				end)
			end, "petardo")
		end,
	}
end
