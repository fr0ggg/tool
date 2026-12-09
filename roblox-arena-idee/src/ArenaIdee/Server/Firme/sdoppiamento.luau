-- SDOPPIAMENTO (stella K, summon): le tre copie di te confondono i nemici come sempre. Ogni tanto una
-- copia si ferma, punta il nemico e comincia a SDOPPIARSI a catena: "POP!" due, "POP!" quattro, "POP!"
-- sei sagome tutte uguali che volano a girargli attorno in cerchio (il cerchio a terra avvisa): "QUALE
-- SONO IO?". Poi tutte insieme gli saltano addosso al centro: "MUCCHIO!", e spariscono in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COUNTS = { 2, 4, 6 }

	local function split(me, t, rec)
		if me.sBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(40, 90, 220)
		local c2 = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, c2)
		me.sBusy = true
		G.report("DBG start", tostring((G.pos(t) - me.pos).Magnitude) .. " " .. tostring(me.atk))
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local R = 5
		local origin = S.ground(me.pos)
		local figs = {}
		for i = 1, 6 do
			figs[i] = {
				body = S.part({ size = Vector3.new(1.5, 2.6, 0.9), color = c1, transp = 1, life = 2.8 }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c2, transp = 1, life = 2.8 }),
				on = false,
			}
		end
		local st = { n = 0, grow = 1, spin = 0, jump = 0 }
		S.loop(function(dt, tt)
			if not figs[1].body.Parent then
				return false
			end
			st.spin = st.spin + dt * 2.2
			for i = 1, 6 do
				local f = figs[i]
				if f.on then
					local a = st.spin + i * math.pi / 3
					local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					local p = origin:Lerp(ring, f.k or 1)
					p = p:Lerp(P, st.jump) + UP * (1.3 + math.abs(math.sin(tt * 8 + i)) * 0.4 + 4 * math.sin(math.pi * st.jump))
					local face = Vector3.new(P.X, p.Y, P.Z)
					if (face - p).Magnitude < 0.1 then
						face = p + Vector3.new(0, 0, -1)
					end
					f.body.CFrame = CFrame.lookAt(p, face)
					f.head.CFrame = CFrame.lookAt(p + UP * 1.9, face + UP * 1.9)
				end
			end
			return true
		end, 2.8)
		S.say(me.model, "UNO... DUE... TANTI!", c, 0.8)
		for s = 1, 3 do
			S.seq({ { 0.15 + (s - 1) * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * (5 + s), { tx = "POP!", c = c, size = 0.7 + s * 0.15 })
				for i = 1, COUNTS[s] do
					local f = figs[i]
					if not f.on then
						f.on = true
						f.k = 0
						f.body.Transparency = 0.15
						f.head.Transparency = 0.15
						S.anim(0.35, function(a)
							f.k = S.ease.out(a)
						end)
						S.fx("poof", { c = c1, pos = origin + UP * 2, r = 1.5 })
					end
				end
			end } })
		end
		S.seq({
			{ 0.95, function()
				if not S.alive(rec) then
					return
				end
				S.warn(P, R - 1, 0.9, c)
				S.show("bubble", P + UP * 5, { tx = "QUALE SONO IO?", c = c })
			end },
			{ 1.6, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.25, function(a)
					st.jump = a
				end)
			end },
			{ 1.85, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				G.report("DBG sdopp", tostring(t.alive) .. " " .. tostring((G.pos(t) - P).Magnitude))
				S.show("label", P + UP * 7, { tx = "MUCCHIO!", c = c, size = 1.3 })
				S.shake(P, 0.8)
				S.hit(me, P, R - 1, 9 * k, { knock = 12, up = 14, stun = 0.5, fx = item.fx, bag = rec })
				S.show("props", P + UP * 2, { mode = "cube", c = c1, c2 = c2, n = 8, size = 0.6 })
			end },
			{ 2.3, function()
				for i = 1, 6 do
					local f = figs[i]
					if f.on and f.body.Parent then
						S.fx("poof", { c = c1, pos = f.body.Position, r = 1.5 })
					end
					S.remove(f.body)
					S.remove(f.head)
				end
			end },
			{ 2.8, function()
				me.sBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.sdN = (rec.sdN or 0) + 1
			u.special = {
				every = 9,
				range = 28,
				pause = 2.8,
				next = G.now() + 0.5 + (rec.sdN - 1) * 3,
				fn = function(me, t)
					return split(me, t, rec)
				end,
			}
		end,
	}
end
