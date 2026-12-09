-- CLONATORE (stella H, summon): le tre copie si buttano nella mischia come sempre. Ogni tanto una grida
-- "TORRE!": tutte le copie corrono accanto al nemico e saltano una sulle spalle dell'altra. La torre di
-- cloni barcolla ("OPLA'... OPLA'...") mentre sotto il nemico si accende il cerchio, poi crolla: le copie
-- gli piombano addosso una alla volta, dall'alto in basso: "UNO!", "DUE!", "TRE!". Poi tornano a menare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(70, 220, 240)
	local WORDS = { "UNO!", "DUE!", "TRE!" }

	local function tower(me, t, rec)
		if rec.towerBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		-- io in fondo, poi le altre copie (al massimo tre)
		local list = { me }
		for i = 1, #rec.units do
			local v = rec.units[i]
			if v ~= me and v.alive and v.model and v.model.Parent and #list < 3 then
				list[#list + 1] = v
			end
		end
		rec.towerBusy = true
		G.after(3.2, function()
			rec.towerBusy = nil
		end, "clonatore")
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local X = S.ground(P - d * 4)
		local H = math.max(3, me.height or 5) * 0.9
		local n = #list
		S.say(me.model, "TORRE!", c, 0.8)
		S.warn(P, 4.5, 1.6, c)
		for i = 1, n do
			local v = list[i]
			S.hold(v, 2.6)
			v.facing = d
			local A = v.pos
			local h0 = v.hover or 0
			S.anim(0.5, function(a)
				if v.alive then
					v.pos = S.ground(A:Lerp(X, a))
					v.hover = h0 + ((i - 1) * H - h0) * a + 4 * math.sin(a * math.pi)
					v.facing = d
				end
			end)
		end
		-- barcolla
		G.after(0.5, function()
			S.anim(0.75, function(a)
				for i = 1, n do
					local v = list[i]
					if v.alive then
						v.pos = S.ground(X + side * math.sin(a * 14) * 0.35 * (i - 1))
					end
				end
			end)
		end, "clonatore")
		G.after(0.55, function()
			if list[n].model and list[n].model.Parent then
				S.say(list[n].model, "OPLA'... OPLA'...", c, 0.8)
			end
		end, "clonatore")
		-- crolla: dall'alto in basso, una copia alla volta
		for j = n, 1, -1 do
			local v = list[j]
			local step = n - j
			G.after(1.3 + step * 0.3, function()
				if not (v.alive and S.alive(rec)) then
					return
				end
				local h1 = v.hover or 0
				local A = v.pos
				S.anim(0.28, function(a)
					if v.alive then
						v.pos = S.ground(A:Lerp(P, a))
						v.hover = h1 * (1 - a) + 3 * math.sin(a * math.pi)
					end
				end, function()
					if not (v.alive and S.alive(rec)) then
						return
					end
					v.hover = 0
					local last = (j == 1)
					S.show("label", P + UP * (5 + step), { tx = WORDS[step + 1], c = c, size = last and 1.3 or 1 })
					S.fx("thud", { pos = P, r = 2.5 })
					S.hit(v, P, 4.5, (last and 5 or 3) * k, { knock = last and 30 or 8, up = last and 18 or 0, stun = last and 0.6 or nil, fx = item.fx, bag = rec })
					if last then
						S.shake(P, 0.9)
						S.show("confetti", P + UP * 3, { c = c, n = 14 })
					end
				end)
			end, "clonatore")
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 1,
				next = G.now() + 0.8,
				fn = function(me, t)
					return tower(me, t, rec)
				end,
			}
		end,
	}
end
