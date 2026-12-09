-- PLANCTON (stella I, summon): la nuvola di puntini confonde come sempre, ma ogni tanto tutti i puntini si
-- posano in cerchio attorno al nemico e il prato diventa una MAREA LUMINOSA azzurra (l'avviso). "BLIP!":
-- il primo lampo lo confonde e lo spinge. Poi, come il plancton vero che si accende quando l'acqua si
-- muove, ogni volta che lui fa un passo dentro la marea la luce si accende sotto i suoi piedi e punge:
-- "SCINTILLA!". Chi resta fermo non si accende... ma confuso com'e', fermo non ci sta!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(80, 255, 230)
	local DEEP = Color3.fromRGB(20, 80, 140)
	local R = 6

	local function tide(me, t, rec)
		if rec.marea or G.now() < (rec.mareaNext or 0) or not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GLOW)
		rec.marea = true
		local P = S.ground(G.pos(t))
		local crew = {}
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o.alive and o.model and o.model.Parent then
				crew[#crew + 1] = o
				S.hold(o, 3.6)
			end
		end
		-- i puntini si posano in cerchio
		for i = 1, #crew do
			local o = crew[i]
			local ang = i / #crew * math.pi * 2
			local to = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R - 0.5)
			local from, h0 = o.pos, o.hover or 0
			S.anim(0.5, function(a)
				if o.alive then
					o.pos = from:Lerp(to, a)
					o.hover = h0 + (0.6 - h0) * a
				end
			end)
		end
		S.say(P + UP * 4, "blip... blip...", c, 0.8)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = DEEP, neon = true, transp = 0.85, life = 3.8 })
		S.anim(0.6, function(a)
			if disc.Parent then
				disc.Transparency = 0.85 - 0.3 * a
				disc.Color = DEEP:Lerp(c, a)
			end
		end)
		S.warn(P, R, 0.9, c)
		local last, stings = {}, {}
		S.seq({
			-- primo lampo
			{ 0.9, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "BLIP!", c = c, size = 1.2 })
				S.show("flash", P, { c = c, r = R + 4 })
				S.fx("pulse", { c = c, pos = P, r = R })
				local list = S.targets(me.team, P, R)
				for i = 1, #list do
					local o = list[i].u
					S.hitOne(me, o, 3 * k, { knock = 14, fx = item.fx, bag = rec })
					S.status(o, "confuse", 1.6, 1, me)
					last[o] = G.pos(o)
				end
			end },
			-- chi si muove dentro la marea la fa accendere
			{ 1.3, function()
				local acc = 0
				S.loop(function(dt, tt)
					if not (S.alive(rec) and disc.Parent) or tt > 2.1 then
						return false
					end
					acc = acc + dt
					disc.Transparency = 0.5 + 0.12 * math.sin(tt * 9)
					if acc < 0.35 then
						return true
					end
					acc = 0
					local list = S.targets(me.team, P, R)
					for i = 1, #list do
						local o = list[i].u
						local p = G.pos(o)
						local p0 = last[o]
						if p0 and (Vector3.new(p.X - p0.X, 0, p.Z - p0.Z)).Magnitude > 1 and (stings[o] or 0) < 3 then
							stings[o] = (stings[o] or 0) + 1
							S.show("sparkle", S.ground(p) + UP * 0.5, { c = c, n = 6 })
							S.show("label", p + UP * 3, { tx = "SCINTILLA!", c = c, size = 0.7 })
							S.hitOne(me, o, 2 * k, { knock = 6, fx = item.fx, bag = rec })
						end
						last[o] = p
					end
					return true
				end, 2.3)
			end },
			{ 3.4, function()
				if disc.Parent then
					S.fade(disc, 0.4)
				end
				for i = 1, #crew do
					S.release(crew[i])
				end
				rec.marea = nil
				rec.mareaNext = G.now() + 4
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 2,
				range = 28,
				pause = 3,
				next = G.now() + 0.6,
				fn = function(me, t)
					return tide(me, t, rec)
				end,
			}
		end,
	}
end
