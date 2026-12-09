-- MASSO ROTOLANTE (stella H, mount): il masso rotola e travolge come sempre, ma ogni tanto si ferma e fa
-- la VALANGA: i sassolini attorno rotolano verso di lui e gli si attaccano addosso ("CRUNCH CRUNCH,
-- CRESCO!"), mentre a terra si accende la corsia fino al nemico. Poi "VALANGAAA!": parte a tutta
-- velocita' lungo la corsia, sempre piu' bitorzoluto, e in fondo i sassi si staccano e schizzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(125, 120, 112)
	local DUST = Color3.fromRGB(190, 170, 140)

	local function avalanche(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or STONE)
		S.hold(me, 2.6)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(home, tp)
		me.facing = d
		local stop = S.ground(home + d * math.clamp((tp - home).Magnitude + 5, 10, 32))
		local rad = math.max(2, S.height(model) * 0.5)
		local st = { spin = 0, on = true }
		local rocks = {}
		for i = 1, 6 do
			local ang = i * math.pi / 3
			local off = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local r = S.part({ size = Vector3.new(1.3, 1.1, 1.2) * (0.8 + (i % 3) * 0.2), color = (i % 2 == 0) and c or STONE, mat = "Slate", life = 3 })
			rocks[i] = { p = r, off = off, glued = false, a = ang }
			local from = S.ground(home + off * 7) + UP * 0.5
			r.CFrame = CFrame.new(from)
			S.fly(r, from, home + off * rad + UP * rad, 0.45 + i * 0.05, 1.5, function()
				rocks[i].glued = true
			end, 1)
		end
		-- i sassi attaccati girano col masso
		S.loop(function(dt)
			if not (st.on and me.alive and model.Parent) then
				return false
			end
			local ctr = me.pos + UP * rad
			for i = 1, 6 do
				local q = rocks[i]
				if q.glued and q.p.Parent then
					local a = q.a + st.spin
					local v = d * math.cos(a) + UP * math.sin(a) + Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 0.6 or -0.6)
					q.p.CFrame = CFrame.new(ctr + v.Unit * rad) * CFrame.Angles(a, i, 0)
				end
			end
			return true
		end, 3)
		S.say(model, "CRUNCH CRUNCH... CRESCO!", c, 0.9)
		for i = 1, 4 do
			S.warn(S.ground(home:Lerp(stop, i / 4)), 3.5, 1.1, c)
		end
		S.warn(stop, 6, 1.6, c)
		-- VALANGA
		G.after(1.2, function()
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			S.say(model, "VALANGAAA!", c, 0.7)
			local from, prev, seen = me.pos, me.pos, {}
			S.anim(0.5, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(from:Lerp(stop, a * a))
				me.facing = d
				st.spin = st.spin + 0.5
				S.sweep(me, prev, me.pos, 3.5, 8 * k, { knock = 45, up = 12, fx = item.fx, bag = rec }, seen)
				prev = me.pos
				if math.random() < 0.3 then
					S.fx("poof", { pos = me.pos, r = 1.5, c = DUST })
				end
			end, function()
				st.on = false
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- i sassi si staccano e schizzano via
				S.show("label", stop + UP * 7, { tx = "SBRAM!", c = c, size = 1.3 })
				S.shake(stop, 1.2)
				for i = 1, 6 do
					local q = rocks[i].p
					if q.Parent then
						local goal = S.ground(stop + rocks[i].off * 6 + d * 2) + UP * 0.5
						S.fly(q, q.Position, goal, 0.45, 4, function()
							S.fade(q, 0.4)
						end, 1)
					end
				end
				S.hit(me, stop, 6, 5 * k, { knock = 35, up = 10, fx = item.fx, bag = rec })
			end)
		end, "valanga")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 2.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return avalanche(me, t, rec)
				end,
			}
		end,
	}
end
