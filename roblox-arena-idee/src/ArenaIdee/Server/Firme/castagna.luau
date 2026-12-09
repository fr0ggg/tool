-- CASTAGNA (stella H, lancio): lanci un riccio di castagna spinoso che fa un rimbalzo a meta' strada
-- ("PUNG!") e poi piomba sul nemico dentro il suo cerchio. "CRAC!": il riccio si spacca in quattro spicchi
-- che schizzano via pungendo chi c'e' intorno, e saltano fuori tre castagne bollenti appena arrostite che
-- rimbalzano li' attorno (cerchietti arancioni) e scottano chi le prende: "SCOTTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HUSK = Color3.fromRGB(150, 190, 70)
	local NUT = Color3.fromRGB(110, 60, 30)
	local HOT = Color3.fromRGB(255, 140, 40)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local husk = item.colors[1] or HUSK
		local hot = G.fxColor(item.fx, HOT)
		local e = S.enemy(u, 45)
		local start = G.pos(u) + UP * 2
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
		local B = S.ground(start:Lerp(P, 0.5))
		local burr = S.model(item, { height = 1.8 * math.clamp(item.size or 1, 0.8, 1.6) })
		S.remove(burr, 2.5)
		S.say(u.model, "OCCHIO AGLI ACULEI!", husk, 0.7)
		S.warn(B, 2.5, 0.6, husk)
		S.warn(P, 4, 1.3, husk)
		S.fly(burr, start, B + UP * 0.9, 0.6, 6, function()
			if not S.alive(rec) then
				S.remove(burr)
				return
			end
			S.show("label", B + UP * 3, { tx = "PUNG!", c = husk, size = 0.7 })
			S.hit(u, B, 2.5, 4 * k, { knock = 10, fx = item.fx, bag = rec })
			S.fly(burr, B + UP * 0.9, P + UP * 0.9, 0.6, 4, function()
				S.remove(burr)
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- si spacca in quattro spicchi
				S.show("label", P + UP * 5, { tx = "CRAC!", c = husk, size = 1.1 })
				S.fx("spikes", { pos = P, r = 4, c = husk })
				S.hit(u, P, 4, 9 * k, { knock = 16, fx = item.fx, bag = rec })
				for i = 1, 4 do
					local a = i * math.pi / 2 + 0.4
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					local q = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.6, 1.2), color = husk, mat = "Grass", life = 1.5 })
					S.fly(q, P + UP, S.ground(P + d * 5) + UP * 0.3, 0.45, 2.5, function()
						S.fade(q, 0.5)
					end, 1)
				end
				-- tre castagne bollenti saltano fuori
				local spots = {}
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3 + math.random() * 0.6
					spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1.5 + math.random() * 1.5))
					S.warn(spots[i], 2, 0.7, hot)
				end
				S.say(P + UP * 6, "CASTAGNE ARROSTO!", hot, 0.8)
				for i = 1, 3 do
					local nut = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1), color = NUT, mat = "SmoothPlastic", life = 2 })
					S.fly(nut, P + UP * 0.6, spots[i] + UP * 0.4, 0.7, 5, function()
						if not (S.alive(rec) and u.alive) then
							S.remove(nut)
							return
						end
						S.show("smoke", spots[i] + UP, { c = Color3.fromRGB(220, 220, 220), n = 3 })
						if i == 1 then
							S.show("label", spots[i] + UP * 4, { tx = "SCOTTA!", c = hot, size = 0.9 })
						end
						S.hit(u, spots[i], 2, 3 * k, { knock = 6, burn = 1.5, fx = item.fx, bag = rec })
						S.fade(nut, 0.8)
					end, 1)
				end
			end, 1)
		end, 1)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
