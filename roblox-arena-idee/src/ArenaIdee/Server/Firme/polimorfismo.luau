-- POLIMORFISMO (stella H, trasformazione): diventi la solita pozza viva che scivola sotto i colpi, ma
-- un pezzo di te si stacca e salta accanto al nemico: e' una goccia rosa che cambia forma tre volte.
-- Prima un PUGNO gigante che parte dritto, poi un RICCIO di spine che punge tutt'attorno, infine
-- un'INCUDINE che gli cade in testa (ogni forma ha il suo cerchio). Poi "BLOP!" e torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 200)

	local function morph(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local goo = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 2), cf = CFrame.new(G.pos(u)), color = c, mat = "Glass", transp = 0.15, life = 4.6 })
		local parts = {}
		local function clear()
			for i = 1, #parts do
				S.remove(parts[i])
			end
			parts = {}
		end
		local st = {}
		local function enemyAt()
			local e = S.enemy(u, 50)
			return S.ground(e and G.pos(e) or S.front(u, 14, ps.aim)), e
		end
		S.say(u.model, "BLOB!", c, 0.6)
		S.seq({
			-- la goccia salta accanto al nemico
			{ 0.2, function()
				if not (u.alive and goo.Parent) then
					return
				end
				local P = enemyAt()
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				st.d = d
				st.G = S.ground(P - d * 3.5)
				S.fly(goo, goo.Position, st.G + UP, 0.4, 6)
			end },
			-- 1) PUGNO
			{ 0.7, function()
				if not (u.alive and goo.Parent and st.G) then
					return
				end
				local P = enemyAt()
				st.P1 = P
				S.say(goo, "PUGNO!", c, 0.6)
				S.warn(P, 3, 0.6, c)
				local fist = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = c, mat = "Glass", transp = 0.1 })
				local arm = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = c, mat = "Glass", transp = 0.2 })
				parts = { fist, arm }
				local from = st.G + UP * 1.5
				local d = G.flatDir(from, P)
				S.anim(0.6, function(a)
					if not fist.Parent then
						return
					end
					local back = -0.8 * math.sin(a * math.pi)
					local tip = from + d * (1.2 + back)
					fist.CFrame = S.face(tip, d)
					arm.Size = Vector3.new(1.2, 1.2, 1.2)
					arm.CFrame = S.face((from + tip) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
				end, function()
					S.anim(0.12, function(a)
						local tip = from + d * (1.2 + ((P + UP * 1.5) - from).Magnitude * a)
						if fist.Parent then
							fist.CFrame = S.face(tip, d)
							local len = math.max(1, (tip - from).Magnitude)
							arm.Size = Vector3.new(len, 1.2, 1.2)
							arm.CFrame = S.face((from + tip) / 2, d) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "POW!", c = c, size = 0.9 })
						S.hit(u, P, 3, 5 * k, { knock = 35, fx = item.fx, bag = bag })
					end)
				end)
			end },
			-- 2) RICCIO di spine
			{ 1.6, function()
				clear()
				if not (u.alive and goo.Parent and st.G) then
					return
				end
				local C = st.G + UP
				S.say(goo, "RICCIO!", c, 0.6)
				S.warn(st.G, 5.5, 0.6, c)
				for i = 1, 8 do
					local a = i * math.pi / 4
					parts[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.4, 0.4), color = item.colors[2] or c, mat = "Glass" })
					st[i] = a
				end
				S.anim(0.6, function(a)
					for i = 1, #parts do
						local p = parts[i]
						if p.Parent then
							local ang = st[i]
							local dd = Vector3.new(math.cos(ang), 0.3, math.sin(ang)).Unit
							local len = (a < 0.85) and (0.6 + 0.4 * a) or (0.6 + 4.5 * (a - 0.85) / 0.15)
							p.Size = Vector3.new(len, 0.4, 0.4)
							p.CFrame = CFrame.lookAt(C + dd * (0.9 + len / 2), C + dd * 3) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
				end, function()
					if not u.alive then
						return
					end
					S.fx("spikes", { c = c, pos = st.G, r = 5 })
					S.show("label", C + UP * 5, { tx = "PIC PIC!", c = c, size = 0.8 })
					S.hit(u, st.G, 5.5, 4 * k, { knock = 20, fx = item.fx, bag = bag })
				end)
			end },
			-- 3) INCUDINE dall'alto
			{ 2.4, function()
				clear()
				if not (u.alive and goo.Parent) then
					return
				end
				local P = enemyAt()
				st.P3 = P
				S.say(goo, "INCUDINE!", c, 0.6)
				S.warn(P, 3.5, 0.75, c)
				S.fly(goo, goo.Position, P + UP * 11, 0.35, 3, function()
					if not goo.Parent then
						return
					end
					goo.Transparency = 1
					local top = S.part({ size = Vector3.new(3.4, 1.2, 1.8), color = c, mat = "Glass" })
					local foot = S.part({ size = Vector3.new(2, 1.4, 1.4), color = item.colors[2] or c, mat = "Glass" })
					parts = { top, foot }
					local d = st.d or Vector3.new(0, 0, -1)
					local function put(y)
						top.CFrame = S.face(P + UP * (y + 2), d)
						foot.CFrame = S.face(P + UP * (y + 0.7), d)
					end
					put(11)
					G.after(0.2, function()
						S.anim(0.18, function(a)
							if top.Parent then
								put(11 * (1 - a * a))
							end
						end, function()
							if not u.alive then
								return
							end
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.5)
							S.show("label", P + UP * 6, { tx = "TONK!", c = c, size = 1.1 })
							S.hit(u, P, 3.5, 6 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = bag })
						end)
					end)
				end)
			end },
			-- torna da te
			{ 3.6, function()
				clear()
				if not goo.Parent then
					return
				end
				goo.Transparency = 0.15
				S.say(goo, "BLOP!", c, 0.5)
				S.fly(goo, goo.Position, G.pos(u), 0.5, 5, function()
					S.remove(goo)
				end)
			end },
		})
		G.after(4.5, clear)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			morph(ps, item)
		end,
	}
end
