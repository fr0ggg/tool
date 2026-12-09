-- MANTELLO DI ASCIUGAMANO (stella O, move): ti leghi l'asciugamano al collo e plani giu' come un eroe, come
-- sempre ("SUPER... ASCIUGAMANO!"). In piu' il mantello a righe si slega da solo, "CI PENSO IO!", e vola
-- come un piccolo eroe fino al nemico (il cerchio e' l'avviso). Lo avvolge tutto stretto come un
-- involtino, "INVOLTINO DI SPUGNA!", poi si srotola di colpo facendolo girare come una trottola, "SROTOLA!",
-- e torna da te tutto fiero: "MISSIONE ASCIUTTA!".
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
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 2.6, 2.6), color = c1, mat = "Fabric", transp = 1, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.7, 2.7), color = c2, mat = "Fabric", transp = 1, life = L })
		-- mode: "collo" (sulle tue spalle), "vola" (in volo verso st.pos), "rotolo" (avvolto sul nemico)
		local st = { mode = "collo", pos = G.pos(u), look = Vector3.new(0, 0, -1), spin = 0, rs = 1 }
		S.loop(function(dt, t)
			if not strips[1].Parent then
				return false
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
			if st.mode ~= "rotolo" then
				for i = 1, 3 do
					local wave = math.sin(t * 12 + i) * 0.25
					strips[i].CFrame = top * CFrame.new((i - 2), 0, 0) * CFrame.Angles(wave, 0, 0) * CFrame.new(0, -1.7, 0)
				end
			else
				if st.tgt and st.tgt.alive then
					st.pos = S.ground(G.pos(st.tgt))
				end
				st.spin = st.spin + (dt or 0.03) * 16 * st.rs
				local cf = CFrame.new(st.pos + UP * 1.9) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
				roll.CFrame = cf
				band.CFrame = cf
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
				st.mode = "rotolo"
				st.pos = P
				for i = 1, 3 do
					strips[i].Transparency = 1
				end
				roll.Transparency = 0
				band.Transparency = 0
				S.show("label", P + UP * 6, { tx = "INVOLTINO DI SPUGNA!", c = c1, size = 1 })
				local n, list = S.hit(u, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "stun", 0.9)
				end
				-- l'involtino segue chi ha avvolto (e' lui l'avvisato); se non ha preso nessuno, cerchio fermo
				st.tgt = (n > 0) and list[1].u or nil
				if not st.tgt then
					S.warn(P, 4.8, 0.8, c2)
				end
			end },
			{ 2.4, function()
				if not (u.alive and P) then
					return
				end
				st.rs = 3
				if st.tgt and st.tgt.alive then
					P = st.pos
				end
				S.show("label", P + UP * 7, { tx = "SROTOLA!", c = c2, size = 1.3 })
				S.show("smoke", P + UP, { c = c2, n = 5 })
				S.shake(P, 0.4)
				local opts = { knock = 20, up = 8, fx = item.fx, bag = bag }
				if st.tgt and st.tgt.alive then
					S.hitOne(u, st.tgt, 8 * k, opts)
					S.status(st.tgt, "confuse", 1.2)
				else
					S.hit(u, P, 4.8, 8 * k, opts)
				end
				st.tgt = nil
				S.anim(0.3, function(a)
					roll.Size = Vector3.new(3.6, 2.6 * (1 - a) + 0.3, 2.6 * (1 - a) + 0.3)
				end, function()
					roll.Transparency = 1
					band.Transparency = 1
					st.mode = "vola"
					for i = 1, 3 do
						strips[i].Transparency = 0
					end
				end)
			end },
			{ 2.75, function()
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
						S.say(u.model, "MISSIONE ASCIUTTA!", c1, 0.5)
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
