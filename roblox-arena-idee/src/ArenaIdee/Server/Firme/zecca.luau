-- PULCE (stella G, trap): le trappole che si attaccano e succhiano la vita restano. In piu' salta fuori una
-- pulce gigante che si accuccia ("HOP!") e fa un SALTO OLIMPICO altissimo: dove atterrera' si accende il
-- cerchio. Se prende il nemico gli resta aggrappata in testa e lo morde tre volte ("GNIC!"), passandoti la
-- vita, poi gli lascia un PRURITO che lo fa girare a vuoto e se ne va con un altro salto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or RED)
			local home = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 6))
			local flea = S.model(item, { height = 1.6 * math.clamp(item.size or 1, 0.7, 1.5) })
			local face = S.dir(u, rec.ps.aim)
			S.place(flea, S.face(home + UP * 0.8, face))
			S.remove(flea, 4.6)
			S.say(flea, "HOP!", c, 0.6)
			S.seq({ { 0.25, function()
				if not (S.alive(rec) and u.alive and flea.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local P = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
				local R = 2.8
				S.warn(P, R, 0.85, c)
				-- accucciata e salto altissimo
				S.fly(flea, home + UP * 0.8, P + UP * 4.6, 0.85, 16, function()
					if not (S.alive(rec) and u.alive and flea.Parent) then
						return
					end
					S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1 })
					S.fx("jump", { c = c, pos = P })
					local _, list = S.hit(u, P, R, 6 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					local v = list and list[1] and list[1].u
					if not v then
						S.say(flea, "MANCATO!", c, 0.7)
						S.fly(flea, P + UP * 4.6, home + UP * 0.8, 0.6, 8, function()
							S.fade(flea, 0.3)
						end)
						return
					end
					-- aggrappata in testa: lo segue e morde tre volte
					local stuck = true
					S.loop(function(dt, t)
						if not (stuck and flea.Parent and v.alive) then
							return false
						end
						S.place(flea, S.face(G.pos(v) + UP * (3.4 + math.abs(math.sin(t * 9)) * 0.3), face))
						return true
					end, 1.6)
					for i = 1, 3 do
						S.seq({ { 0.35 * i, function()
							if not (S.alive(rec) and u.alive and v.alive and flea.Parent) then
								return
							end
							S.show("label", G.pos(v) + UP * 5.5, { tx = "GNIC!", c = c, size = 0.7 })
							S.fx("bite", { model = flea, pos = G.pos(v) })
							local before = rec.sceneDmg or 0
							S.hitOne(u, v, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							local got = (rec.sceneDmg or 0) - before
							if got > 0 then
								G.heal(u, got, u)
							end
						end } })
					end
					S.seq({ { 1.3, function()
						stuck = false
						if v.alive then
							S.show("label", G.pos(v) + UP * 6, { tx = "PRURITO!", c = Color3.fromRGB(255, 200, 60), size = 1 })
							S.status(v, "confuse", 1.2)
						end
						if flea.Parent then
							local p0 = S.cf(flea).Position
							S.fly(flea, p0, home + UP * 0.8, 0.6, 10, function()
								S.fade(flea, 0.3)
							end)
						end
					end } })
				end, 2)
			end } })
		end,
	}
end
