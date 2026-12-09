-- FERRI DA MAGLIA (stella Q, melee): i quattro colpi in un lampo restano. Al primo colpo e poi ogni quattro
-- sotto i piedi del nemico rotola un GOMITOLO gigante (il cerchio e' l'avviso) e il suo filo corre fino ai
-- tuoi ferri. Tu sferruzzi a tutta birra, "SFERRUZZ SFERRUZZ!": sotto i ferri cresce una sciarpina a righe,
-- il gomitolo si rimpicciolisce e gira sempre piu' veloce sotto di lui come un tronco nel fiume, "NON STARE
-- FERMO!". All'ultimo punto, "E... CHIUSO!", il filo da' lo strattone: il gomitolo schizza via da sotto i
-- suoi piedi verso di te e lui finisce gambe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOL = Color3.fromRGB(120, 190, 240)
	local WOOL2 = Color3.fromRGB(250, 235, 120)
	local NEEDLE = Color3.fromRGB(200, 160, 110)

	local function knit(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.ferriT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOL
		local c2 = WOOL2
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.8
		local ball = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.6, 3.6), color = cW, mat = "Fabric", life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.7, 3.7), color = c2, mat = "Fabric", life = L })
		local yarn = S.part({ size = Vector3.new(0.15, 0.15, 1), color = cW, mat = "Fabric", life = L })
		local n1 = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.25, 0.25), color = item.colors[2] or NEEDLE, mat = "Wood", life = L })
		local n2 = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.25, 0.25), color = item.colors[2] or NEEDLE, mat = "Wood", life = L })
		local s1 = S.part({ size = Vector3.new(1.6, 0.1, 0.25), color = cW, mat = "Fabric", life = L })
		local s2 = S.part({ size = Vector3.new(1.6, 0.1, 0.25), color = c2, mat = "Fabric", life = L })
		local st = { size = 3.6, spin = 0, ang = 0, scarf = 0, clack = 0, bp = P + UP * 1.6, free = false }
		S.loop(function(dt, t)
			if not (ball.Parent and u.alive and u.root) then
				return false
			end
			st.ang = st.ang + st.spin * (dt or 0.03)
			local hands = u.root.Position + UP * 1 + d * 2
			local F = CFrame.lookAt(hands, hands + d)
			local cl = math.sin(t * (6 + st.clack * 20)) * 0.4 * (0.3 + st.clack)
			n1.CFrame = F * CFrame.Angles(0, 0.5 + cl, 0.3)
			n2.CFrame = F * CFrame.Angles(0, -0.5 - cl, -0.3)
			local sl = 0.1 + 2.4 * st.scarf
			s1.Size = Vector3.new(1.6, sl / 2, 0.25)
			s2.Size = Vector3.new(1.6, sl / 2, 0.25)
			s1.CFrame = F * CFrame.new(0, -sl / 4 - 0.2, 0)
			s2.CFrame = F * CFrame.new(0, -sl / 2 - sl / 4 - 0.2, 0)
			if not st.free then
				st.bp = P + UP * (st.size / 2)
			end
			local R = CFrame.lookAt(st.bp, st.bp + d) * CFrame.Angles(-st.ang, 0, 0)
			ball.Size = Vector3.new(1, 1, 1) * st.size
			ball.CFrame = R
			band.Size = Vector3.new(0.6, st.size + 0.1, st.size + 0.1)
			band.CFrame = R * CFrame.Angles(0, math.pi / 2, 0)
			local a = st.bp
			local b = hands
			yarn.Size = Vector3.new(0.15, 0.15, math.max(0.2, (b - a).Magnitude))
			yarn.CFrame = CFrame.lookAt((a + b) / 2, b)
			return true
		end, L)
		S.warn(P, 3, 1.85, c)
		S.say(u.model, "SFERRUZZ SFERRUZZ!", cW, 0.8)
		S.anim(1.7, function(a)
			st.clack = a
			st.spin = 4 + 26 * a
			st.scarf = a
			st.size = 3.6 - 1.4 * a
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "NON STARE FERMO!", c2, 0.6)
				S.hit(u, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = bag })
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "GIRA!", c = cW, size = 0.7 })
				S.hit(u, P, 3, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				S.say(u.model, "E... CHIUSO!", c2, 0.5)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				st.free = true
				S.show("label", P + UP * 6, { tx = "ZIP!", c = cW, size = 1.2 })
				S.hit(u, P - d * 2, 3.5, 8 * k, { knock = 4, up = 20, fx = item.fx, bag = bag })
				local from = st.bp
				S.anim(0.3, function(a)
					if u.root then
						st.bp = from:Lerp(u.root.Position + d * 2, S.ease.inOut(a))
					end
				end, function()
					S.fade(ball, 0.25)
					S.fade(band, 0.25)
					S.fade(yarn, 0.2)
				end)
			end },
			{ 2.4, function()
				if u.alive and u.root then
					S.show("label", u.root.Position + UP * 4, { tx = "SCIARPINA PRONTA!", c = c2, size = 0.7 })
				end
				S.fade(n1, 0.3)
				S.fade(n2, 0.3)
				S.fade(s1, 0.3)
				S.fade(s2, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.ferriT or 0) then
				return
			end
			G.after(0.1, function()
				knit(ps, item, w)
			end, "ferri_da_maglia")
		end,
	}
end
