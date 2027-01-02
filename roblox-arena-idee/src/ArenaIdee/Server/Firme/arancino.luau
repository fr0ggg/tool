-- ARANCINO (stella E, bomba): lanci l'arancino sul nemico (cerchio arancione per tutto il volo) e
-- atterra fumando ("FSSS..."). Dopo un secondo si spacca in due ("CRACK!") e il cuore di formaggio fuso
-- schizza fili gialli che legano i nemici colpiti fra loro (e l'ultimo al cuore dell'arancino): chi
-- prova ad allontanarsi tira il filo e viene richiamato indietro ("BOING!"), trascinando l'altro.
-- Dopo 3,5 s i fili si spezzano ("STRAPP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(255, 220, 90)
	local CRUST = Color3.fromRGB(215, 140, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, CRUST)
			local R = math.clamp(6 * (item.size or 1), 5, 8)
			dir = dir or S.dir(u)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 40)
				local P = t and S.ground(G.pos(t)) or S.ground(G.pos(u) + dir * 14)
				local ball = S.model(item, { height = 1.8 })
				S.remove(ball, 3)
				S.warn(P, R, 1.85, c)
				S.fly(ball, G.pos(u) + UP * 2, P + UP * 0.9, 0.7, 7, function()
					S.show("smoke", P + UP, { c = Color3.fromRGB(200, 200, 200), n = 6, dur = 1 })
					S.fx("fuse", { pos = P + UP, time = 1 })
					S.say(P + UP * 2.5, "FSSS...", c, 0.9)
				end, 2)
				G.after(1.7, function()
					S.remove(ball)
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- si spacca: due meta' volano via
					for s = -1, 1, 2 do
						local half = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[1] or CRUST, life = 1.2 })
						S.fly(half, P + UP, S.ground(P + Vector3.new(-dir.Z, 0, dir.X) * s * 3), 0.4, 2, nil, s)
					end
					local core = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = CHEESE, cf = CFrame.new(P + UP * 0.6), life = 4.5 })
					S.show("label", P + UP * 4, { tx = "CRACK!", c = CHEESE, size = 1.3 })
					S.fx("pop", { pos = P + UP, r = R, c = CHEESE })
					local _, list = S.hit(u, P, R, 8 * k, { knock = 6, fx = item.fx, bag = rec })
					-- la catena: v1 - v2 - ... - cuore
					local chain = {}
					for i = 1, math.min(#list, 4) do
						chain[#chain + 1] = list[i].u
					end
					chain[#chain + 1] = core
					local threads, tug = {}, {}
					for i = 1, #chain - 1 do
						threads[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = CHEESE, life = 4.5 })
					end
					local function at(x)
						if x == core then
							return core.Position
						end
						return G.pos(x) + UP * 0.5
					end
					S.loop(function(dt, tt)
						local ok = S.alive(rec) and u.alive and tt < 3.5
						for i = 1, #threads do
							local a, b = chain[i], chain[i + 1]
							if not ok or not (a.alive and (b == core or b.alive)) then
								S.remove(threads[i])
							elseif threads[i].Parent then
								local pa, pb = at(a), at(b)
								local len = (pb - pa).Magnitude
								local w = math.clamp(0.5 - len / 30, 0.1, 0.5)
								threads[i].Size = Vector3.new(w, w, math.max(0.2, len))
								threads[i].CFrame = CFrame.lookAt((pa + pb) / 2, pb)
								if len > 7 then
									local pull = G.flatDir(pa, pb)
									for _, x in ipairs({ a, b }) do
										if x ~= core and not (tug[x] and G.now() < tug[x]) then
											tug[x] = G.now() + 0.6
											G.knock(x, (x == a and pull or -pull) * 45 + UP * 8)
											S.show("label", x, { tx = "BOING!", c = CHEESE })
										end
									end
								end
							end
						end
						if not ok then
							S.say(P + UP * 2, "STRAPP!", CHEESE, 0.7)
							S.fade(core, 0.4)
							return false
						end
						return true
					end, 4)
				end, "arancino")
			end, "arancino")
		end,
	}
end
