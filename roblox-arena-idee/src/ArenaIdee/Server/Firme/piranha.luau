-- PIRANHA (stella D, creature): il branco normale resta. In piu', sotto il nemico si apre una pozza
-- d'acqua che gorgoglia "BLUB BLUB..." (cerchio rosso, 0,8 s). Poi quattro piranha saltano fuori uno
-- dopo l'altro attraversando la pozza ad arco: ogni salto morde chi ci sta sopra "SNAP!" / "CIOMP!" e
-- lo fa schizzare in alto come una molla. Alla fine si rituffano e la pozza ridacchia "IH IH IH!" e si
-- richiude. Dopo qualche secondo si apre una seconda pozza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 140, 210)
	local WORDS = { "SNAP!", "CIOMP!", "SNAP!", "CIOMP!" }

	local function pool(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 60, 60))
		local r = 4 * math.max(1, math.sqrt(item.size or 1))
		local t = S.enemy(u, 60)
		local at = t and S.ground(G.pos(t)) or S.front(u, 14)
		local flat = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
		local water = S.part({ size = Vector3.new(0.2, 0.5, 0.5), shape = "Cylinder", cf = flat, color = WATER, mat = "Glass", transp = 0.25, life = 3.6 })
		S.anim(0.4, function(a)
			if water.Parent then
				water.Size = Vector3.new(0.2, r * 2 * a, r * 2 * a)
			end
		end)
		S.warn(at, r, 0.8, c)
		S.show("ring", at, { c = WATER, r = r })
		S.say(at + UP * 2, "BLUB BLUB...", WATER, 0.8)
		for i = 1, 4 do
			G.after(0.8 + (i - 1) * 0.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local ang = math.random() * math.pi * 2
				local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * r * 0.9
				local fish = S.model(item, { height = 1.4 })
				S.remove(fish, 1)
				S.fx("poof", { pos = at + off, r = 1, c = WATER })
				S.fly(fish, at + off, at - off, 0.5, 4, function()
					S.remove(fish)
					S.fx("poof", { pos = at - off, r = 1, c = WATER })
				end)
				G.after(0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("bite", { model = fish, pos = at + UP * 2 })
					local n, list = S.hit(u, at, r, 3 * k, { knock = 5, fx = item.fx, bag = rec })
					for j = 1, #list do
						G.knock(list[j].u, UP * 42)
					end
					S.show("label", at + UP * (4 + i * 0.6), { tx = WORDS[i], c = c, size = 0.7 })
				end, "morso")
			end, "piranha")
		end
		S.seq({
			{ 2.5, function()
				if not water.Parent then
					return
				end
				S.say(at + UP * 2, "IH IH IH!", c, 1)
				S.show("props", at + UP, { mode = "ball", c = WATER, n = 6, size = 0.3 })
				S.anim(0.6, function(a)
					if water.Parent then
						water.Size = Vector3.new(0.2, r * 2 * (1 - a) + 0.1, r * 2 * (1 - a) + 0.1)
					end
				end, function()
					S.remove(water)
				end)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				pool(rec)
			end, "pozza")
			G.after(6, function()
				pool(rec)
			end, "pozza 2")
		end,
	}
end
