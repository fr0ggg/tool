-- SPECCHIO MAGICO (stella H, scudo): la bolla che rimanda i colpi resta. In piu' alle tue spalle galleggia
-- uno specchio viola che "SI SEGNA TUTTO": per un attimo ogni colpo che prendi finisce dentro il vetro
-- (la barra "CONTO" si riempie). Poi lo specchio si gira verso il nemico, una riga viola si posa a terra
-- fino a lui (l'avviso) e "CONTO SALDATO!": il vetro spara un raggio che fa piu' male quanto piu' ti
-- hanno colpito. Infine lo specchio si crepa e va in pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 220)
	local VIOLET = Color3.fromRGB(170, 90, 255)

	local function mirror(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local frameC = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, item.colors[3] or VIOLET)
		local glass = S.part({ size = Vector3.new(3, 4.4, 0.15), color = c, mat = "Glass", transp = 0.35, life = 3.4 })
		local fr = {
			S.part({ size = Vector3.new(3.6, 0.3, 0.3), color = frameC, mat = "Metal", life = 3.4 }),
			S.part({ size = Vector3.new(3.6, 0.3, 0.3), color = frameC, mat = "Metal", life = 3.4 }),
			S.part({ size = Vector3.new(0.3, 4.8, 0.3), color = frameC, mat = "Metal", life = 3.4 }),
			S.part({ size = Vector3.new(0.3, 4.8, 0.3), color = frameC, mat = "Metal", life = 3.4 }),
		}
		local offs = { CFrame.new(0, 2.3, 0), CFrame.new(0, -2.3, 0), CFrame.new(1.65, 0, 0), CFrame.new(-1.65, 0, 0) }
		local st = { stored = 0, face = nil }
		local stop = S.onHurt(u, function(amount)
			if type(amount) == "number" and amount > 0 then
				st.stored = st.stored + amount
				S.fx("shieldhit", { model = u.model, pos = glass.Position })
			end
		end, 1.6)
		S.say(u.model, "SI SEGNA TUTTO!", c, 0.9)
		S.show("meter", u, { tx = "CONTO", c = c, dur = 1.5 })
		S.loop(function(dt, t)
			if st.broken or not (glass.Parent and u.alive and u.root) then
				return false
			end
			local me = G.pos(u)
			local cf
			if st.face then
				cf = CFrame.lookAt(me + st.side * 3 + UP * 2.5, me + st.side * 3 + UP * 2.5 + st.face)
			else
				local look = S.dir(u)
				cf = CFrame.lookAt(me - look * 2.5 + UP * (3 + math.sin(t * 4) * 0.3), me + UP * 3) * CFrame.Angles(0, t * 0.5, 0)
			end
			glass.CFrame = cf
			for i = 1, 4 do
				if fr[i].Parent then
					fr[i].CFrame = cf * offs[i]
				end
			end
			return t < 3
		end, 3.2)
		G.after(1.1, function()
			if not (u.alive and glass.Parent) then
				return
			end
			local e = S.enemy(u, 50)
			local A = G.pos(u)
			local d = e and G.flatDir(A, G.pos(e)) or S.dir(u)
			local B = S.ground(e and G.pos(e) or (A + d * 20))
			st.face = d
			st.side = Vector3.new(-d.Z, 0, d.X)
			st.A = A + st.side * 3 + UP * 2.5
			st.B = B + d * 4 + UP * 2
			local len = (Vector3.new(B.X - A.X, 0, B.Z - A.Z)).Magnitude + 4
			S.part({ size = Vector3.new(0.4, 0.08, len), cf = S.face(S.ground(A + st.side * 3) + d * len / 2 + UP * 0.1, d), color = c, neon = true, transp = 0.4, life = 0.8 })
			S.warn(B, 3, 0.7, c)
		end, "specchio")
		G.after(1.8, function()
			stop()
			if not (u.alive and glass.Parent and st.A) then
				return
			end
			local extra = math.min(st.stored * 0.5, 14)
			S.show("label", st.A + UP * 3, { tx = "CONTO SALDATO!", c = c, size = 1.1 })
			S.fx("line", { big = true, c = c, from = st.A, to = st.B, w = 1.5 })
			S.fx("beamhit", { c = c, pos = st.B })
			S.line(u, st.A, st.B, 2.5, (8 + extra) * k, { knock = 30, fx = item.fx, bag = bag })
		end, "specchio")
		G.after(2.4, function()
			st.broken = true
			if glass.Parent then
				S.say(glass, "CRIC!", frameC, 0.5)
				S.fx("pop", { c = c, pos = glass.Position, r = 2.5 })
				S.fade(glass, 0.4)
				for i = 1, 4 do
					S.fly(fr[i], fr[i].Position, S.ground(fr[i].Position + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))), 0.5, 2, nil, 1)
					S.fade(fr[i], 0.6)
				end
			end
		end, "specchio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mirror(ps, item)
		end,
	}
end
