-- IGUANA (stella H, potere): le squame dure come un'armatura restano. In piu' un'iguana ti sale sulla
-- spalla e attorno a te girano sei grosse scaglie verdi: ogni colpo che prendi intanto ne fa spuntare
-- un'altra ("TIC!"). Poi l'iguana punta il nemico (cerchio a terra), le scaglie si mettono in fila sopra
-- di te e partono tutte insieme come una raffica: "SCAGLIATE!". Piu' colpi hai preso, piu' fanno male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 170, 80)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local st = { n = 6, mode = "orbit", P = nil }
		local scales = {}
		local function addScale()
			if #scales >= 10 then
				return
			end
			scales[#scales + 1] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.4, 1.2), color = c, mat = "Slate", life = 3.4 })
		end
		for i = 1, st.n do
			addScale()
		end
		local liz = S.model(item, { height = 1.3 })
		S.remove(liz, 3.2)
		S.say(u.model, "SCAGLIE!", c, 0.7)
		local stop = S.onHurt(u, function()
			if st.mode == "orbit" and #scales < 10 then
				addScale()
				S.show("label", G.pos(u) + UP * 5, { tx = "TIC!", c = c, size = 0.6 })
			end
		end, 1.3)
		S.loop(function(dt, t)
			if not (u.alive and liz.Parent) or t > 3.2 then
				return false
			end
			local p = G.pos(u)
			local look = u.root.CFrame.LookVector
			S.place(liz, S.face(p + UP * 2.6 + u.root.CFrame.RightVector * 1, look))
			if st.mode ~= "fly" then
				local m = #scales
				for i = 1, m do
					local s = scales[i]
					if s.Parent then
						if st.mode == "orbit" then
							local a = t * 4 + i * (2 * math.pi / m)
							s.CFrame = CFrame.lookAt(p + Vector3.new(math.cos(a) * 3, 0.5 + math.sin(a * 2) * 0.4, math.sin(a) * 3), p + UP * 0.5)
						elseif st.P then
							local d = G.flatDir(p, st.P)
							local side = Vector3.new(-d.Z, 0, d.X)
							local sp = p + UP * 4.5 + side * ((i - (m + 1) / 2) * 0.9)
							s.CFrame = CFrame.lookAt(sp, st.P)
						end
					end
				end
			end
			return true
		end, 3.3)
		S.seq({
			-- l'iguana punta il nemico
			{ 1.3, function()
				stop()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				st.P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
				st.mode = "aim"
				S.warn(st.P, 4.5, 0.95, c)
				S.pose(liz, "Tail", CFrame.Angles(0, math.rad(40), 0), 0.2)
				S.say(liz, "SSST!", c, 0.6)
			end },
			-- raffica di scaglie
			{ 2.0, function()
				if not (u.alive and st.P) then
					return
				end
				st.mode = "fly"
				local P = st.P
				for i = 1, #scales do
					local s = scales[i]
					if s.Parent then
						local off = Vector3.new(math.random() * 3 - 1.5, 0.3, math.random() * 3 - 1.5)
						S.fly(s, s.Position, P + off, 0.18 + i * 0.02, 1, function()
							S.fade(s, 0.4)
						end)
					end
				end
				local extra = math.max(0, #scales - 6)
				G.after(0.25, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SCAGLIATE!", c = c, size = 1.1 + extra * 0.05 })
					S.show("props", P + UP, { mode = "wedge", c = c, n = 8, size = 0.4 })
					S.hit(u, P, 4.5, (7 + extra * 1.5) * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
				end, "iguana")
			end },
			{ 2.6, function()
				if liz.Parent then
					S.say(liz, "BELLE, EH?", c, 0.5)
					S.fade(liz, 0.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
