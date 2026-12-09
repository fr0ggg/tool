-- ARPA (stella G, aura): le note che curano te e gli amici restano. In piu' alle tue spalle si alza
-- un'arpa d'oro gigante: le sue corde si staccano, volano sul nemico e si piantano attorno a lui come
-- le sbarre di una gabbia di luce (cerchio dorato). Una mano invisibile le pizzica una alla volta,
-- "DLIN! DLON!", e ogni corda vibra e lo punge. Alla fine "GLISSANDO!": tutte insieme, e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 80)
	local CREAM = Color3.fromRGB(255, 245, 210)
	local N = 6
	local NOTES = { "DLIN!", "DLON!", "DLAN!", "DLIN!", "DLON!", "DLAN!" }

	local function play(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or GOLD
		local c2 = item.colors[2] or CREAM
		local fxc = G.fxColor(item.fx, c1)
		local back = u.root.CFrame.LookVector
		back = Vector3.new(-back.X, 0, -back.Z)
		back = back.Magnitude > 0.01 and back.Unit or Vector3.new(0, 0, 1)
		local hp = S.ground(G.pos(u) + back * 4)
		local harp = S.model(item, { height = 7 })
		S.remove(harp, 4.5)
		S.place(harp, CFrame.lookAt(hp - UP * 7, hp - UP * 7 - back))
		S.anim(0.4, function(a)
			if harp.Parent then
				S.place(harp, CFrame.lookAt(hp - UP * 7 * (1 - a), hp - UP * 7 * (1 - a) - back))
			end
		end)
		S.say(hp + UP * 8, "LA LA LAAA...", c2, 0.8)
		G.after(0.35, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			if not e then
				S.fade(harp, 0.5)
				return
			end
			local P = S.ground(G.pos(e))
			local R = 3.6
			S.warn(P, R + 0.5, 0.8, fxc)
			local strings = {}
			for i = 1, N do
				local ang = (i - 1) / N * math.pi * 2
				local spot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
				local s = S.part({ size = Vector3.new(0.15, 7, 0.15), color = c1, neon = true, transp = 0.2, life = 3.6, cf = CFrame.new(hp + UP * 4) })
				strings[i] = { p = s, at = spot }
				S.fly(s, hp + UP * 4 + back * (i - 3) * 0.3, spot + UP * 3.5, 0.5, 5)
			end
			-- il pizzico: la corda trema, suona e punge chi e' nella gabbia
			for i = 1, N do
				G.after(0.85 + (i - 1) * 0.18, function()
					local st = strings[i]
					if not (u.alive and st.p.Parent) then
						return
					end
					S.anim(0.25, function(a)
						if st.p.Parent then
							st.p.CFrame = CFrame.new(st.at + UP * 3.5 + Vector3.new(math.sin(a * 40) * 0.3 * (1 - a), 0, 0))
						end
					end)
					S.show("label", st.at + UP * 7.5, { tx = NOTES[i], c = c2, size = 0.6 })
					S.show("glyphs", st.at + UP * 4, { tx = "~", c = c1, n = 3 })
					S.hit(u, P, R, 1.6 * k, { knock = 0, slow = 0.6, fx = item.fx, bag = bag })
				end, "arpa")
			end
			G.after(0.85 + N * 0.18 + 0.1, function()
				S.warn(P, R + 1, 0.5, c2)
			end, "arpa")
			G.after(0.85 + N * 0.18 + 0.6, function()
				for i = 1, N do
					local st = strings[i]
					if st.p.Parent then
						st.p.Size = Vector3.new(0.35, 7, 0.35)
						S.fly(st.p, st.p.Position, st.at + UP * 16, 0.4, 0)
						S.remove(st.p, 0.45)
					end
				end
				S.fade(harp, 0.5)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "GLISSANDO!", c = c1, size = 1.3 })
				S.fx("nova", { c = fxc, pos = P + UP, r = R + 1 })
				S.hit(u, P, R + 1, 8 * k, { knock = 50, up = 25, fx = item.fx, bag = bag })
			end, "arpa")
		end, "arpa")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			play(ps, item)
		end,
	}
end
