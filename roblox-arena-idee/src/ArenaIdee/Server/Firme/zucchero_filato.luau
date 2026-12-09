-- ZUCCHERO FILATO (stella D): la nuvoletta rosa ti segue e ti cura come sempre, ma ogni tanto si
-- gonfia ("FFFUF!"), ti prende sopra di se' e sale in alto. Da lassu' ne stacchi tre ciuffi rosa e li
-- tiri sul nemico (cerchio d'avviso): si sciolgono in una pioggerella dolce ("SLURP!") e chi c'e'
-- sotto va su di giri per lo zucchero: saltella impazzito qua e la' ("IPER!"). Poi la nuvola si sgonfia
-- e ti riporta giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 210)
	local CANDY = Color3.fromRGB(255, 110, 180)

	local function lift(me, t, rec)
		local item = rec.item
		local model = me.model
		local u = S.owner(rec)
		if not (model and model.Parent and S.alive(rec) and u and u.alive and t and t.alive) then
			return false
		end
		local k = S.mul(item)
		local pink = item.colors[1] or PINK
		local candy = G.fxColor(item.fx, item.colors[2] or CANDY)
		local okS, sc0 = pcall(function()
			return model:GetScale()
		end)
		local sc = (okS and type(sc0) == "number") and math.max(0.3, sc0) or 1
		S.hold(me, 4)
		S.say(model, "FFFUF!", pink, 0.8)
		S.show("sparkle", model, { c = pink, n = 8 })
		S.grow(model, sc, sc * 1.6, 0.5)
		S.anim(0.6, function(a)
			me.hover = 7 * S.ease.out(a)
		end)
		G.after(0.3, function()
			if me.alive and model.Parent and u.alive then
				S.ride(u, model, 2.9)
			end
		end, "firma")
		local sugared = {}
		local function tuft(i)
			if not (S.alive(rec) and me.alive and model.Parent) then
				return
			end
			-- ogni ciuffo mira dove sta il nemico adesso (poi il cerchio resta fermo)
			local tp = t.alive and G.pos(t) or (S.cf(model).Position + S.dir(u) * 10)
			local p = S.ground(tp + Vector3.new((i - 2) * 1.5, 0, ((i % 2) * 2 - 1) * 1))
			local at = Vector3.new(p.X, math.max(p.Y, tp.Y - 3), p.Z)
			S.warn(p, 3, 0.7, candy)
			local fluff = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.2, 1.4), color = pink, mat = "Fabric", life = 1.5 })
			S.fly(fluff, S.cf(model).Position + UP * 2, p + UP * 4, 0.7, 5, function()
				S.remove(fluff)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("glyphs", p + UP * 4, { tx = "*", c = candy, n = 8, mode = "rain", dur = 0.5 })
				S.show("label", p + UP * 3, { tx = "SLURP!", c = candy })
				local _, list = S.hit(me, at, 3, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					local v = list[j].u
					if not sugared[v] then
						sugared[v] = true
						S.say(G.pos(v), "IPER!", candy, 0.8)
						S.status(v, "confuse", 1.2, 1, me)
						for h = 0, 2 do
							G.after(h * 0.4, function()
								if v.alive then
									G.knock(v, Vector3.new(math.random(-14, 14), 38, math.random(-14, 14)))
								end
							end, "firma")
						end
					end
				end
			end, 2)
		end
		S.seq({
			{ 0.9, function() tuft(1) end },
			{ 1.3, function() tuft(2) end },
			{ 1.7, function() tuft(3) end },
			{ 3.2, function()
				if me.alive and model.Parent then
					S.unride(u)
					S.grow(model, sc * 1.6, sc, 0.5)
					S.anim(0.6, function(a)
						me.hover = 7 * (1 - a)
					end)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 32, pause = 3.5, fn = function(me, t)
				return lift(me, t, rec)
			end }
		end,
	}
end
