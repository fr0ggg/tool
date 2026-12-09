-- METALLO LIQUIDO (stella M, transform): diventi una pozza di metallo che scivola via, come sempre. In piu'
-- da te schizzano sei goccioline d'argento che rotolano tutte attorno al nemico, "PLIC! PLIC!", e girano in
-- tondo come biglie (il cerchio e' l'avviso). "TUTTE INSIEME!": corrono al centro e si fondono una
-- nell'altra, "PLUP PLUP PLUP", in una goccia gigante che trema sopra la sua testa... "SPLOSH!": gli cola
-- addosso e lo lascia tutto argentato e lucido come uno specchio ("CHE LUCIDO!"). Poi la crosta fa "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function beads(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or SILVER)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local O = G.pos(u)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.3)
		local drops = {}
		for i = 1, 6 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1), color = c, mat = "Metal", life = 2.6, cf = CFrame.new(O) })
		end
		local st = { r = R, spin = 0, merged = 0, phase = 0 }
		-- le goccioline schizzano fuori, poi rotolano in tondo e alla fine corrono al centro
		S.loop(function(dt, t)
			if not drops[1].Parent then
				return false
			end
			st.spin = st.spin + dt * (2 + st.phase * 4)
			for i = 1, 6 do
				local a = st.spin + i * math.pi / 3
				local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * 0.4
				local p = ring
				if t < 0.35 then
					p = O:Lerp(ring, t / 0.35) + UP * (3 * math.sin(t / 0.35 * math.pi))
				end
				if drops[i].Parent then
					drops[i].CFrame = CFrame.new(p + UP * math.abs(math.sin(t * 9 + i)) * 0.3)
				end
			end
			return true
		end, 2.6)
		S.say(u.model, "PLIC! PLIC!", c, 0.6)
		S.warn(P, 3.6, 1.45, c)
		local blob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, mat = "Metal", transp = 1, life = 2.6 })
		S.seq({
			{ 0.7, function()
				S.show("label", P + UP * 6, { tx = "TUTTE INSIEME!", c = c, size = 0.9 })
				st.phase = 1
				S.anim(0.45, function(a)
					st.r = R * (1 - a)
				end)
			end },
		})
		-- si fondono una alla volta: la goccia grande cresce sopra la sua testa
		for i = 1, 6 do
			S.seq({ { 0.9 + i * 0.07, function()
				S.remove(drops[i])
				st.merged = i
				local s = 1.2 + i * 0.55
				blob.Transparency = 0
				blob.Size = Vector3.new(s, s * 0.85, s)
				blob.CFrame = CFrame.new(P + UP * (4 + s * 0.4))
				if i % 2 == 0 then
					S.show("label", P + UP * (7 + i * 0.3), { tx = "PLUP", c = c, size = 0.6 })
				end
			end } })
		end
		S.seq({
			{ 1.45, function()
				S.anim(0.3, function(a)
					if blob.Parent then
						local s = 4.5 + 0.4 * math.sin(a * 30)
						blob.Size = Vector3.new(s, s * 0.85, s)
					end
				end)
				S.say(P + UP * 9, "TREMOLA...", c, 0.4)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.remove(blob)
				S.show("label", P + UP * 7, { tx = "SPLOSH!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.hit(u, P, 3.6, 9 * k, { knock = 4, stun = 1, fx = item.fx, bag = bag })
				-- la crosta d'argento lucida
				local shell = S.part({ shape = "Cylinder", size = Vector3.new(5, 3, 3), cf = CFrame.new(P + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Metal", transp = 0.35, life = 1.2 })
				S.show("sparkle", P + UP * 3, { c = WHITE, n = 10, r = 1.5 })
				S.say(P + UP * 6, "CHE LUCIDO!", WHITE, 0.8)
				S.warn(P, 3, 0.6, c)
				G.after(0.65, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CRAC!", c = c, size = 1.1 })
					S.fx("pop", { c = c, pos = P + UP * 2, r = 2.5 })
					S.hit(u, P, 3, 4 * k, { knock = 20, up = 8, fx = item.fx, bag = bag })
					S.remove(shell)
				end, "metallo liquido crac")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				beads(ps, item)
			end, "metallo liquido")
		end,
	}
end
