-- TROMBONE (stella H, melee): la coulisse in faccia resta. Al primo colpo e poi ogni quattro si accende la
-- corsia davanti a te e il trombone fa una scala che sale: tre colpi di coulisse sempre piu' lunghi,
-- "WAH!" "WAH!" "WAAAAH!", l'ultimo lunghissimo che lancia per aria. Se hai preso qualcuno il padiglione
-- suona "TA-DAAA!"; se hai mancato tutto la coulisse si affloscia triste: "wah wah...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function scale(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local brass = item.colors[1] or Color3.fromRGB(230, 180, 60)
		local c = G.fxColor(item.fx, brass)
		local d = G.flatDir(G.pos(u), G.pos(e))
		local MAX = 18 * sz
		local reach = { 6 * sz, 11 * sz, MAX }
		local A0 = S.ground(G.pos(u))
		S.part({ size = Vector3.new(3 * sz, 0.1, MAX), color = c, neon = true, transp = 0.55, life = 1.6,
			cf = S.face(A0 + d * (MAX / 2 + 1) + UP * 0.08, d) })
		local tube1 = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.35, 0.35), color = brass, mat = "Metal", life = 2.4 })
		local tube2 = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.35, 0.35), color = brass, mat = "Metal", life = 2.4 })
		local bend = S.part({ size = Vector3.new(1.2, 0.4, 0.4), color = brass, mat = "Metal", life = 2.4 })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4) * sz, color = item.colors[2] or brass, mat = "Metal", life = 2.4 })
		local st = { ext = 1.5, sag = 0, hit = false }
		local function origin()
			if u.alive and u.root then
				return u.root.Position + UP * 0.8 + d * 1.5
			end
			return nil
		end
		S.loop(function(dt, t)
			local o = origin()
			if not (o and tube1.Parent) then
				return false
			end
			local dd = (d * math.cos(st.sag) - UP * math.sin(st.sag))
			local right = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 2 do
				local off = right * ((i == 1) and 0.4 or -0.4)
				local a, b = o + off, o + off + dd * st.ext
				local tube = (i == 1) and tube1 or tube2
				tube.Size = Vector3.new(st.ext, 0.35, 0.35)
				tube.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
			end
			bend.CFrame = CFrame.lookAt(o + dd * st.ext, o + dd * st.ext + right)
			bell.CFrame = CFrame.lookAt(o + UP * 1.2, o + UP * 1.2 + d) * CFrame.Angles(0, math.rad(90), 0)
			return t < 2.3
		end, 2.4)
		local times = { 0.6, 1.0, 1.5 }
		for i = 1, 3 do
			G.after(times[i], function()
				local o = origin()
				if not (o and tube1.Parent) then
					return
				end
				local last = (i == 3)
				local from = st.ext
				S.show("label", o + d * reach[i] + UP * 3, { tx = last and "WAAAAH!" or "WAH!", c = c, size = last and 1.3 or 0.8 + i * 0.1 })
				S.anim(0.08, function(a)
					st.ext = from + (reach[i] - from) * a
				end, function()
					local o2 = origin()
					if not o2 then
						return
					end
					local hits = S.sweep(u, o2 + d * from, o2 + d * (reach[i] + 1), 2 * sz, (last and 7 or 3) * k,
						{ knock = last and 50 or 12, up = last and 30 or 0, fx = item.fx, bag = w }, {})
					if hits[1] then
						st.hit = true
					end
					S.anim(0.25, function(a)
						st.ext = reach[i] + (1.5 - reach[i]) * a
					end)
				end)
			end, "trombone colpo")
		end
		G.after(1.9, function()
			if not (u.alive and tube1.Parent) then
				return
			end
			if st.hit then
				S.show("label", bell.Position + UP * 3, { tx = "TA-DAAA!", c = c, size = 1.2 })
				S.show("confetti", bell.Position, { c = c, n = 10 })
			else
				S.say(bell, "wah wah...", c, 0.8)
				S.anim(0.4, function(a)
					st.sag = 0.6 * a
					st.ext = 1.5 + 3 * a
				end)
			end
		end, "trombone finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			scale(ps, item, w)
		end,
	}
end
