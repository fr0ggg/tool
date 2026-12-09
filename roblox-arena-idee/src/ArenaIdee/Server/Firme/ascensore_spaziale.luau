-- ASCENSORE SPAZIALE (stella L, move): sali quasi in orbita e ricadi dove vuoi, come sempre. Ma dietro di te
-- resta il cavo blu che arriva fino alle stelle... e "TWANG!" si spezza lassu'. Il pezzo rimasto, col
-- contrappeso d'argento in cima, oscilla "OH OH..." e cade dritto come un albero lungo la corsia segnata per
-- terra fino al nemico: "SBAM!", il contrappeso gli finisce in testa. Poi "RIAVVOLGO!": il cavo si
-- arrotola e torna su nel cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CABLE = Color3.fromRGB(70, 160, 255)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local N = 8

	local function snap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = G.fxColor(item.fx, item.colors[2] or CABLE)
		local cS = item.colors[1] or SILVER
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 18))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = math.clamp((P - O).Magnitude, 8, 55)
		-- il cavo intero fino al cielo
		local tall = S.part({ size = Vector3.new(0.5, 90, 0.5), cf = CFrame.new(O + UP * 45), color = cC, neon = true, life = 1.2 })
		S.say(O + UP * 6, "SALITA EXPRESS!", cC, 0.6)
		local segs = {}
		local st = { th = 0, sway = 0, coil = 0, up = 0 }
		local weight
		local function tip(th)
			return O + (UP * math.cos(th) + d * math.sin(th)) * L
		end
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.show("label", O + UP * (L + 4), { tx = "TWANG!", c = cC, size = 1.2 })
				S.fly(tall, tall.Position, tall.Position + UP * 60, 0.5, 0, function()
					S.remove(tall)
				end)
				for i = 1, N do
					segs[i] = S.part({ size = Vector3.new(0.5, L / N + 0.2, 0.5), color = cC, neon = true, life = 2.8 })
				end
				weight = S.part({ size = Vector3.new(2.6, 2.6, 2.6), color = cS, mat = "Metal", life = 2.8 })
				S.loop(function(dt, t)
					if not weight.Parent then
						return false
					end
					local th = st.th + math.sin(t * 7) * st.sway
					local axis = UP * math.cos(th) + d * math.sin(th)
					local len = L * (1 - st.coil)
					for i = 1, N do
						local f = (i - 0.5) / N
						local q = O + axis * (len * f) + UP * st.up
						segs[i].Size = Vector3.new(0.5, len / N + 0.2, 0.5)
						segs[i].CFrame = CFrame.lookAt(q, q + d) * CFrame.Angles(-th, 0, 0)
					end
					weight.CFrame = CFrame.new(O + axis * len + UP * st.up) * CFrame.Angles(0, t * 2, 0)
					return true
				end, 2.8)
				-- la corsia dove cadra'
				local mid = O + d * (L / 2)
				S.part({ size = Vector3.new(2.6, 0.1, L), cf = CFrame.lookAt(mid + UP * 0.08, mid + UP * 0.08 + d), color = cC, neon = true, transp = 0.5, life = 1.05 })
				S.warn(tip(math.pi / 2), 3.6, 1.05, cC)
				st.sway = 0.12
				S.say(weight, "OH OH...", cS, 0.6)
			end },
			{ 1.0, function()
				st.sway = 0
				S.anim(0.45, function(a)
					st.th = (math.pi / 2) * a * a
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				local T = tip(math.pi / 2)
				S.show("label", T + UP * 6, { tx = "SBAM!", c = cS, size = 1.4 })
				S.fx("quake", { pos = T, r = 5 })
				S.fx("line", { c = cC, from = O + UP * 0.5, to = T + UP * 0.5, w = 1 })
				S.sweep(u, O + UP, T - d * 2 + UP, 1.8, 3 * k, { knock = 8, up = 6, fx = item.fx, bag = bag }, {})
				S.hit(u, T, 3.6, 8 * k, { knock = 18, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				S.show("glyphs", T + UP * 3, { tx = "*", c = cS, n = 5 })
			end },
			{ 2.0, function()
				if not weight then
					return
				end
				S.say(weight, "RIAVVOLGO!", cC, 0.6)
				S.anim(0.7, function(a)
					st.coil = a * 0.9
					st.up = a * a * 40
				end, function()
					for i = 1, N do
						S.remove(segs[i])
					end
					S.remove(weight)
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
			G.after(0.1, function()
				snap(ps, item)
			end, "ascensore spaziale")
		end,
	}
end
