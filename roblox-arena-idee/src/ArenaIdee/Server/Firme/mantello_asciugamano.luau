-- MANTELLO DI ASCIUGAMANO (stella O, move): ti leghi l'asciugamano al collo e plani giu' come un eroe, come
-- sempre ("SUPER... ASCIUGAMANO!"). In piu' il mantello a righe si slega da solo, "CI PENSO IO!", e vola
-- come un piccolo eroe fino al nemico (il cerchio e' l'avviso) per un SALVATAGGIO EROICO: lo afferra e se lo
-- porta su in alto, fiero... finche' non lo guarda bene: "OPS... SEI DEI CATTIVI!". E lo molla di colpo:
-- "TUNF!", e il mantello torna da te facendo finta di niente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(110, 180, 240)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function cape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or BLUE
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local L = 3.6
		-- telo in tre strisce (blu, bianca, blu) che ondeggiano
		local strips = {}
		for i = 1, 3 do
			strips[i] = S.part({ size = Vector3.new(1, 3.4, 0.12), color = (i == 2) and c2 or c1, mat = "Fabric", life = L })
		end
		-- mode: "collo" (sulle tue spalle), "vola" (in volo verso st.pos), "porta" (sopra il nemico, lo solleva)
		local st = { mode = "collo", pos = G.pos(u), look = Vector3.new(0, 0, -1) }
		S.loop(function(dt, t)
			if not strips[1].Parent then
				return false
			end
			if st.mode == "porta" and st.tgt and st.tgt.alive then
				st.pos = G.pos(st.tgt) + UP * 2.8
			end
			local top
			if st.mode == "collo" then
				if not (u.alive and u.root) then
					return true
				end
				top = u.root.CFrame * CFrame.new(0, 1.2, 0.6) * CFrame.Angles(0.35 + math.sin(t * 9) * 0.15, 0, 0)
			else
				local lk = (st.look.Magnitude > 0.1) and st.look or Vector3.new(0, 0, -1)
				top = CFrame.lookAt(st.pos, st.pos + lk) * CFrame.Angles(-math.pi / 2 + 0.2, 0, 0) * CFrame.new(0, 1.7, 0)
			end
			-- in volo le strisce sbattono come ali; sopra il nemico sbattono il doppio
			local fast = (st.mode == "porta") and 22 or 12
			for i = 1, 3 do
				local wave = math.sin(t * fast + i) * 0.25
				strips[i].CFrame = top * CFrame.new((i - 2), 0, 0) * CFrame.Angles(wave, 0, 0) * CFrame.new(0, -1.7, 0)
			end
			return true
		end, L)
		S.say(u.model, "SUPER... ASCIUGAMANO!", c1, 0.8)
		local P
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 4, 1.0, c)
				S.say(u.model, "CI PENSO IO!", c2, 0.6)
				st.mode = "vola"
				local from = (u.root.CFrame * CFrame.new(0, 1.5, 1)).Position
				local goal = P + UP * 3
				st.look = G.flatDir(from, goal)
				S.anim(0.8, function(a)
					st.pos = from:Lerp(goal, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 4
				end)
			end },
			{ 1.6, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SALVATAGGIO EROICO!", c = c1, size = 1 })
				local n, list = S.hit(u, P, 4, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				st.tgt = (n > 0) and list[1].u or nil
				st.mode = "porta"
				if st.tgt then
					S.status(st.tgt, "lift", 1.1, 1, u)
					G.knock(st.tgt, UP * 45)
				end
				S.show("sparkle", st.pos, { c = c2, n = 6 })
			end },
			{ 2.3, function()
				if not (u.alive and P) then
					return
				end
				if st.tgt and st.tgt.alive then
					P = S.ground(G.pos(st.tgt))
				end
				S.say(st.pos + UP * 2, "OPS... SEI DEI CATTIVI!", c2, 0.7)
				S.show("glyphs", st.pos + UP, { tx = "!", c = c1, n = 3, mode = "burst" })
				S.warn(P, 4.5, 0.6, c)
				if st.tgt and st.tgt.alive then
					G.knock(st.tgt, UP * -40)
				end
				st.tgt = nil
				st.mode = "vola"
				st.pos = st.pos + UP * 1.5
			end },
			{ 2.9, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUNF!", c = c1, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				S.shake(P, 0.5)
				S.hit(u, P, 4.5, 8 * k, { knock = 8, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				if not P then
					return
				end
				local from = P + UP * 3
				S.anim(0.6, function(a)
					if u.alive then
						local home = G.pos(u) + UP * 2.5
						st.look = G.flatDir(from, home)
						st.pos = from:Lerp(home, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
					end
				end, function()
					st.mode = "collo"
					if u.alive then
						S.say(u.model, "IO? NIENTE...", c1, 0.5)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				cape(ps, item)
			end, "mantello_asciugamano")
		end,
	}
end
