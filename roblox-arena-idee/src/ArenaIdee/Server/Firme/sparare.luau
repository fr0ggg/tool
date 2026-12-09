-- SPARARE (stella G, shoot): le raffiche "pew pew" restano. Al primo colpo e poi ogni quattro dalla canna
-- spunta un TAPPO gigante legato a uno spago: a terra si accende la riga di tiro ("PRONTI... TAPPO!"),
-- poi "POP!" il tappo parte. Se prende il nemico gli resta attaccato, lo spago si tende ("BOING!") e lo
-- tira verso di te; alla fine si stacca con uno "SPROING!" e il tappo torna nella canna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORK = Color3.fromRGB(200, 150, 90)
	local STRING = Color3.fromRGB(245, 240, 220)

	local function cork(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 140, 40))
		local RANGE, SPEED = 40, 85
		local d = G.flatDir(G.pos(u), G.pos(e))
		local function muzzle()
			if u.alive and u.root then
				return u.root.Position + UP * 0.8 + u.root.CFrame.LookVector * 2
			end
			return nil
		end
		local plug = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.5, 1.5), color = CORK, mat = "Wood", life = 3.2 })
		local line = S.part({ size = Vector3.new(0.12, 0.12, 0.2), color = STRING, mat = "Fabric", life = 3.2 })
		local st = { pos = muzzle() }
		local function draw()
			local m = muzzle()
			if not (m and plug.Parent) then
				return
			end
			plug.CFrame = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, math.rad(90), 0)
			local len = (st.pos - m).Magnitude
			if len > 0.05 then
				line.Size = Vector3.new(0.12, 0.12, len)
				line.CFrame = CFrame.lookAt((st.pos + m) / 2, st.pos)
			end
		end
		draw()
		S.part({ size = Vector3.new(1.4, 0.1, RANGE), color = c, neon = true, transp = 0.5, life = 0.6,
			cf = S.face(S.ground(G.pos(u)) + d * (RANGE / 2) + UP * 0.08, d) })
		S.say(u.model, "PRONTI... TAPPO!", c, 0.6)
		S.loop(function(dt, t)
			if not (u.alive and plug.Parent) then
				S.remove(plug)
				S.remove(line)
				return false
			end
			if t < 0.6 then
				st.pos = muzzle() or st.pos
				draw()
				return true
			end
			-- in volo
			if not st.out then
				st.out = true
				st.from = st.pos
				st.seen = {}
				S.show("label", st.pos + UP * 2, { tx = "POP!", c = CORK, size = 0.9 })
			end
			if st.v then
				st.pos = G.pos(st.v)
			elseif not st.back then
				local nxt = st.pos + d * SPEED * dt
				local hits = S.sweep(u, st.pos, nxt, 1.8, 6 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = w }, st.seen)
				st.pos = nxt
				if hits[1] then
					st.v = hits[1]
					st.tv = t
					S.show("label", G.pos(st.v) + UP * 4, { tx = "PLOP!", c = CORK, size = 1 })
				elseif (st.pos - st.from).Magnitude > RANGE then
					st.back = true
				end
			end
			-- lo spago si tende e tira verso di te
			if st.v and st.tv then
				local dt2 = t - st.tv
				if dt2 > 0.35 and dt2 < 0.95 and st.v.alive then
					if not st.pulled then
						st.pulled = true
						S.say(line, "BOING!", STRING, 0.5)
					end
					local off = G.pos(u) - G.pos(st.v)
					local fl = Vector3.new(off.X, 0, off.Z)
					if fl.Magnitude > 6 then
						G.pull(st.v, fl.Unit * math.min(fl.Magnitude - 6, 28 * dt))
					end
				elseif dt2 >= 0.95 or not st.v.alive then
					if st.v.alive then
						S.show("label", G.pos(st.v) + UP * 4, { tx = "SPROING!", c = c, size = 1 })
						S.hitOne(u, st.v, 4 * k, { knock = 25, up = 12, fx = item.fx, bag = w })
					end
					st.v = nil
					st.back = true
				end
			end
			-- torna nella canna
			if st.back then
				local m = muzzle()
				if not m then
					return false
				end
				local off = m - st.pos
				if off.Magnitude < 2 then
					S.remove(plug)
					S.remove(line)
					return false
				end
				st.pos = st.pos + off.Unit * math.min(off.Magnitude, 110 * dt)
			end
			draw()
			return true
		end, 3.2)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			cork(ps, item, w)
		end,
	}
end
