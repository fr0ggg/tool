-- IENA (stella F, evocazione): le iene mordono e sghignazzano come sempre. Ogni tanto il branco si
-- arrampica una sull'altra e forma una TORRE traballante che ride a crepapelle ("IH IH IH!"). Davanti a
-- loro a terra si accende una fila di cerchi: la torre crolla in avanti come un albero tagliato e ogni
-- iena atterra di pancia sul suo cerchio. Chi viene preso resta confuso dal gran ridere ("AH AH AH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAUGH = { "IH IH!", "AH AH!", "UH UH!", "EH EH!", "OH OH!", "IH!" }
	local OCHRE = Color3.fromRGB(225, 175, 80)

	local function tower(rec, leader, t)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or OCHRE)
		local pack = { leader }
		for _, r in ipairs(rec.units) do
			if r ~= leader and r.alive and r.model and r.model.Parent and not r.busy and #pack < 5 then
				pack[#pack + 1] = r
			end
		end
		local n = #pack
		local hh = math.clamp((leader.height or 3) * 0.75, 1.6, 4)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(leader.pos, tp)
		if dir.Magnitude < 0.1 then
			dir = Vector3.new(0, 0, -1)
		end
		local reach = n * hh * 1.1
		-- la base della torre: abbastanza vicina perche' l'ultima iena cada sul nemico
		local dist = (Vector3.new(tp.X, 0, tp.Z) - Vector3.new(leader.pos.X, 0, leader.pos.Z)).Magnitude
		local P = S.ground(tp - dir * math.min(dist, reach))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local starts = {}
		for i = 1, n do
			local r = pack[i]
			r.busy = true
			S.hold(r, 3.2)
			starts[i] = r.pos
			S.say(r.model, LAUGH[(i - 1) % #LAUGH + 1], c, 0.6)
		end
		local function free()
			for i = 1, n do
				local r = pack[i]
				r.busy = nil
				r.hover = 0
				S.release(r)
			end
		end
		-- 1) corrono alla base e si arrampicano una sull'altra
		S.anim(0.9, function(a)
			for i = 1, n do
				local r = pack[i]
				if r.alive then
					local run = math.min(1, a / 0.55)
					local climb = math.clamp((a - 0.4 - (i - 1) * 0.08) / 0.3, 0, 1)
					r.pos = S.ground(starts[i]:Lerp(P, S.ease.out(run)))
					r.hover = (i - 1) * hh * S.ease.back(climb)
					r.facing = dir
				end
			end
		end)
		local lands = {}
		for i = 1, n do
			lands[i] = S.ground(P + dir * (i * hh * 1.1))
		end
		local wobbling = true
		S.seq({
			{ 0.9, function()
				if not S.alive(rec) then
					wobbling = false
					return
				end
				-- l'avviso: i cerchi dove atterreranno, finche' crollano
				for i = 1, n do
					S.warn(lands[i], 3, 1.35, c)
				end
				S.show("label", P + UP * (n * hh + 4), { tx = "IH IH IH!", c = c })
				-- traballa sempre di piu'
				S.loop(function(dt, tt)
					if not wobbling then
						return false
					end
					for i = 1, n do
						local r = pack[i]
						if r.alive then
							r.pos = S.ground(P + side * math.sin(tt * 9) * 0.25 * (i - 1) * (0.5 + tt))
						end
					end
					return true
				end, 1)
				for i = 2, n do
					G.after(0.12 * i, function()
						local r = pack[i]
						if r.alive and r.model then
							S.say(r.model, LAUGH[(i + 1) % #LAUGH + 1], c, 0.5)
						end
					end, "iena")
				end
			end },
			-- 2) la torre crolla in avanti come un albero
			{ 1.8, function()
				wobbling = false
				if not S.alive(rec) then
					free()
					return
				end
				S.say(P + UP * (n * hh + 2), "UOOOH!", Color3.new(1, 1, 1), 0.5)
				S.anim(0.45, function(a)
					local ang = (math.pi / 2) * a * a
					for i = 1, n do
						local r = pack[i]
						if r.alive then
							local along = i * hh * 1.1 * math.sin(ang)
							r.pos = S.ground(P + dir * along)
							r.hover = math.max(0, (i - 1) * hh * math.cos(ang))
						end
					end
				end, function()
					if not S.alive(rec) then
						free()
						return
					end
					local seen = {}
					for i = 1, n do
						local r = pack[i]
						if r.alive then
							r.hover = 0
							S.fx("thud", { pos = lands[i], r = 3 })
							local _, list = S.hit(r, lands[i], 3, 4 * k, { knock = 25, up = 15, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								local v = list[j].u
								if not seen[v] then
									seen[v] = true
									S.status(v, "confuse", 2, 1, r)
									S.say(v.model, "AH AH AH!", c, 1)
								end
							end
						end
					end
					S.shake(lands[n], 1)
					S.show("glyphs", lands[n] + UP * 3, { tx = "HA", c = c, n = 10, mode = "burst" })
				end)
			end },
			{ 2.9, function()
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
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					if me.busy or not (t and t.alive) then
						return false
					end
					local now = G.now()
					if rec.torreUntil and now < rec.torreUntil then
						return false
					end
					rec.torreUntil = now + 6
					return tower(rec, me, t)
				end,
			}
		end,
	}
end
