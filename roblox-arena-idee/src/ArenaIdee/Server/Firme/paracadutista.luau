-- PARACADUTISTA (stella R, move): apri il paracadute e plani dove vuoi, come sempre. In piu' "PARACADUTE DI
-- SCORTA!": sopra il nemico si apre una grande vela a spicchi senza nessuno appeso, che scende dondolando
-- (l'ombra a terra e' l'avviso) e gli si posa addosso come un tendone: "CHI HA SPENTO LA LUCE?". Poi il
-- vento la gonfia, "FIUUU!" (secondo cerchio), e la vela riparte verso il cielo portandoselo su per un
-- attimo. Sotto di te si disegna il bersaglio dell'atterraggio: "ATTERRAGGIO PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(70, 100, 60)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(220, 50, 50)

	local function drop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or OLIVE
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c2)
		S.say(u.model, "PARACADUTE DI SCORTA!", c1, 0.8)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + u.root.CFrame.LookVector * 20))
			local L = 3.2
			local dome = S.part({ shape = "Ball", size = Vector3.new(10, 4, 10), color = c1, mat = "Fabric", life = L })
			local band = S.part({ shape = "Ball", size = Vector3.new(10.2, 2.2, 10.2), color = c2, mat = "Fabric", life = L })
			local cords = {}
			for i = 1, 4 do
				cords[i] = S.part({ size = Vector3.new(0.12, 4, 0.12), color = WHITE, life = L })
			end
			local st = { h = 16, sq = 1, sway = 1, cords = 1 }
			S.loop(function(dt, t)
				if not dome.Parent then
					return false
				end
				local tilt = math.sin(t * 3) * 0.15 * st.sway
				local F = CFrame.new(P + UP * st.h) * CFrame.Angles(tilt, 0, tilt * 0.6)
				dome.Size = Vector3.new(10 / st.sq, 4 * st.sq, 10 / st.sq)
				dome.CFrame = F
				band.Size = Vector3.new(10.2 / st.sq, 2.2 * st.sq, 10.2 / st.sq)
				band.CFrame = F * CFrame.new(0, -0.6, 0)
				for i = 1, 4 do
					local a = i * math.pi / 2 + math.pi / 4
					local rim = F * Vector3.new(math.cos(a) * 4.5 / st.sq, -0.5, math.sin(a) * 4.5 / st.sq)
					local foot = F * Vector3.new(0, -4.5, 0)
					local mid = (rim + foot) / 2
					cords[i].Size = Vector3.new(0.12, (rim - foot).Magnitude, 0.12)
					cords[i].CFrame = CFrame.lookAt(mid, rim) * CFrame.Angles(math.pi / 2, 0, 0)
					cords[i].Transparency = 1 - st.cords
				end
				return true
			end, L)
			S.say(P + UP * 18, "VELA IN ARRIVO!", c2, 0.7)
			S.warn(P, 5, 1.0, c)
			S.anim(1.0, function(a)
				st.h = 16 - 13.5 * S.ease.out(a)
			end)
			S.seq({
				{ 1.0, function()
					st.cords = 0
					st.sway = 0.3
					S.anim(0.2, function(a)
						st.sq = 1 - 0.35 * a
						st.h = 2.5 - 0.5 * a
					end)
					if u.alive then
						S.show("label", P + UP * 6, { tx = "FLOP!", c = c1, size = 1.1 })
						S.hit(u, P, 4.5, 6 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = bag })
					end
				end },
				{ 1.25, function()
					S.say(P + UP * 6, "CHI HA SPENTO LA LUCE?", c2, 0.8)
				end },
				{ 1.55, function()
					S.say(P + UP * 9, "FIUUU!", Color3.fromRGB(180, 220, 255), 0.6)
					S.warn(P, 4, 0.6, c)
					S.anim(0.6, function(a)
						st.sq = 0.65 + 0.45 * a
					end)
				end },
				{ 2.15, function()
					st.sway = 1.5
					S.anim(1.0, function(a)
						st.h = 2 + 20 * a * a
					end)
					if u.alive then
						S.show("smoke", P + UP, { c = WHITE, n = 6 })
						S.hit(u, P, 4, 7 * k, { knock = 4, up = 26, fx = item.fx, bag = bag })
					end
				end },
				{ 2.8, function()
					S.fade(dome, 0.35)
					S.fade(band, 0.35)
					if not u.alive then
						return
					end
					local Q = S.ground(G.pos(u))
					for i = 1, 3 do
						local r = 7 - i * 2
						local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.1 + i * 0.02, r, r), color = (i % 2 == 1) and RED or WHITE, life = 2 })
						disc.CFrame = CFrame.new(Q + UP * (0.05 + i * 0.02)) * CFrame.Angles(0, 0, math.pi / 2)
						S.fade(disc, 2)
					end
					S.say(u.model, "ATTERRAGGIO PERFETTO!", c1, 1)
				end },
			})
		end, "paracadutista")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			drop(ps, item)
		end,
	}
end
