-- AFFUMICATORE (stella N, aura): il fumo che calma le api fa venire sonno ai nemici vicini, come sempre.
-- In piu' l'affumicatore salta sopra il nemico e, sbuffando come un aereo che scrive nel cielo, disegna
-- nell'aria tre grosse lettere di fumo: "Z", "Z", "Z" ("PUFF! PUFF! PUFF!", il cerchio e' l'avviso). Le
-- lettere sono pesanti di sonno e gli cadono in testa una dopo l'altra, "TUM! TUM! TUM!": all'ultima
-- crolla addormentato, "NANNA!", e le Z si sfanno in sbuffi di fumo morbido.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(225, 225, 235)

	local function letters(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 120, 230))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local ok, smoker = pcall(S.model, item, { height = 2 })
		if not ok or not smoker then
			smoker = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.2, 1.2), color = item.colors[1] or SMOKE, mat = "Metal" })
		end
		S.remove(smoker, L)
		-- tre Z: barra in alto, diagonale, barra in basso
		local Z = {}
		for i = 1, 3 do
			local ps3 = {}
			for j = 1, 3 do
				ps3[j] = S.part({ size = j == 2 and Vector3.new(3.7, 0.55, 0.55) or Vector3.new(2.6, 0.55, 0.55), color = SMOKE, transp = 1, life = L })
			end
			Z[i] = { parts = ps3, pos = P + UP * 9 + s * (i - 2) * 3.6 }
		end
		local st = { sp = G.pos(u) + UP * 3 }
		S.loop(function(dt, t)
			if not Z[1].parts[1].Parent then
				return false
			end
			if smoker.Parent then
				S.place(smoker, CFrame.lookAt(st.sp, st.sp - d) * CFrame.Angles(0, 0, math.sin(t * 12) * 0.15))
			end
			for i = 1, 3 do
				local F = CFrame.lookAt(Z[i].pos, Z[i].pos - d) * CFrame.Angles(0, 0, math.sin(t * 3 + i) * 0.08)
				local p = Z[i].parts
				p[1].CFrame = F * CFrame.new(0, 1.3, 0)
				p[2].CFrame = F * CFrame.Angles(0, 0, -math.pi / 4)
				p[3].CFrame = F * CFrame.new(0, -1.3, 0)
			end
			return true
		end, L)
		S.say(smoker, "PSSST... NANNA!", SMOKE, 0.7)
		local from = st.sp
		local A = P + UP * 9 - s * 6
		S.anim(0.3, function(a)
			st.sp = from:Lerp(A, a) + UP * math.sin(a * math.pi) * 3
		end)
		S.warn(P, 4.5, 1.8, c)
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.25, function()
				local q = Z[i].pos
				S.anim(0.25, function(a)
					st.sp = st.sp:Lerp(q + UP * 2.4, a)
				end)
				S.show("smoke", q, { c = SMOKE, n = 4 })
				S.say(q + UP * 2.5, "PUFF!", SMOKE, 0.4)
				for j = 1, 3 do
					Z[i].parts[j].Transparency = 0.15
				end
			end, "affumicatore")
			G.after(1.15 + (i - 1) * 0.2, function()
				local q0 = Z[i].pos
				local q1 = P + UP * (1.6 + (i - 1) * 0.5) + d * (i - 2) * 0.4
				S.anim(0.18, function(a)
					Z[i].pos = q0:Lerp(q1, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (6 + i), { tx = "TUM!", c = SMOKE, size = 1 + i * 0.15 })
					S.fx("thud", { pos = P, r = 3 })
					local _, list = S.hit(u, P, 4.5, (i == 3 and 6 or 3) * k, { knock = 0, fx = item.fx, bag = bag })
					if i == 3 then
						S.show("label", P + UP * 10, { tx = "NANNA!", c = c, size = 1.4 })
						S.show("glyphs", P + UP * 4, { tx = "Zz", c = SMOKE, mode = "rise", n = 6 })
						for n = 1, #list do
							S.status(list[n].u, "sleep", 1.6)
						end
					end
				end)
			end, "affumicatore")
		end
		G.after(2.3, function()
			S.show("smoke", P + UP * 2, { c = SMOKE, n = 8 })
			for i = 1, 3 do
				for j = 1, 3 do
					S.fade(Z[i].parts[j], 0.5)
				end
			end
			if smoker.Parent then
				S.fade(smoker, 0.5)
			end
		end, "affumicatore")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				letters(ps, item)
			end, "affumicatore")
		end,
	}
end
