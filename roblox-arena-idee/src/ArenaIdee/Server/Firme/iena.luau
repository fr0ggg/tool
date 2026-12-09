-- IENA (stella F, evocazione): le iene mordono e sghignazzano come sempre. Ogni tanto la capobranco
-- racconta una BARZELLETTA: "SAPETE QUELLA DEL...?". Le altre corrono attorno al nemico e cercano di non
-- ridere: tremano tutte, "MMPF...", "PFF...", mentre sotto di lui si accende il cerchio. Poi arriva la
-- battuta e scoppiano a ridere tutte insieme: "AH AH AH!", ogni risata e' un'onda che lo investe da un
-- lato diverso, e lui resta confuso dal gran ridere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(225, 175, 80)
	local HOLD = { "MMPF...", "PFF...", "IH...", "HMPF..." }

	local function joke(rec, leader, t)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or OCHRE)
		local pack = { leader }
		for _, r in ipairs(rec.units) do
			if r ~= leader and r.alive and r.model and r.model.Parent and not r.busy and #pack < 4 then
				pack[#pack + 1] = r
			end
		end
		local n = #pack
		local P = S.ground(G.pos(t))
		local d0 = G.flatDir(P, G.pos(leader))
		if d0.Magnitude < 0.1 then
			d0 = Vector3.new(0, 0, 1)
		end
		local a0 = math.atan2(d0.Z, d0.X)
		local starts, spots = {}, {}
		for i = 1, n do
			local r = pack[i]
			r.busy = true
			S.hold(r, 2.8)
			starts[i] = G.pos(r)
			local a = a0 + (i - 1) * (math.pi * 2 / math.max(n, 3)) * 0.8
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7)
		end
		local function free()
			for i = 1, n do
				pack[i].busy = nil
				pack[i].hover = 0
				S.release(pack[i])
			end
		end
		S.say(leader.model, "SAPETE QUELLA DEL...?", c, 0.9)
		-- 1) prendono posto attorno a lui (senza girotondo: ognuna corre al suo posto e si ferma)
		S.anim(0.5, function(a)
			for i = 1, n do
				local r = pack[i]
				if r.alive then
					r.pos = S.ground(starts[i]:Lerp(spots[i], S.ease.out(a)))
					r.facing = G.flatDir(r.pos, P)
				end
			end
		end)
		-- 2) trattengono le risate tremando
		local shaking = true
		S.seq({
			{ 0.5, function()
				if not S.alive(rec) then
					shaking = false
					return
				end
				S.warn(P, 4, 1.1, c)
				for i = 1, n do
					local r = pack[i]
					if r.alive and r.model then
						S.say(r.model, HOLD[(i - 1) % #HOLD + 1], c, 0.5)
					end
				end
				S.loop(function(dt, tt)
					if not shaking then
						return false
					end
					for i = 1, n do
						local r = pack[i]
						if r.alive then
							r.hover = math.abs(math.sin(tt * 30 + i)) * 0.25 * (1 + tt)
						end
					end
					return true
				end, 1.1)
			end },
			{ 1.0, function()
				if leader.alive and leader.model then
					S.show("bubble", leader.model, { tx = "...E IL PINGUINO DICE: CHE FREDDO!", c = c })
				end
			end },
			-- 3) la risata: un'onda da ogni iena verso di lui
			{ 1.6, function()
				shaking = false
				if not S.alive(rec) then
					free()
					return
				end
				local seen = {}
				for i = 1, n do
					local r = pack[i]
					if r.alive and r.model then
						r.hover = 0.6
						local dir = G.flatDir(G.pos(r), P)
						S.fx("cone", { c = c, dir = dir, from = G.pos(r) + UP * 1.5, range = 10 })
						S.say(r.model, "AH AH AH!", c, 0.7)
						local _, list = S.hit(r, P - dir * 1.2, 4, 4 * k, { knock = 10, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							local v = list[j].u
							if not seen[v] then
								seen[v] = true
								S.status(v, "confuse", 2, 1, r)
							end
						end
					end
				end
				S.show("glyphs", P + UP * 3, { tx = "HA", c = c, n = 12, mode = "burst" })
				S.shake(P, 0.5)
			end },
			{ 2.2, function()
				for i = 1, n do
					pack[i].hover = 0
				end
			end },
			{ 2.6, function()
				free()
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					if me.busy or not (t and t.alive) then
						return false
					end
					local now = G.now()
					if rec.battutaUntil and now < rec.battutaUntil then
						return false
					end
					rec.battutaUntil = now + 6
					return joke(rec, me, t)
				end,
			}
		end,
	}
end
