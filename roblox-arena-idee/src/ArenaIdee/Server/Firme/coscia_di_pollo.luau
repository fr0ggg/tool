-- COSCIA DI POLLO (stella D, arma): le mazzate normali restano (e curano un po'). Ogni 5 colpi dai un
-- morso alla coscia, "GNAM!", e ti curi. Dall'osso salta fuori una gallina furiosa ("COCCODE'?!") che
-- rincorre il nemico a saltelli starnazzando; quando lo raggiunge si gonfia, sbatte le ali (cerchio
-- d'avviso) e lancia una STARNAZZATA: un'onda di piume che spinge via e frastorna chi c'e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FEATHER = Color3.fromRGB(250, 245, 235)
	local COMB = Color3.fromRGB(230, 40, 40)
	local CRUMB = Color3.fromRGB(205, 140, 60)

	local function hen(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item, cap = 30 }
		local dir = S.dir(u, ps.aim)
		-- il morso
		S.say(u.model, "GNAM!", CRUMB, 0.7)
		S.show("props", G.pos(u) + UP * 2 + dir, { mode = "cube", c = CRUMB, n = 6, size = 0.25 })
		G.heal(u, 6, u)
		S.fx("heal", { amt = 6, pos = G.pos(u) + UP * 3 })
		-- la gallina
		local bird = S.prop("bird", "chicken", { FEATHER, COMB }, 1.8)
		S.remove(bird, 5)
		local pos = S.ground(G.pos(u) + dir * 2)
		S.place(bird, S.face(pos, dir))
		S.say(bird, "COCCODE'?!", COMB, 0.8)
		local target = nil
		local function chase(n)
			if not (bird.Parent and u.alive) then
				return
			end
			if not (target and target.alive) then
				target = S.enemy(u, 30)
			end
			if not target then
				S.say(bird, "...COCCO?", COMB, 0.6)
				S.fade(bird, 0.6)
				return
			end
			local tp = S.ground(G.pos(target))
			local flat = Vector3.new(tp.X - pos.X, 0, tp.Z - pos.Z)
			if flat.Magnitude <= 3.5 or n > 4 then
				-- STARNAZZATA: avviso, poi l'onda di piume
				S.warn(pos, 6, 0.6, COMB)
				S.say(bird, "COCCOCCOCCO...", COMB, 0.6)
				S.spin(bird, 2, 0.6)
				G.after(0.6, function()
					if not (bird.Parent and u.alive) then
						return
					end
					S.show("ring", pos, { c = FEATHER, r = 6 })
					S.show("props", pos + UP * 2, { mode = "wedge", c = FEATHER, n = 12, size = 0.4 })
					S.show("label", pos + UP * 4, { tx = "STARNAZZATA!", c = COMB })
					local cnt, list = S.hit(u, pos, 6, 7 * k, { fx = item.fx, knock = 40, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.2, 1, u)
					end
					G.after(0.5, function()
						if bird.Parent then
							S.fade(bird, 0.5)
						end
					end, "gallina via")
				end, "starnazzata")
				return
			end
			local step = math.min(flat.Magnitude - 3, 7)
			local nxt = S.ground(pos + flat.Unit * step)
			local from = pos
			pos = nxt
			S.fly(bird, from, nxt, 0.4, 2.2, function()
				if n % 2 == 1 then
					S.say(bird, "COCCO-COCCO!", COMB, 0.4)
				end
				S.fx("poof", { pos = nxt, r = 1, c = FEATHER })
				chase(n + 1)
			end)
		end
		G.after(0.4, function()
			chase(1)
		end, "gallina")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 5 == 2 then
				hen(ps, item)
			end
		end,
	}
end
